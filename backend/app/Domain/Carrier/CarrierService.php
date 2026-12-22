<?php

declare(strict_types=1);

namespace App\Domain\Carrier;

use App\Domain\Carrier\Actions\BuildNawrisPayload;
use App\Domain\Carrier\Actions\BuildNawrisSettlementTemplate;
use App\Domain\Carrier\Actions\CancelNawrisParcel;
use App\Domain\Carrier\Actions\DecideNawrisGeographyChange;
use App\Domain\Carrier\Actions\DeleteNawrisParcel;
use App\Domain\Carrier\Actions\DetachNawrisParcel;
use App\Domain\Carrier\Actions\DispatchToNawris;
use App\Domain\Carrier\Actions\EditNawrisParcel;
use App\Domain\Carrier\Actions\EvaluateNawrisSettlement;
use App\Domain\Carrier\Actions\ImportNawrisSettlement;
use App\Domain\Carrier\Actions\ReadNawrisSettlementFile;
use App\Domain\Carrier\Actions\ResendNawrisParcel;
use App\Domain\Carrier\Actions\SyncNawrisGeography;
use App\Domain\Carrier\DTOs\NawrisMoneySync;
use App\Domain\Carrier\DTOs\NawrisParcelTerms;
use App\Domain\Carrier\DTOs\NawrisSettlementPreview;
use App\Domain\Carrier\DTOs\NawrisSettlementSubmission;
use App\Domain\Carrier\Enums\NawrisGeographyChangeKind;
use App\Domain\Carrier\Enums\NawrisGeographyChangeStatus;
use App\Domain\Carrier\Enums\NawrisGeographyTrigger;
use App\Domain\Carrier\Enums\NawrisStatusCode;
use App\Domain\Carrier\Exceptions\DeliveryWasReportedByTheCarrier;
use App\Domain\Carrier\Exceptions\NawrisGeographyChangeAlreadyDecided;
use App\Domain\Carrier\Exceptions\NawrisGeographySyncAlreadyRunning;
use App\Domain\Carrier\Jobs\SyncNawrisGeographyJob;
use App\Domain\Carrier\Models\NawrisGeographyChange;
use App\Domain\Carrier\Models\NawrisGeographyRun;
use App\Domain\Carrier\Models\NawrisParcel;
use App\Domain\Carrier\Models\NawrisParcelOrder;
use App\Domain\Carrier\Models\NawrisSettlementImport;
use App\Domain\Carrier\Queries\OrdersAwaitingNawrisDestination;
use App\Domain\Delivery\Enums\FulfilmentType;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\DeliveryPayer;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Support\Money;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use PhpOffice\PhpSpreadsheet\Spreadsheet;
use Throwable;

/**
 * The carrier context's only public entry point.
 *
 * **Nothing outside `Carrier` touches its models or its actions.** The Application layer calls
 * this after a dispatch has committed; `Order` never calls it at all, and never imports anything
 * from here — this context depends on Order and Delivery, and dependencies run one way.
 *
 * The door is deliberately thin. Work lives in the Actions; this exists so the seam is one file
 * rather than a habit everybody has to remember.
 */
final class CarrierService
{
    /** Nawris's status code for a parcel deleted at their end — see {@see wasDeletedAtCarrier()}. */
    private const REMOTE_STATUS_DELETED = 9;

    public function __construct(
        private readonly DispatchToNawris $dispatch,
        private readonly DeleteNawrisParcel $delete,
        private readonly DetachNawrisParcel $detach,
        private readonly EditNawrisParcel $edit,
        private readonly CancelNawrisParcel $cancel,
        private readonly ResendNawrisParcel $resend,
        private readonly BuildNawrisPayload $payload,
        private readonly ReadNawrisSettlementFile $readSettlementFile,
        private readonly EvaluateNawrisSettlement $evaluateSettlement,
        private readonly ImportNawrisSettlement $importSettlement,
        private readonly BuildNawrisSettlementTemplate $settlementTemplate,
        private readonly SyncNawrisGeography $syncGeography,
        private readonly DecideNawrisGeographyChange $decideGeography,
    ) {}

