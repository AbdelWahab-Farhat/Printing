<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Inventory\InventoryService;
use App\Domain\Order\DTOs\UndoContext;
use App\Domain\Order\Enums\ManufacturingCostType;
use App\Domain\Order\Enums\OrderFlow;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\PaymentMethod;
use App\Domain\Order\Enums\UndeliveredDisposition;
use App\Domain\Order\Exceptions\OrderStatusUndoRefused;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderPayment;
use App\Domain\Order\Models\OrderStatusTransition;
use App\Domain\Order\Models\ProductionCostEntry;
use App\Domain\Order\Support\CheckoutDeposit;
use App\Domain\Order\Support\RedrawGuard;
use App\Domain\Order\Support\StatusUndoPlan;
use App\Domain\Order\Support\UndoQuestion;
use App\Support\DecimalText;
use App\Support\Exceptions\DomainException;
use Illuminate\Support\Carbon;

/**
 * Works out what «تراجع عن الحالة» would do to an order — Docs/orders/ORDER-STATUS-UNDO.md §٢.
 *
 * **Read-only.** It writes nothing, so the preview can call it freely; the undo calls it again
 * under the order's lock and acts on the same answer.
 *
 * **One step back, to the move that put the order where it stands.** The destination is that
 * move's `from_status`, read from {@see Order::liveTransitions()} — never chosen. What is reversed
 * is what that move did, read from its `effects`; a move written before effects were kept is
 * worked out from the order's own columns where that is safe, and refused by name where it is
 * not.
 */
final class PlanStatusUndo
{
    /** How close a column's stamp must be to a move's row to say the move wrote it. */
    private const SAME_MOVE_SECONDS = 10;

    /** Statuses this button takes back. The rest are refused by name. */
    private const UNDOABLE = [
        OrderStatus::NoDeposit,
        OrderStatus::AwaitingDeposit,
        OrderStatus::DepositPaid,
        OrderStatus::Designing,
        OrderStatus::Shortage,
        OrderStatus::Preparing,
        OrderStatus::ReadyToPrint,
        OrderStatus::Printing,
        OrderStatus::Manufacturing,
        OrderStatus::Ready,
        OrderStatus::OfficePickup,
        OrderStatus::OutForDelivery,
        OrderStatus::Delivered,
        OrderStatus::Settled,
        OrderStatus::Cancelled,
    ];

    public function __construct(
        private readonly InventoryService $inventory,
        private readonly GuardShelfCovers $guardShelfCovers,
    ) {}

    public function __invoke(Order $order, UndoContext $context = new UndoContext): StatusUndoPlan
    {
        $plan = new StatusUndoPlan($order->status);

        // **A refusal is recorded, never thrown** — the preview reports it as a sentence, and the
        // repo catches nothing (ErrorHandlingTest). Every step below stops at the first one.
        $this->plan($order, $context, $plan);

        return $plan;
    }

    /**
     * The order's own status write the move made, read off the move's row — or, for an older
     * move, the stamp of the visit before it.
     *
     * @return array<string, mixed>
     */
    public static function columnsBefore(Order $order, StatusUndoPlan $plan): array
    {
        if ($plan->effects !== null) {
            return $plan->effects->columnsBefore();
        }

        $columns = [];
        $column = $plan->from->timestampColumn();

        if ($column !== null) {
            $columns[$column] = self::previousVisit($order, $plan)?->created_at;
        }

        return $columns + match ($plan->from) {
            OrderStatus::OutForDelivery => ['shipping_company_id' => null, 'shipping_company' => null, 'courier_phone' => null],
            OrderStatus::DepositPaid => ['deposit_claimed_by' => null, 'deposit_payment_id' => null],
            OrderStatus::AwaitingDeposit => ['deposit_expected_amount' => null, 'deposit_expected_method' => null],
            default => [],
        } + ($plan->returnsStock ? ['stock_deducted_at' => null, 'fulfillment_warehouse_id' => null] : []);
    }

