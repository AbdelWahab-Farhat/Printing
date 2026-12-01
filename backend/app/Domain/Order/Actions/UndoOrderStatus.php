<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\Order\DTOs\UndoAnswers;
use App\Domain\Order\DTOs\UndoContext;
use App\Domain\Order\Enums\ManufacturingCostType;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\ShortageRevision;
use App\Domain\Order\Enums\UndeliveredDisposition;
use App\Domain\Order\Events\OrderDeliveryUndone;
use App\Domain\Order\Events\OrderStatusUndone;
use App\Domain\Order\Events\OrderStockDrawn;
use App\Domain\Order\Exceptions\OrderStatusUndoRefused;
use App\Domain\Order\Exceptions\UndoNeedsAnswers;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderPayment;
use App\Domain\Order\Models\ProductionCostEntry;
use App\Domain\Order\Support\StatusUndoPlan;
use App\Domain\Order\Support\UndoQuestion;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;

/**
 * «تراجع عن الحالة» — one step back from wherever the order stands, as if the step never happened.
 * Docs/orders/ORDER-STATUS-UNDO.md.
 *
 * **What runs is what the person was shown.** The order is locked, its status is checked against
 * the one the screen showed, and {@see PlanStatusUndo} is asked again; a refusal or an unanswered
 * question stops everything before the first write. The whole undo is one transaction.
 *
 * **Not through `ChangeOrderStatus`, and no arm on the map** — for the reason the three older undos
 * give: the map stays a map of forward moves. «تم التسوية» and «إلغاء تام» hand over to the actions
 * built for them ({@see UnsettleOrder}, {@see ReinstateCancelledOrder}); every other status is
 * reversed here.
 *
 * **Staff are told, the customer is not** (decision ٤): {@see OrderStatusUndone}, not
 * `OrderStatusChanged`.
 */
final class UndoOrderStatus
{
    public function __construct(
        private readonly PlanStatusUndo $planUndo,
        private readonly RecordStatusTransition $record,
        private readonly RedrawOrderLineStock $redraw,
        private readonly ReverseScrapLoss $reverseScrap,
        private readonly RecordScrapLoss $recordScrap,
        private readonly ReverseOrderPayment $reversePayment,
        private readonly SetOrderShortages $setShortages,
        private readonly RecalculateOrderTotals $recalculateTotals,
        private readonly RecalculateOrderCogs $recalculateCogs,
        private readonly RecalculateOrderPayments $recalculatePayments,
        private readonly RecalculateOrderItemManufacturingCost $recalculateManufacturingCost,
        private readonly RecalculateOrderItemCost $recalculateItemCost,
        private readonly CancelAutomaticDesignTickets $cancelAutomaticTickets,
        private readonly UnsettleOrder $unsettle,
        private readonly ReinstateCancelledOrder $reinstate,
    ) {}

    /**
     * @param  OrderStatus  $expected  the status the screen showed when the person tapped
     *
     * @throws OrderStatusUndoRefused
     * @throws UndoNeedsAnswers
     */
    public function __invoke(
        Order $order,
        OrderStatus $expected,
        string $reason,
        User $actor,
        UndoAnswers $answers = new UndoAnswers,
        UndoContext $context = new UndoContext,
    ): Order {
        $reason = trim($reason);

        return DB::transaction(function () use ($order, $expected, $reason, $actor, $answers, $context): Order {
            $locked = Order::query()->withTrashed()->whereKey($order->getKey())->lockForUpdate()->firstOrFail();

            if ($locked->status !== $expected) {
                throw OrderStatusUndoRefused::statusChanged($locked->status);
            }

            $plan = ($this->planUndo)($locked, $context);

            if ($plan->isRefused()) {
                throw OrderStatusUndoRefused::because((string) $plan->refusal);
            }

            $unanswered = array_values(array_filter(
                $plan->questions,
                fn (UndoQuestion $question): bool => ! $question->isAnsweredBy($answers),
            ));

            if ($unanswered !== []) {
                throw UndoNeedsAnswers::for($unanswered);
            }

            match ($plan->from) {
                OrderStatus::Settled => $this->undoSettlement($locked, $plan, $reason, $actor, $answers),
                OrderStatus::Cancelled => ($this->reinstate)($locked, $reason, $actor),
                default => $this->undoInPlace($locked, $plan, $reason, $actor, $answers),
            };

            OrderStatusUndone::dispatch(
                (int) $locked->getKey(),
                $plan->from,
                $plan->to ?? $plan->from,
                (int) $actor->getKey(),
                $reason,
            );

            return $locked->refresh();
        });
    }