    /**
     * ما سيحدث لكل طلبية في تقرير النورس — بلا كتابة حرف واحد.
     */
    public function previewSettlement(string $path, ?User $actor): NawrisSettlementPreview
    {
        return ($this->evaluateSettlement)(($this->readSettlementFile)($path), $actor);
    }

    /**
     * تسوية ما يصلح من التقرير، وتخطّي ما عداه.
     */
    public function importSettlement(string $path, NawrisSettlementSubmission $submission, User $actor): NawrisSettlementImport
    {
        return ($this->importSettlement)(($this->readSettlementFile)($path), $submission, $actor);
    }

    public function settlementTemplate(): Spreadsheet
    {
        return ($this->settlementTemplate)();
    }

    /**
     * الدفعات السابقة، الأحدث أولاً. بلا أسطرها: القائمة لا تحتاجها.
     *
     * @return LengthAwarePaginator<int, NawrisSettlementImport>
     */
    public function settlementImports(int $perPage): LengthAwarePaginator
    {
        return NawrisSettlementImport::query()->with('importer')->latest('id')->paginate($perPage);
    }

    public function loadSettlementImport(NawrisSettlementImport $import): NawrisSettlementImport
    {
        return $import->load(['importer', 'items' => fn ($query) => $query->orderBy('id')]);
    }

    /**
     * Hand an order to Nawris.
     *
     * Throws on every refusal — an office-pickup order, an unmapped city, an order already out —
     * so the caller decides whether that is fatal to the request it is serving. It is not fatal
     * to the *dispatch*: the status change has already committed by the time this runs, and an
     * order that went out without being lodged is a retryable state, not a mistake to undo.
     */
    public function dispatchOrder(Order $order): NawrisParcel
    {
        return ($this->dispatch)($order);
    }

    /**
     * Hand several orders to Nawris as one parcel.
     *
     * One customer, one destination, one recipient phone — refused as a whole otherwise, before
     * any call. Moves no status: the orders stay at «جاهزة» until the courier's pick-up arrives by
     * webhook and moves them all together. See {@see DispatchToNawris::group()}.
     *
     * @param  list<Order>  $orders
     */
    public function dispatchGroup(array $orders): NawrisParcel
    {
        return $this->dispatch->group($orders);
    }

    /**
     * Whether this order is one Nawris should be told about at all.
     *
     * **Not every delivery goes through them.** A city with no mapping is somewhere the business
     * uses its own courier, and «استلام مكتب» never leaves the building — neither is an error, so
     * neither may raise one. Unconfigured credentials answer false for the same reason: a
     * deployment that has not set them up yet should not have every dispatch fail.
     *
     * This is the question the Application layer asks *before* dispatching. Once it says yes, a
     * refusal from `dispatchOrder()` is a real problem worth surfacing.
     */
    public function shouldDispatch(Order $order): bool
    {
        $config = (array) config('services.nawris', []);

        if (trim((string) ($config['authentication_key'] ?? '')) === '') {
            return false;
        }

        $order->loadMissing('city');

        return $order->fulfilment_type === FulfilmentType::Delivery
            && $order->city?->nawris_government_id !== null
            && trim((string) $order->city?->nawris_government_id) !== '';
    }

    /**
     * Tell Nawris the COD moved.
     *
     * **Safe to call whenever an order's money changes**, including when nothing is out with the
     * carrier: it answers with null rather than refusing, so the payment path does not have to
     * know whether this order happens to be on a courier's van. That is what keeps the carrier
     * out of the ledger's business.
     */
    public function syncMoneyFor(Order $order): ?NawrisParcel
    {
        $parcel = $this->openParcelFor($order);

        return $parcel !== null ? ($this->edit)($parcel) : null;
    }

    /**
     * Tell Nawris the COD moved, and say how it went — null when nothing is out.
     *
     * **Never throws for their sake.** The money that triggered this is already written and must
     * stand; a refusal is kept on the parcel instead — `sync_failed_at` and their reason — and
     * logged at warning, so it shows on the order and in the log rather than vanishing. It vanished
     * before: their exceptions are `ShouldntReport`, so `rescue(report: true)` reported nothing,
     * and the courier collected the old amount from customers who had already paid.
     *
     * Anything that is not theirs — a bug of ours — is still reported, by `rescue` itself.
     */
    public function tellAboutMoney(Order $order): ?NawrisMoneySync
    {
        return $this->tell($order, null);
    }