    private function plan(Order $order, UndoContext $context, StatusUndoPlan $plan): void
    {
        $from = $order->status;

        if ($order->trashed()) {
            $this->refuse($plan, OrderStatusUndoRefused::archived());

            return;
        }

        if ($order->isInstant()) {
            $this->refuse($plan, OrderStatusUndoRefused::instant());

            return;
        }

        if (! in_array($from, self::UNDOABLE, true)) {
            $this->refuse($plan, OrderStatusUndoRefused::notFromHere($from));

            return;
        }

        $live = $order->liveTransitions();
        $move = $live === [] ? null : $live[array_key_last($live)];

        if ($move === null || $move->from_status === null) {
            $this->refuse($plan, OrderStatusUndoRefused::nothingBefore());

            return;
        }

        if ($move->to_status !== $from) {
            $this->refuse($plan, OrderStatusUndoRefused::historyDisagrees());

            return;
        }

        $plan->move = $move;
        $plan->to = $move->from_status;
        $plan->effects = $move->transitionEffects();

        match ($from) {
            OrderStatus::NoDeposit => $this->planNoDeposit($order, $plan),
            OrderStatus::AwaitingDeposit => $this->planAwaitingDeposit($plan),
            OrderStatus::DepositPaid => $this->planDepositPaid($order, $plan),
            OrderStatus::Designing => $this->planDesigning($order, $plan),
            OrderStatus::Shortage => $this->planShortage($context, $plan),
            OrderStatus::Preparing => $this->planPreparing($order, $plan),
            OrderStatus::ReadyToPrint => $this->planReadyToPrint($order, $plan),
            OrderStatus::Printing => $this->planPrinting($order, $plan),
            OrderStatus::Manufacturing => null,
            OrderStatus::Ready => $this->planReady($order, $plan),
            OrderStatus::OfficePickup => $this->planOfficePickup($order, $plan),
            OrderStatus::OutForDelivery => $this->planOutForDelivery($context, $plan),
            OrderStatus::Delivered => $this->planDelivered($order, $context, $plan),
            OrderStatus::Settled => $this->planSettled($order, $plan),
            OrderStatus::Cancelled => $this->planCancelled($order, $plan),
            default => $this->refuse($plan, OrderStatusUndoRefused::notFromHere($from)),
        };
    }

    private function refuse(StatusUndoPlan $plan, DomainException $why): void
    {
        $plan->refuse($why->userMessage());
    }

    // ── one per status ───────────────────────────────────────────────────────────────────

    private function planNoDeposit(Order $order, StatusUndoPlan $plan): void
    {
        $probe = clone $order;
        $probe->status = OrderStatus::New;

        if ($plan->to === OrderStatus::New && CheckoutDeposit::isOfferedAfterReview($probe)) {
            $plan->warnings[] = 'الطلبية من تطبيق العميل: يعود خيار العربون مفتوحاً له في التطبيق.';
        }
    }

    private function planAwaitingDeposit(StatusUndoPlan $plan): void
    {
        // A walk back out of «عربون مدفوع» that reversed its deposit: undoing it means the money
        // arrived after all, which is a payment to record, not an undo.
        if ($plan->to === OrderStatus::DepositPaid) {
            if ($plan->effects === null) {
                $this->refuse($plan, OrderStatusUndoRefused::olderMove());
            } elseif ($plan->effects->reversedPaymentId() !== null) {
                $this->refuse($plan, OrderStatusUndoRefused::because('هذه الخطوة عكست دفعة العربون — التراجع عنها يعني تسجيل المال من جديد. سجّله من شاشة الدفعات.'));
            }

            return;
        }

        $plan->consequences[] = 'يُمسح العربون المطلوب وطريقة دفعه.';
    }

    private function planDepositPaid(Order $order, StatusUndoPlan $plan): void
    {
        if ($order->is_deposit_received) {
            $this->refuse($plan, OrderStatusUndoRefused::because('أكّد موظفٌ استلام هذا العربون — أزل التأكيد أولاً.'));

            return;
        }

        /** @var OrderPayment|null $payment */
        $payment = $order->depositPayment()->first();

        if ($payment === null || $payment->isReversed()) {
            return;
        }

        if ($payment->isReviewed()) {
            $this->refuse($plan, OrderStatusUndoRefused::because('رُوجعت دفعة العربون — أزل المراجعة أولاً.'));

            return;
        }

        $plan->paymentId = (int) $payment->getKey();
        $amount = DecimalText::trim((string) $payment->amount);

        $plan->consequences[] = $payment->method === PaymentMethod::Wallet
            ? "تُعكس دفعة العربون {$amount} د.ل وترجع إلى محفظة العميل."
            : "تُعكس دفعة العربون {$amount} د.ل.";
    }

    private function planDesigning(Order $order, StatusUndoPlan $plan): void
    {
        if (CancelAutomaticDesignTickets::untouched($order)->exists()) {
            $plan->consequences[] = 'تُلغى تذكرة التصميم الآلية التي لم يعمل عليها أحد.';
        }
    }