    private function undoInPlace(Order $order, StatusUndoPlan $plan, string $reason, User $actor, UndoAnswers $answers): void
    {
        $actorId = (int) $actor->getKey();

        // What has to happen while the order still stands where it is: stock comes back while
        // the warehouse is still named, shortages are set while the status still allows it.
        match ($plan->from) {
            OrderStatus::DepositPaid => $this->reverseThePayment($order, $plan, $reason, $actor),
            OrderStatus::Shortage => ($this->setShortages)($order, $this->shortagesBefore($plan), $actor, ShortageRevision::Corrected),
            OrderStatus::Preparing => $this->restoreShortages($order, $plan, $actor),
            OrderStatus::Ready => $this->reverseProductionCosts($order, $plan, $actorId),
            OrderStatus::Delivered => $this->reverseDelivery($order, $plan, $reason, $actor, $answers),
            default => null,
        };

        if ($plan->returnsStock) {
            $this->returnStock($order, $plan, $actorId, $answers);
        }

        $columns = PlanStatusUndo::columnsBefore($order, $plan);

        if ($plan->from === OrderStatus::OfficePickup) {
            $columns['ready_message_sent_at'] = null;
            $columns['ready_message_sent_by'] = null;
        }

        $order->forceFill(['status' => $plan->to] + $columns)->save();

        ($this->record)($order, $plan->from, $plan->to, $reason, $actor, undoes: $plan->move);

        if ($plan->from === OrderStatus::Designing) {
            $this->cancelAutomaticTickets->untouchedOnes($order, $actor);
        }

        if ($plan->from === OrderStatus::Delivered) {
            // The investors' earnings and the compensation cover come off, as in UndoOrderDelivery.
            OrderDeliveryUndone::dispatch((int) $order->getKey());
        }
    }

    // ── «عربون مدفوع»، «تم الاستلام»، «تم التسوية»: money ──────────────────────────────────

    private function reverseThePayment(Order $order, StatusUndoPlan $plan, string $reason, User $actor): void
    {
        if ($plan->paymentId === null) {
            return;
        }

        $payment = OrderPayment::query()->whereKey($plan->paymentId)->firstOrFail();

        ($this->reversePayment)($order, $payment, $reason, $actor);

        $order->refresh();
    }

    private function undoSettlement(Order $order, StatusUndoPlan $plan, string $reason, User $actor, UndoAnswers $answers): void
    {
        ($this->unsettle)($order, $reason, $actor);

        // Reversed after the settlement is unwound: a settled payment refuses to be reversed.
        if ($answers->reversesPayment()) {
            $this->reverseThePayment($order->refresh(), $plan, $reason, $actor);
        }
    }

    // ── «تم الاستلام» ────────────────────────────────────────────────────────────────────

    private function reverseDelivery(Order $order, StatusUndoPlan $plan, string $reason, User $actor, UndoAnswers $answers): void
    {
        if ($order->wasDeliveredPartly()) {
            if (! $answers->stillHasPrintedBags() && $this->hasWrittenOffLines($order)) {
                throw OrderStatusUndoRefused::because('لا يُتراجع عن التسليم والأكياس المطبوعة التي سُجّلت خسارة ليست عندك.');
            }

            $this->reversePartialDelivery($order, (int) $actor->getKey());
        }

        if ($answers->reversesPayment()) {
            $this->reverseThePayment($order, $plan, $reason, $actor);
        }
    }

    private function hasWrittenOffLines(Order $order): bool
    {
        return $order->items()->where('undelivered_disposition', UndeliveredDisposition::WrittenOff->value)->exists();
    }

    /**
     * The mirror of {@see RecordPartialDelivery}: plain bags that went back on the shelf are drawn
     * again, the printed loss is reversed, and the line bills its whole quantity again.
     */
    private function reversePartialDelivery(Order $order, int $actorId): void
    {
        $redrew = false;

        foreach ($order->items()->with('variant.stockItem')->orderBy('id')->get() as $item) {
            if (bccomp((string) ($item->undelivered_quantity ?? '0'), '0', 3) <= 0) {
                continue;
            }

            if ($item->undelivered_disposition === UndeliveredDisposition::Restocked) {
                $whole = bcadd($item->drawnStockQuantity(), (string) ($item->restocked_quantity ?? '0'), 3);
                ($this->redraw)($order, $item, $whole, $actorId);
                $redrew = true;
            } else {
                $this->reverseEntries(
                    ProductionCostEntry::query()
                        ->where('order_item_id', $item->getKey())
                        ->where('cost_type', ManufacturingCostType::DeliveryLoss->value),
                    $actorId,
                    'تراجع عن التسليم — الأكياس المطبوعة ما زالت عندنا',
                );
            }

            $item->refresh()->forceFill([
                'undelivered_quantity' => null,
                'undelivered_disposition' => null,
                'restocked_quantity' => null,
            ]);
            $item->forceFill(['line_total' => $item->deriveLineTotal()])->save();
        }

        ($this->recalculateTotals)($order->load('items'));
        ($this->recalculateCogs)($order->load('items'));
        ($this->recalculatePayments)($order->refresh());

        if ($redrew) {
            OrderStockDrawn::dispatch((int) $order->getKey());
        }
    }