    /**
     * Tells Nawris who pays their fee now — the same whole-payload edit, the same refusal path.
     *
     * Every edit already sends what the orders say, so this differs from {@see tellAboutMoney()}
     * only in what a refusal is reported as: the courier will still charge the door as before.
     */
    public function tellAboutPayer(Order $order): ?NawrisMoneySync
    {
        return $this->tell($order, $order->delivery_paid_by);
    }

    /**
     * The other orders in this order's open parcel, by id — the ones a change of who pays takes
     * with it, because their parcel holds one setting. Empty when there is no open parcel or it
     * holds this order alone.
     *
     * @return list<Order>
     */
    public function parcelSiblingsOf(Order $order): array
    {
        $parcel = $this->openParcelFor($order);

        if ($parcel === null) {
            return [];
        }

        return $parcel->orders()
            ->whereKeyNot($order->getKey())
            ->orderBy('orders.id')
            ->get()
            ->all();
    }

    private function tell(Order $order, ?DeliveryPayer $payer): ?NawrisMoneySync
    {
        $parcel = $this->openParcelFor($order);

        if ($parcel === null) {
            return null;
        }

        $asked = (string) $parcel->amount_to_collect;

        return rescue(
            function () use ($parcel, $asked, $payer): NawrisMoneySync {
                $told = ($this->edit)($parcel);

                return new NawrisMoneySync($told, true, $asked, (string) $told->amount_to_collect, payer: $payer);
            },
            fn (Throwable $refusal): NawrisMoneySync => $this->refused($parcel, $asked, $refusal, $payer),
        );
    }

    /** Kept on the parcel and in the log, so a refused edit is somebody's to put right. */
    private function refused(NawrisParcel $parcel, string $asked, Throwable $refusal, ?DeliveryPayer $payer = null): NawrisMoneySync
    {
        $reason = Str::limit($refusal->getMessage(), 490);

        $parcel->forceFill(['sync_failed_at' => now(), 'sync_error' => $reason])->save();

        Log::channel((string) config('services.nawris.log_channel', 'nawris'))->warning('nawris.edit_refused', [
            'parcel' => $parcel->code,
            'reference' => $parcel->reference,
            'reason' => $refusal->getMessage(),
        ]);

        $orders = $parcel->orders()->get()->sortBy(fn (Order $order): int => (int) $order->getKey())->values()->all();

        return new NawrisMoneySync(
            $parcel,
            false,
            $asked,
            $orders === [] ? $asked : $this->payload->amountToCollectFor($orders),
            $reason,
            $payer,
        );
    }

    /**
     * Delete the parcel at the carrier and close ours, freeing the order to be sent again.
     *
     * Answers `null` when there is nothing out, so pressing it twice is a person checking rather
     * than an error — the same courtesy {@see cancelShipmentFor} extends.
     */
    public function deleteShipmentFor(Order $order): ?NawrisParcel
    {
        $parcel = $this->openParcelFor($order);

        return $parcel !== null ? ($this->delete)($parcel) : null;
    }

    /**
     * Let go of the parcel without telling the carrier, for one they already deleted themselves.
     *
     * Releases every order in it, not only this one — see {@see DetachNawrisParcel}.
     */
    public function detachParcelFrom(Order $order): ?NawrisParcel
    {
        $parcel = $this->openParcelFor($order);

        return $parcel !== null ? ($this->detach)($parcel) : null;
    }

    /**
     * Take an order's open parcel off the road when «جاري التوصيل» is undone.
     *
     * **Deleted at Nawris, unless they deleted it already.** Their portal leaves a parcel at code
     * 9 when somebody deletes it there; asking them to delete it again only earns an error, so
     * that one is unlinked here with no call — the two buttons on the order screen, picked for
     * the person. Answers `null` when there is nothing open.
     *
     * Throws whatever the call throws; the caller decides what a failure means, because by then
     * the order has already moved back.
     */
    public function releaseParcelFor(Order $order): ?NawrisParcel
    {
        $parcel = $this->openParcelFor($order);

        if ($parcel === null) {
            return null;
        }

        return $this->wasDeletedAtCarrier($parcel) ? ($this->detach)($parcel) : ($this->delete)($parcel);
    }