    private function planShortage(UndoContext $context, StatusUndoPlan $plan): void
    {
        if ($plan->effects === null) {
            $this->refuse($plan, OrderStatusUndoRefused::olderMove());

            return;
        }

        if ($context->shortagePurchasesRecorded) {
            $this->refuse($plan, OrderStatusUndoRefused::because('سُجّلت مشترياتٌ على نواقص هذه الطلبية — اعكسها من شاشة النواقص أولاً.'));

            return;
        }

        $plan->consequences[] = 'تُلغى النواقص التي أُعلنت مع هذه الخطوة، وتعود الفاتورة كما كانت.';
    }

    private function planPreparing(Order $order, StatusUndoPlan $plan): void
    {
        if ($plan->to === OrderStatus::Shortage) {
            if ($plan->effects === null) {
                $this->refuse($plan, OrderStatusUndoRefused::olderMove());

                return;
            }

            $items = $order->items()->get()->keyBy('id');

            foreach ($plan->effects->shortagesBefore() as $itemId => $before) {
                $item = $items->get($itemId);

                if ($item instanceof OrderItem && bccomp($before, (string) ($item->shortage_quantity ?? '0'), 3) > 0) {
                    $plan->consequences[] = 'يعود ناقصاً '.DecimalText::trim($before).' '.$item->stockUnit()->label()
                        .' من «'.self::lineName($item).'» — ما كُتب أنه وصل يُسحب، والمشتريات تبقى.';
                }
            }
        }

        if ($plan->effects?->approvedDesignId() !== null) {
            $plan->warnings[] = 'اعتماد التصميم الذي تمّ مع هذه الخطوة يبقى.';
        }
    }

    private function planReadyToPrint(Order $order, StatusUndoPlan $plan): void
    {
        if (! $this->moveDrewStock($order, $plan)) {
            return;
        }

        $atThePress = $order->transitions()
            ->where('id', '>', $plan->move->getKey())
            ->where('to_status', OrderStatus::Printing->value)
            ->exists();

        $this->planStockReturn($order, $plan, askPrinted: $atThePress);

        if ($atThePress) {
            $plan->warnings[] = 'الطلبية دخلت «قيد الطباعة» بعد السحب — ما طُبع يُسجَّل هالكاً ولا يعود إلى المخزن.';
        }
    }

    private function planPrinting(Order $order, StatusUndoPlan $plan): void
    {
        if ($order->stock_deducted_at !== null && $order->production_flow !== OrderFlow::NoProduction) {
            $plan->warnings[] = 'لا مخزون يتحرّك الآن. إن طُبع شيء فسيُسأل عنه عند التراجع عن «جاهزة للطباعة».';
        }
    }

    private function planReady(Order $order, StatusUndoPlan $plan): void
    {
        $ids = $plan->effects !== null
            ? $plan->effects->productionCostEntryIds()
            : $this->olderCostEntryIds($order, $plan);

        $standing = ProductionCostEntry::query()
            ->whereIn('id', $ids)
            ->whereNull('reverses_entry_id')
            ->whereDoesntHave('reversal')
            ->get();

        if ($standing->isNotEmpty()) {
            $plan->costEntryIds = $standing->pluck('id')->map(fn ($id): int => (int) $id)->all();
            $total = DecimalText::trim((string) $standing->reduce(
                fn (string $sum, ProductionCostEntry $entry): string => bcadd($sum, (string) $entry->amount, 2),
                '0',
            ));
            $plan->consequences[] = "تُلغى تكاليف الإنتاج ({$total} د.ل) وتُحسب من جديد عند «جاهزة» التالية.";
        }

        if ($plan->effects?->didRestateStock()) {
            $plan->warnings[] = 'الكمية التي صُحّحت عند «جاهزة» تبقى كما هي.';
        }

        if ($this->moveDrewStock($order, $plan)) {
            $this->planStockReturn($order, $plan, askPrinted: $order->production_flow !== OrderFlow::NoProduction);
        }
    }

    private function planOfficePickup(Order $order, StatusUndoPlan $plan): void
    {
        if ($order->ready_message_sent_at !== null) {
            $plan->consequences[] = 'تُمسح علامة «أُرسلت رسالة الجاهزية».';
            $plan->warnings[] = 'أُبلغ الزبون أن طلبيته جاهزة — أخبره بالتغيير.';
        }
    }