    // ── «جاهزة»: production costs ────────────────────────────────────────────────────────

    private function reverseProductionCosts(Order $order, StatusUndoPlan $plan, int $actorId): void
    {
        if ($plan->costEntryIds === []) {
            return;
        }

        $this->reverseEntries(
            ProductionCostEntry::query()->whereIn('id', $plan->costEntryIds),
            $actorId,
            'تراجع عن «جاهزة» — تُحسب من جديد عند «جاهزة» التالية',
        );

        foreach ($order->items()->get() as $item) {
            ($this->recalculateManufacturingCost)($item);
            ($this->recalculateItemCost)($item);
        }

        ($this->recalculateCogs)($order->load('items'));
    }

    /**
     * @param  Builder<ProductionCostEntry>  $entries
     */
    private function reverseEntries($entries, int $actorId, string $notes): void
    {
        $standing = $entries
            ->whereNull('reverses_entry_id')
            ->whereDoesntHave('reversal')
            ->get();

        foreach ($standing as $entry) {
            $reversal = new ProductionCostEntry;
            $reversal->order_id = $entry->order_id;
            $reversal->order_item_id = $entry->order_item_id;
            $reversal->cost_type = $entry->cost_type;
            $reversal->quantity = $entry->quantity;
            $reversal->rate = $entry->rate;
            $reversal->amount = $entry->amount;
            $reversal->recorded_by = $actorId;
            $reversal->incurred_at = now();
            $reversal->notes = $notes;
            $reversal->reverses_entry_id = $entry->getKey();
            $reversal->save();
        }
    }

    // ── «جاهزة للطباعة» and the plain «جاهزة»: stock ─────────────────────────────────────

    /**
     * Everything the draw took goes back to the layers it came from — the deal's to the deal
     * (decision ١٠) — and what the press already printed is written off as scrap (decision ١٣).
     * Scraps marked as mistakes are reversed first (decision ١٤).
     */
    private function returnStock(Order $order, StatusUndoPlan $plan, int $actorId, UndoAnswers $answers): void
    {
        foreach (ReverseScrapLoss::standingScrapOf($order) as $entry) {
            if ($answers->reversesScrap((int) $entry->getKey())) {
                ($this->reverseScrap)($order, $entry, $actorId, 'تراجع عن الحالة — الهالك أُدخل خطأً');
            }
        }

        $items = $order->items()->with(['variant.stockItem', 'product.productCategory.parent'])->orderBy('id')->get();
        $printed = [];

        foreach ($items as $item) {
            if ($item->fulfillment_stock_movement_id === null) {
                continue;
            }

            $printed[(int) $item->getKey()] = $answers->printed((int) $item->getKey());

            ($this->redraw)($order, $item, '0', $actorId);
        }

        // The deals' purchase of these lines is reversed: they no longer draw anything.
        OrderStockDrawn::dispatch((int) $order->getKey());

        // While the warehouse is still on the order: RecordScrapLoss draws from it.
        foreach ($items as $item) {
            $count = $printed[(int) $item->getKey()] ?? '0';

            if (bccomp($count, '0', 3) > 0) {
                ($this->recordScrap)($order, $item, $count, 'طُبعت قبل التراجع عن «جاهزة للطباعة»', $actorId);
            }
        }

        $before = $plan->effects?->warehouseQuantitiesBefore() ?? [];

        foreach ($items as $item) {
            /** @var OrderItem $item */
            $item->refresh()->forceFill([
                'warehouse_quantity' => $before[(int) $item->getKey()] ?? null,
            ])->save();
        }

        ($this->recalculateCogs)($order->load('items'));
        ($this->recalculatePayments)($order->refresh());
    }

    // ── «نواقص» ──────────────────────────────────────────────────────────────────────────

    /** @return array<int, string|null> */
    private function shortagesBefore(StatusUndoPlan $plan): array
    {
        return array_map(
            fn (string $quantity): ?string => bccomp($quantity, '0', 3) > 0 ? $quantity : null,
            $plan->effects?->shortagesBefore() ?? [],
        );
    }

    private function restoreShortages(Order $order, StatusUndoPlan $plan, User $actor): void
    {
        if ($plan->to !== OrderStatus::Shortage) {
            return;
        }

        ($this->setShortages)($order, $this->shortagesBefore($plan), $actor, ShortageRevision::Undone);

        $order->refresh();
    }
}