    /**
     * Whether Nawris's last word on the parcel is that it was deleted.
     *
     * Code 9 is left out of {@see NawrisStatusCode} on purpose: that enum moves orders, and a
     * deletion moves none. Read here only to choose between deleting and unlinking.
     */
    public function wasDeletedAtCarrier(NawrisParcel $parcel): bool
    {
        return $parcel->remote_status_code === self::REMOTE_STATUS_DELETED;
    }

    /**
     * The other orders lodged in the same parcel, lowest id first.
     *
     * @return list<int>
     */
    public function otherOrdersIn(NawrisParcel $parcel, Order $order): array
    {
        return NawrisParcelOrder::query()
            ->where('nawris_parcel_id', $parcel->getKey())
            ->where('order_id', '!=', $order->getKey())
            ->orderBy('order_id')
            ->pluck('order_id')
            ->map(fn ($id): int => (int) $id)
            ->values()
            ->all();
    }

    /**
     * Call off a live shipment.
     *
     * Does **not** move the order — see {@see CancelNawrisParcel}. The goods still have to come
     * home, and they come home the ordinary way.
     */
    public function cancelShipmentFor(Order $order): ?NawrisParcel
    {
        $parcel = $this->openParcelFor($order);

        return $parcel !== null ? ($this->cancel)($parcel) : null;
    }

    /** Send a returned parcel out again, under a new code and a new row. */
    public function resendFor(Order $order): ?NawrisParcel
    {
        $parcel = NawrisParcel::query()
            ->whereHas('links', fn ($q) => $q->where('order_id', $order->getKey()))
            ->latest('id')
            ->first();

        return $parcel !== null ? ($this->resend)($parcel) : null;
    }

    /**
     * Refuses when Nawris is the one that said this order was delivered.
     *
     * Asked by the controller before a delivery is undone — `Order` may not know that a carrier
     * exists, so the domain action cannot ask it. **The latest parcel decides**, read the way
     * {@see parcelCodesFor()} reads it: a resent order sits in several parcels, and only the most
     * recent one describes the delivery being undone.
     *
     * @throws DeliveryWasReportedByTheCarrier
     */
    public function refuseIfCarrierReportedDelivery(Order $order): void
    {
        $parcel = $this->parcelThatReportedDelivery($order);

        if ($parcel !== null) {
            throw DeliveryWasReportedByTheCarrier::make((string) ($parcel->code ?? $parcel->getKey()));
        }
    }

    /**
     * Whether Nawris is the one that said this order was delivered — the same reading as the
     * refusal above, as a fact. «تراجع عن الحالة» allows that undo with a warning instead
     * (ORDER-STATUS-UNDO.md, decision ١٨).
     */
    public function carrierReportedDelivery(Order $order): bool
    {
        return $this->parcelThatReportedDelivery($order) !== null;
    }

    private function parcelThatReportedDelivery(Order $order): ?NawrisParcel
    {
        $parcel = NawrisParcel::query()
            ->whereHas('links', fn ($q) => $q->where('order_id', $order->getKey()))
            ->latest('id')
            ->first();

        return $parcel !== null && $parcel->remote_status_code === NawrisStatusCode::Delivered->value
            ? $parcel
            : null;
    }

    /**
     * The parcel an order is currently out with, if any.
     *
     * Reads `closed_at` rather than a status, which is what makes "still out there" a query.
     */
    /**
     * هل للطلبية طردٌ لدى النورس لم يُغلق بعد — في الطريق، فالمالُ إن دُفع فهو في يد المندوب.
     *
     * بالمعرّف لا بالنموذج، فيسأله من لا يحمل الطلبية: الخزينة حين تقترح حساب «تلقائي»، والدفعة
     * حين تختار حسابها. انظر {@see openParcelFor()} للقراءة نفسها.
     */
    public function hasParcelOnTheRoad(int $orderId): bool
    {
        return NawrisParcel::query()
            ->whereNull('closed_at')
            ->whereHas('links', fn ($q) => $q->where('order_id', $orderId))
            ->exists();
    }