    private function planOutForDelivery(UndoContext $context, StatusUndoPlan $plan): void
    {
        if ($context->parcelOnTheRoad) {
            $code = $context->parcelCode ?? '';

            if ($context->parcelSharedWith !== []) {
                $others = implode('، ', array_map(fn (int $id): string => "#{$id}", $context->parcelSharedWith));
                $this->refuse($plan, OrderStatusUndoRefused::because("شحنة النورس {$code} تضمّ أيضاً الطلبيات {$others} — حذفها يسحبها كلّها، فلا تُحذف تلقائياً."));

                return;
            }

            // The parcel goes after the order has moved back, never before: deleted first and
            // then refused, the order would be left on the road with nothing behind it.
            if ($context->parcelGoneAtCarrier) {
                $plan->consequences[] = "شحنة النورس {$code} محذوفة لديهم أصلاً — يُفكّ ربطها بالطلبية هنا.";
            } else {
                $plan->consequences[] = "تُحذف شحنة النورس {$code} لديهم تلقائياً.";
                $plan->warnings[] = 'إن رفض النورس الحذف يتمّ التراجع مع ذلك وتبقى الشحنة لديهم — احذفها من قائمة ⋮ في الطلبية، وإلا قد تعيد تحديثاتهم الطلبية إلى «جاري التوصيل».';
            }
        }

        $plan->consequences[] = 'تُمسح شركة التوصيل ورقم المندوب.';
    }

    private function planDelivered(Order $order, UndoContext $context, StatusUndoPlan $plan): void
    {
        $plan->consequences[] = 'ربح المستثمرين المسجّل عند التسليم يُعكس.';

        if ($order->wasDeliveredPartly()) {
            $this->planPartialDelivery($order, $plan);

            if ($plan->isRefused()) {
                return;
            }
        }

        $this->planPaymentWithTheMove($order, $plan);

        if ($context->carrierReportedDelivery) {
            $plan->warnings[] = 'النورس سجّلت هذا التسليم — سطر الطلبية في ملف تسويتها سيُرفض ما دامت ليست «تم الاستلام».';
        }
    }

    private function planSettled(Order $order, StatusUndoPlan $plan): void
    {
        $plan->consequences[] = 'تُعكس تسوية الخزينة: يرجع المال إلى عهدة من كان يحمله.';

        $this->planPaymentWithTheMove($order, $plan);
    }

    private function planCancelled(Order $order, StatusUndoPlan $plan): void
    {
        if ($order->stock_deducted_at !== null) {
            $plan->warnings[] = 'ما رجع إلى المخزن عند الإلغاء لا يُسحب من جديد تلقائياً.';
        }
    }

    // ── shared pieces ────────────────────────────────────────────────────────────────────

    private function planStockReturn(Order $order, StatusUndoPlan $plan, bool $askPrinted): void
    {
        $refusal = RedrawGuard::refusal($order);

        if ($refusal !== null) {
            $this->refuse($plan, $refusal);

            return;
        }

        $warehouse = $this->inventory->warehouseName((int) $order->fulfillment_warehouse_id) ?? '';
        $investorStock = false;

        foreach ($order->items()->with('variant.stockItem')->orderBy('id')->get() as $item) {
            if ($item->fulfillment_stock_movement_id === null) {
                continue;
            }

            $drawn = $item->drawnStockQuantity();
            $unit = $item->stockUnit()->label();

            $plan->consequences[] = 'يرجع '.DecimalText::trim($drawn)." {$unit} من «".self::lineName($item)."» إلى «{$warehouse}».";

            if ($askPrinted) {
                $plan->questions[] = UndoQuestion::printed((int) $item->getKey(), self::lineName($item), $unit, $drawn);
            }

            $investorStock = $investorStock || $item->stock_purchased_at !== null;
        }

        if ($investorStock) {
            $plan->consequences[] = 'ما دُفع للمستثمرين عن بيع هذه البضاعة للمطبعة يُعكس بقدر ما يرجع منها.';
        }

        foreach (ReverseScrapLoss::standingScrapOf($order) as $entry) {
            $item = $entry->orderItem;

            $plan->questions[] = UndoQuestion::scrap(
                (int) $entry->getKey(),
                $item instanceof OrderItem ? self::lineName($item) : '',
                DecimalText::trim((string) $entry->quantity),
                $item instanceof OrderItem ? $item->stockUnit()->label() : '',
            );
        }

        $plan->consequences[] = 'تُمسح الكميات الموزونة، وتسأل «جاهزة للطباعة» التالية عنها من جديد.';
        $plan->returnsStock = true;
    }