    public function openParcelFor(Order $order): ?NawrisParcel
    {
        return NawrisParcel::query()
            ->whereNull('closed_at')
            ->whereHas('links', fn ($q) => $q->where('order_id', $order->getKey()))
            ->first();
    }

    /**
     * The carrier's code for each of a page of orders, keyed by order id.
     *
     * **What lets an order screen show «كود النورس» without `Order` learning that a carrier
     * exists.** The back-reference a relation would need is the cycle RULES §3 forbids — see
     * {@see ordersNotLodged()}, which refuses the same convenience for the same reason. The table
     * name is the seam: this context already knows it, and a controller that is allowed to know
     * both hands the answer to the resource.
     *
     * **The latest link wins.** A resent order sits in more than one parcel over its life, and
     * the code a person reads off the screen has to be the one on the label in the courier's hand
     * — so the rows are walked newest link first and the first one per order is kept. `is_open`
     * comes from `closed_at`, the same reading «ما زال في الطريق» is built on everywhere else.
     *
     * A parcel whose code has not come back yet is skipped rather than published as null: that
     * instant exists only between building the row and the carrier's response, and «كود النورس:
     * لا شيء» is a worse answer than no line at all.
     *
     * **`shared_with` names the other orders in the same parcel**, empty for a parcel of one. It is
     * what lets the order screen say «ضمن طرد مشترك مع …», and lets every button that acts on the
     * parcel say which other orders it will take with it. One more query for the whole page, not
     * one per order.
     *
     * @param  list<int>  $orderIds
     * @return array<int, array{code: string, bar_code: ?string, is_open: bool, money_out_of_sync: bool, nawris_asks: string, sync_error: ?string, nawris_payer: ?string, shared_with: list<array{id: int, code: string}>}>
     */
    public function parcelCodesFor(array $orderIds): array
    {
        if ($orderIds === []) {
            return [];
        }

        $rows = DB::table('nawris_parcel_orders as l')
            ->join('nawris_parcels as p', 'p.id', '=', 'l.nawris_parcel_id')
            ->whereIn('l.order_id', $orderIds)
            ->whereNull('l.deleted_at')
            ->whereNull('p.deleted_at')
            ->whereNotNull('p.code')
            ->orderByDesc('l.id')
            ->get([
                'l.order_id', 'l.nawris_parcel_id', 'p.code', 'p.bar_code', 'p.closed_at',
                'p.amount_to_collect', 'p.sync_failed_at', 'p.sync_error', 'p.shipment_on_sender',
            ]);

        $latest = [];

        foreach ($rows as $row) {
            // Newest first, so the first one seen for an order is the one to keep.
            $latest[(int) $row->order_id] ??= $row;
        }

        $members = $this->ordersInParcels(
            array_values(array_unique(array_map(fn ($row): int => (int) $row->nawris_parcel_id, $latest))),
        );

        $codes = [];

        foreach ($latest as $orderId => $row) {
            $codes[$orderId] = [
                'code' => (string) $row->code,
                'bar_code' => $row->bar_code === null ? null : (string) $row->bar_code,
                'is_open' => $row->closed_at === null,
                // Our last change of money never reached Nawris: the red line on the order, with
                // what they still hold for us (without their fee) and their reason.
                'money_out_of_sync' => $row->closed_at === null && $row->sync_failed_at !== null,
                'nawris_asks' => Money::round((string) $row->amount_to_collect),
                'sync_error' => $row->sync_error === null ? null : (string) $row->sync_error,
                // Who Nawris has paying their fee, as far as we know — `recipient`, `us`, or null.
                // The order screen compares it with the order's own answer: when they differ, a
                // change of ours did not reach them and the courier will charge as Nawris says.
                'nawris_payer' => NawrisParcelTerms::payerFor(
                    $row->shipment_on_sender === null ? null : (int) $row->shipment_on_sender,
                )?->value,
                'shared_with' => array_values(array_filter(
                    $members[(int) $row->nawris_parcel_id] ?? [],
                    fn (array $member): bool => $member['id'] !== $orderId,
                )),
            ];
        }

        return $codes;
    }

    /**
     * Every live order in each of these parcels, by parcel id, in id order.
     *
     * @param  list<int>  $parcelIds
     * @return array<int, list<array{id: int, code: string}>>
     */
    private function ordersInParcels(array $parcelIds): array
    {
        if ($parcelIds === []) {
            return [];
        }

        $rows = DB::table('nawris_parcel_orders as l')
            ->join('orders as o', 'o.id', '=', 'l.order_id')
            ->whereIn('l.nawris_parcel_id', $parcelIds)
            ->whereNull('l.deleted_at')
            ->whereNull('o.deleted_at')
            ->orderBy('o.id')
            ->get(['l.nawris_parcel_id', 'o.id', 'o.code']);

        $members = [];

        foreach ($rows as $row) {
            $members[(int) $row->nawris_parcel_id][] = ['id' => (int) $row->id, 'code' => (string) $row->code];
        }

        return $members;
    }

    /**
     * Orders that left as deliveries but were never lodged with the carrier.
     *
     * **The outbound twin of «وصل ولم يُعالَج».** Because the carrier call happens after the
     * status change commits, a failure leaves an order at «جاري التوصيل» with no parcel and no
     * webhook that will ever arrive for it. Nothing is wrong with the order — it simply is not
     * lodged — so this is a queue to work, and it wants an alert rather than a screen somebody
     * remembers to open.
     *
     * **Written as a raw `whereNotExists` rather than as a relation on `Order`.** A
     * `$order->nawrisLinks()` relation would be convenient and would make `Order` import
     * `Carrier` — a back-reference from the context this one depends on, which is the cycle
     * RULES.md §3 forbids. The table name is the seam instead: this context already knows it,
     * and `Order` stays ignorant that a carrier exists.
     *
     * @return Builder<Order>
     */
    public function ordersNotLodged(): Builder
    {
        return Order::query()
            ->where('status', OrderStatus::OutForDelivery->value)
            ->whereHas('city', fn ($city) => $city->whereNotNull('nawris_government_id'))
            ->whereNotExists(
                fn ($link) => $link->select(DB::raw('1'))
                    ->from('nawris_parcel_orders')
                    ->whereColumn('nawris_parcel_orders.order_id', 'orders.id')
                    ->whereNull('nawris_parcel_orders.deleted_at'),
            );
    }

    /**
     * Queue a geography sync, unless one is already running.
     *
     * A `running` row older than 15 minutes is a run that died without marking itself. It is
     * marked failed first, so it does not block and the screen stops calling it "running": the
     * lock's own 15-minute lifetime expires with it.
     *
     * @throws NawrisGeographySyncAlreadyRunning
     */
    public function startGeographySync(NawrisGeographyTrigger $trigger, bool $dryRun, ?int $userId): NawrisGeographyRun
    {
        NawrisGeographyRun::query()
            ->where('status', 'running')
            ->where('started_at', '<=', now()->subMinutes(15))
            ->update([
                'status' => 'failed',
                'error' => NawrisGeographyRun::STOPPED_UNFINISHED,
                'finished_at' => now(),
            ]);

        $running = NawrisGeographyRun::query()
            ->where('status', 'running')
            ->exists();

        if ($running) {
            throw NawrisGeographySyncAlreadyRunning::make();
        }

        $run = $this->startGeographyRun($trigger, $dryRun, $userId);

        SyncNawrisGeographyJob::dispatch($run->id);

        return $run;
    }

    /**
     * The log row of one sync, in `running`, without queueing anything: the console runs it inline.
     */
    public function startGeographyRun(NawrisGeographyTrigger $trigger, bool $dryRun, ?int $userId): NawrisGeographyRun
    {
        return NawrisGeographyRun::query()->forceCreate([
            'trigger' => $trigger,
            'dry_run' => $dryRun,
            'user_id' => $userId,
            'status' => 'running',
            'started_at' => now(),
        ]);
    }