    private function planPartialDelivery(Order $order, StatusUndoPlan $plan): void
    {
        $restock = [];
        $printed = [];

        foreach ($order->items()->with('variant.stockItem')->orderBy('id')->get() as $item) {
            if (bccomp((string) ($item->undelivered_quantity ?? '0'), '0', 3) <= 0) {
                continue;
            }

            $unit = $item->stockUnit()->label();

            if ($item->undelivered_disposition === UndeliveredDisposition::Restocked) {
                $back = (string) ($item->restocked_quantity ?? '0');
                $restock[] = ['item' => $item, 'figure' => bcadd($item->drawnStockQuantity(), $back, 3)];
                $plan->consequences[] = 'يُسحب من جديد '.DecimalText::trim($back)." {$unit} من «".self::lineName($item).'» — ما رجع إلى الرفّ عند التسليم الجزئي.';
            } else {
                $printed[] = DecimalText::trim((string) $item->undelivered_quantity)." {$unit} من «".self::lineName($item).'»';
            }
        }

        // Refuses with the shortfall by name — «المخزن فيه ١٥٠ فقط…».
        $shortfall = $restock === [] ? null : $this->guardShelfCovers->refusal($order, $restock, 'answers');

        if ($shortfall !== null) {
            $this->refuse($plan, $shortfall);

            return;
        }

        if ($printed !== []) {
            $plan->questions[] = UndoQuestion::stillHasPrintedBags(implode('، ', $printed));
            $plan->consequences[] = 'تُلغى خسارة الأكياس المطبوعة التي لم تُسلَّم.';
        }

        $plan->consequences[] = 'تعود الفاتورة إلى كامل كمّيتها.';
    }

    private function planPaymentWithTheMove(Order $order, StatusUndoPlan $plan): void
    {
        $paymentId = $plan->effects !== null
            ? $plan->effects->paymentId()
            : $this->olderPaymentId($order, $plan);

        if ($paymentId === null) {
            return;
        }

        $payment = OrderPayment::query()->whereKey($paymentId)->first();

        if ($payment === null || $payment->isReversed()) {
            return;
        }

        $plan->paymentId = $paymentId;
        $plan->questions[] = UndoQuestion::payment(DecimalText::trim((string) $payment->amount));
    }

    private function moveDrewStock(Order $order, StatusUndoPlan $plan): bool
    {
        if ($plan->effects !== null) {
            return $plan->effects->didDrawStock();
        }

        return self::sameMoment($order->stock_deducted_at, $plan->move->created_at);
    }

    /** @return list<int> */
    private function olderCostEntryIds(Order $order, StatusUndoPlan $plan): array
    {
        if (! self::sameMoment($order->ready_at, $plan->move->created_at)) {
            return [];
        }

        return ProductionCostEntry::query()
            ->where('order_id', $order->getKey())
            ->whereIn('cost_type', array_map(
                fn (ManufacturingCostType $type) => $type->value,
                array_filter(ManufacturingCostType::cases(), fn (ManufacturingCostType $type) => $type->isRateDriven()),
            ))
            ->whereBetween('incurred_at', self::window($plan->move->created_at))
            ->pluck('id')
            ->map(fn ($id): int => (int) $id)
            ->all();
    }

    private function olderPaymentId(Order $order, StatusUndoPlan $plan): ?int
    {
        $id = OrderPayment::query()
            ->where('order_id', $order->getKey())
            ->whereNull('reverses_payment_id')
            ->where('notes', "سُجِّلت مع نقل الطلبية إلى «{$plan->from->label()}»")
            ->whereBetween('created_at', self::window($plan->move->created_at))
            ->value('id');

        return $id === null ? null : (int) $id;
    }

    private static function previousVisit(Order $order, StatusUndoPlan $plan): ?OrderStatusTransition
    {
        $previous = null;

        foreach ($order->liveTransitions() as $transition) {
            if ((int) $transition->getKey() === (int) $plan->move->getKey()) {
                break;
            }

            if ($transition->to_status === $plan->from) {
                $previous = $transition;
            }
        }

        return $previous;
    }

    private static function sameMoment(?Carbon $stamp, ?Carbon $at): bool
    {
        return $stamp !== null && $at !== null
            && abs($stamp->diffInSeconds($at, false)) <= self::SAME_MOVE_SECONDS;
    }

    /** @return array{0: Carbon, 1: Carbon} */
    private static function window(Carbon $at): array
    {
        return [$at->copy()->subSeconds(self::SAME_MOVE_SECONDS), $at->copy()->addSeconds(self::SAME_MOVE_SECONDS)];
    }

    public static function lineName(OrderItem $item): string
    {
        return trim($item->product_name.' '.($item->variant_label ?? ''));
    }
}