    /**
     * Run the sync now, under a lock, and mark the run failed if anything stops it.
     *
     * The job and the command both come through here, so both leave the same trail. A failure is
     * recorded and then rethrown for the caller to report; a run that could not take the lock is
     * recorded and returned.
     */
    public function runGeographySync(NawrisGeographyRun $run): NawrisGeographyRun
    {
        $result = Cache::lock('nawris:geography-sync', 900)->get(
            fn (): NawrisGeographyRun => rescue(
                fn (): NawrisGeographyRun => ($this->syncGeography)($run),
                function (Throwable $e) use ($run): void {
                    $run->markFailed($e->getMessage());

                    throw $e;
                },
                report: true,
            ),
        );

        if ($result === false) {
            $run->markFailed(NawrisGeographySyncAlreadyRunning::make()->getMessage());

            return $run;
        }

        return $result;
    }

    /**
     * Carry out a pending geography change an admin agreed with.
     *
     * @param  string|null  $regionName  the name for a new region, when the admin typed one
     *
     * @throws NawrisGeographyChangeAlreadyDecided
     */
    public function approveGeographyChange(NawrisGeographyChange $change, int $userId, ?string $regionName = null): NawrisGeographyChange
    {
        return $this->decideGeography->approve($change, $userId, $regionName);
    }

    /**
     * Turn a pending geography change down; the same difference is never raised again.
     *
     * @throws NawrisGeographyChangeAlreadyDecided
     */
    public function rejectGeographyChange(NawrisGeographyChange $change, int $userId): NawrisGeographyChange
    {
        return $this->decideGeography->reject($change, $userId);
    }

    /**
     * Turn down every pending new area of one city at once, and say how many that was.
     */
    public function rejectNewAreasFor(int $cityId, int $userId): int
    {
        return $this->decideGeography->rejectNewAreas($cityId, $userId);
    }

    /**
     * Sync runs, newest first.
     *
     * @return Builder<NawrisGeographyRun>
     */
    public function geographyRuns(): Builder
    {
        return NawrisGeographyRun::query()->latest('id');
    }

    /**
     * Geography changes by where they stand, newest first.
     *
     * `decided` is every way a change ends without being applied by the sync itself: approved,
     * rejected, or superseded by a newer finding.
     *
     * **Pending new areas come last.** A first run raises one per Nawris area we lack, hundreds
     * of them, after the few city-level rows; newest first alone would push a missing city
     * past the pages anybody reads.
     *
     * @param  'pending'|'applied'|'decided'  $filter
     * @return Builder<NawrisGeographyChange>
     */
    public function geographyChanges(string $filter): Builder
    {
        $statuses = match ($filter) {
            'applied' => [NawrisGeographyChangeStatus::Applied],
            'decided' => [
                NawrisGeographyChangeStatus::Approved,
                NawrisGeographyChangeStatus::Rejected,
                NawrisGeographyChangeStatus::Superseded,
            ],
            default => [NawrisGeographyChangeStatus::Pending],
        };

        return NawrisGeographyChange::query()
            ->with(['city', 'region', 'decidedBy'])
            ->whereIn('status', array_map(fn (NawrisGeographyChangeStatus $s): string => $s->value, $statuses))
            // A plain CASE, which every database we run reads the same way.
            ->when($filter === 'pending', fn (Builder $query) => $query->orderByRaw(
                'CASE WHEN kind = ? THEN 1 ELSE 0 END',
                [NawrisGeographyChangeKind::AreaNew->value],
            ))
            ->latest('id');
    }

    /**
     * The orders a lost city or region link hurts: not sent yet, using that city or region.
     *
     * Any other kind of change names no such orders, so the answer is an empty query.
     *
     * @return Builder<Order>
     */
    public function ordersAwaitingGeographyChange(NawrisGeographyChange $change): Builder
    {
        $awaiting = new OrdersAwaitingNawrisDestination;

        return match ($change->kind) {
            NawrisGeographyChangeKind::CityMissing => $awaiting->forCity((int) $change->city_id),
            NawrisGeographyChangeKind::RegionMissing => $awaiting->forRegion((int) $change->region_id),
            default => Order::query()->whereRaw('1 = 0'),
        };
    }
}
