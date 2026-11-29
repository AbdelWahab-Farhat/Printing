<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Carrier\CarrierService;
use App\Domain\Catalog\Enums\ProductionMode;
use App\Domain\Identity\Models\User;
use App\Domain\Order\DTOs\LineEditPlan;
use App\Domain\Order\DTOs\OrderItemData;
use App\Domain\Order\DTOs\OrderLineChange;
use App\Domain\Order\DTOs\PlannedLineEdit;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\ShortageRevision;
use App\Domain\Order\Events\OrderShortagesRecorded;
use App\Domain\Order\Events\OrderStockDrawn;
use App\Domain\Order\Exceptions\ManagedLineRefused;
use App\Domain\Order\Exceptions\OrderLinesAreNotManageable;
use App\Domain\Order\Exceptions\OrderStockShortfall;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderLineEdit;
use App\Domain\Order\Support\ManageLineFields;
use Illuminate\Support\Facades\DB;

/**
 * "Manage order lines": each line's quantity and what it draws from the shelf, on any open order,
 * within the rules {@see ManageLineFields} describes (owner's decisions, 2026-11-28).
 *
 * **No price is ever sent.** A moved quantity is priced again exactly as the ordinary edit prices
 * it ({@see AddOrderItem::reprice()}): a listed product at the tier for the new quantity, a
 * quote-on-request line at the price it already carries.
 *
 * **Everything the save moves, it settles in the same transaction**, with the order row locked
 * first — the lock {@see UpdateOrder} and {@see ChangeOrderStatus} take, for the same reason:
 *
 * 1. The draw. A line whose figure moves is put back and drawn again through
 *    {@see RedrawOrderLineStock} — the exact cost layers, the deal's purchase reversed and booked
 *    again through {@see OrderStockDrawn}. Printed bags never come back to the plain shelf from
 *    here: after the press a printed line's quantity is locked, and only what left the shelf for
 *    it can be corrected (the scale was misread).
 * 2. The cost, once the order has been costed at "Ready": labour, machine time and overhead
 *    restated at the new produced quantity ({@see RescaleLineRateCosts}), an outsourced line's vendor
 *    cost at its new quantity, and the order's `total_cogs` added up again.
 * 3. The money. The totals, and — when the grand total moved — the payments recalculated, which
 *    is what re-posts the fund's cash and the investors' share.
 * 4. The record. One {@see OrderLineEdit} per changed line, with every figure before and after.
 */
final class ManageOrderLines
{
    public function __construct(
        // **Order asks Carrier one question here**, against the direction dependencies run in
        // RULES §3 — the precedent is DeleteOrder, for the same reason: this is a guard, and a
        // guard needs its answer before it decides. Asked through the Service, one call.
        private readonly CarrierService $carrier,
        private readonly AddOrderItem $addItem,
        private readonly RedrawOrderLineStock $redraw,
        private readonly GuardShelfCovers $guardShelfCovers,
        private readonly RescaleLineRateCosts $rescaleRateCosts,
        private readonly ApplyOutsourcingCosts $applyOutsourcingCosts,
        private readonly RecalculateOrderTotals $recalculateTotals,
        private readonly RecalculateOrderCogs $recalculateCogs,
        private readonly RecalculateOrderPayments $recalculatePayments,
    ) {}

    /**
     * What a save of [$changes] would do, without doing it — the figures the confirmation shows.
     *
     * @param  list<OrderLineChange>  $changes
     *
     * @throws OrderLinesAreNotManageable
     * @throws ManagedLineRefused
     */
    public function preview(Order $order, array $changes, ?string $version = null): LineEditPlan
    {
        return $this->plan($order->refresh(), $changes, $version);
    }

    /**
     * @param  list<OrderLineChange>  $changes  only the lines, and the boxes, that changed
     *
     * @throws OrderLinesAreNotManageable
     * @throws ManagedLineRefused
     * @throws OrderStockShortfall
     */
    public function __invoke(Order $order, array $changes, User $actor, ?string $version = null): Order
    {
        $updated = DB::transaction(function () use ($order, $changes, $actor, $version): Order {
            Order::query()->whereKey($order->getKey())->lockForUpdate()->firstOrFail();
            $order->refresh();

            // Asked again of the locked row, so a parcel handed to the carrier or a press started
            // while the screen was open is refused rather than edited around.
            $plan = $this->plan($order, $changes, $version);

            $this->apply($order, $plan, $actor);

            return $order->refresh();
        });

        // **After the commit, as UpdateOrder does.** On an order parked on "Shortage" the shortage
        // rows mirror the lines, and a moved quantity is the listener's to mirror.
        if ($updated->status === OrderStatus::Shortage) {
            OrderShortagesRecorded::dispatch(
                (int) $updated->getKey(),
                ShortageRevision::Corrected,
                (int) $actor->getKey(),
            );
        }

        return $updated;
    }

    /**
     * Checks [$changes] against the description and works out every figure they move.
     *
     * @param  list<OrderLineChange>  $changes
     *
     * @throws OrderLinesAreNotManageable
     * @throws ManagedLineRefused
     */
    private function plan(Order $order, array $changes, ?string $version): LineEditPlan
    {
        $management = ManageLineFields::for($order, $this->carrier->openParcelFor($order) !== null);

        if (! $management->available) {
            throw OrderLinesAreNotManageable::make((string) $management->reason);
        }

        // **Built on the order as it stands, or not at all.** A screen opened before somebody else
        // corrected a weight, before the press started or before the parcel was handed over
        // would send figures that are no longer the order's. Refused; the screen reads it again.
        if ($version !== null && ! hash_equals($management->version(), $version)) {
            throw ManagedLineRefused::make([
                'version' => 'تغيّرت الطلبية منذ فتح الشاشة — راجع البنود ثم احفظ من جديد',
            ]);
        }

        $refusals = ManageLineFields::refusals($management, OrderLineChange::answers($changes));

        if ($refusals !== []) {
            throw ManagedLineRefused::make($refusals);
        }

        /** @var array<int, OrderItem> $items */
        $items = $order->items->keyBy('id')->all();

        $edits = [];

        foreach ($changes as $change) {
            // A line sent with no box at all names nothing the refusals above could check.
            if (! isset($items[$change->itemId])) {
                throw ManagedLineRefused::make(['lines' => "البند رقم {$change->itemId} ليس من بنود هذه الطلبية — أعد فتح الطلبية"]);
            }

            $edit = $this->planLine($items[$change->itemId], $change);

            if ($edit !== null) {
                $edits[(int) $edit->item->getKey()] = $edit;
            }
        }

        if ($edits === []) {
            throw ManagedLineRefused::nothingChanged();
        }

        // The order's lines as the save will leave them, unsaved, added up by the same function
        // that writes the totals afterwards.
        $projected = array_map(function (OrderItem $item) use ($edits): OrderItem {
            $edit = $edits[(int) $item->getKey()] ?? null;

            if ($edit === null) {
                return $item;
            }

            $copy = clone $item;
            $copy->forceFill([
                'quantity' => $edit->newQuantity,
                'unit_price' => $edit->newUnitPrice,
                'line_total' => $edit->newLineTotal,
            ]);

            return $copy;
        }, array_values($items));

        [$newItemsTotal, $newGrandTotal] = RecalculateOrderTotals::totalsFor($order, $projected);

        return new LineEditPlan(
            edits: array_values($edits),
            oldItemsTotal: (string) $order->items_total,
            newItemsTotal: $newItemsTotal,
            oldGrandTotal: (string) $order->grand_total,
            newGrandTotal: $newGrandTotal,
        );
    }

    /**
     * One line's edit, or null when what was sent leaves it exactly as it is.
     */
    private function planLine(OrderItem $item, OrderLineChange $change): ?PlannedLineEdit
    {
        $oldQuantity = (string) $item->quantity;
        $newQuantity = $change->quantity ?? $oldQuantity;
        $quantityMoved = bccomp($oldQuantity, $newQuantity, 3) !== 0;
        $drawn = $item->fulfillment_stock_movement_id !== null;

        $stockFigure = match (true) {
            ! $drawn => null,
            // The units agree: what leaves is the quantity itself.
            ! $item->isStockedInAnotherUnit() => $quantityMoved ? $newQuantity : null,
            // Weighed: a figure that came back unchanged is somebody confirming it.
            $change->stockQuantity !== null
                && bccomp($change->stockQuantity, $item->producedQuantity(), 3) !== 0 => $change->stockQuantity,
            default => null,
        };

        if (! $quantityMoved && $stockFigure === null) {
            return null;
        }

        $newUnitPrice = $quantityMoved
            ? $this->addItem->priceAt($item, $newQuantity)
            : ($item->unit_price === null ? null : (string) $item->unit_price);

        // The line total by the line's own rule — the billable quantity, whole dinars — on an
        // unsaved copy, so the preview cannot round differently from the save.
        $copy = clone $item;
        $copy->forceFill(['quantity' => $newQuantity, 'unit_price' => $newUnitPrice]);

        return new PlannedLineEdit(
            item: $item,
            oldQuantity: $oldQuantity,
            newQuantity: $newQuantity,
            oldStockQuantity: $drawn ? $item->producedQuantity() : null,
            newStockQuantity: $drawn ? ($stockFigure ?? $item->producedQuantity()) : null,
            stockFigure: $stockFigure,
            stockField: $item->isStockedInAnotherUnit()
                ? ManageLineFields::stockQuantityKey($item)
                : ManageLineFields::quantityKey($item),
            oldUnitPrice: $item->unit_price === null ? null : (string) $item->unit_price,
            newUnitPrice: $newUnitPrice,
            oldLineTotal: $item->line_total === null ? null : (string) $item->line_total,
            newLineTotal: $copy->deriveLineTotal(),
        );
    }

    /**
     * @throws OrderStockShortfall
     */
    private function apply(Order $order, LineEditPlan $plan, User $actor): void
    {
        $actorId = (int) $actor->getKey();

        /** @var array<int, string> $producedBefore */
        $producedBefore = [];
        /** @var array<int, string> $billableBefore */
        $billableBefore = [];

        foreach ($plan->edits as $edit) {
            $producedBefore[(int) $edit->item->getKey()] = $edit->item->producedQuantity();
            $billableBefore[(int) $edit->item->getKey()] = $edit->item->billableQuantity();
        }

        // 1. The draw — **before** the quantities move, because a draw is put back at what the
        // line says it drew, and that has to be the old figure.
        $redraws = array_values(array_filter($plan->edits, fn (PlannedLineEdit $edit): bool => $edit->redraws()));

        if ($redraws !== []) {
            ($this->guardShelfCovers)($order, array_map(fn (PlannedLineEdit $edit): array => [
                'item' => $edit->item,
                'figure' => (string) $edit->stockFigure,
                'field' => $edit->stockField,
            ], $redraws), 'lines');

            // Shrinking draws before growing ones, so a line giving bags back frees them for the
            // line taking more of the same shelf. `usort` is stable.
            usort($redraws, fn (PlannedLineEdit $a, PlannedLineEdit $b): int => bccomp(
                bcsub((string) $a->stockFigure, $a->item->drawnStockQuantity(), 3),
                bcsub((string) $b->stockFigure, $b->item->drawnStockQuantity(), 3),
                3,
            ));

            foreach ($redraws as $edit) {
                ($this->redraw)($order, $edit->item, (string) $edit->stockFigure, $actorId);
            }
        }

        // 2. The quantities, priced again exactly as the ordinary edit prices them.
        foreach ($plan->edits as $edit) {
            if (! $edit->quantityMoved()) {
                continue;
            }

            $item = $edit->item;

            $this->addItem->reprice($item, new OrderItemData(
                productId: (int) $item->product_id,
                productVariantId: (int) $item->product_variant_id,
                quantity: $edit->newQuantity,
                unitPrice: null,
                notes: $item->notes,
                sortOrder: (int) $item->sort_order,
                id: (int) $item->getKey(),
            ));
        }

        // 3. The cost, on an order costed at "Ready": whatever a line now produces, or is billed
        // for on an outsourced line, is costed again. Before "Ready" there is nothing but the material,
        // which the redraw above already restated.
        if ($order->ready_at !== null) {
            foreach ($plan->edits as $edit) {
                $this->recost($edit->item, $producedBefore, $billableBefore, $actorId);
            }
        }

        if ($order->ready_at !== null || $order->total_cogs !== null) {
            ($this->recalculateCogs)($order);
        }

        // 4. The money. Re-posted when the total moved, and when a draw moved too: the fund's
        // share follows the material each line drew as well as the total, and the listener
        // compares with what stands, so a recalculation that changes nothing posts nothing.
        $recalculated = ($this->recalculateTotals)($order->load('items'))->refresh();

        if ($redraws !== [] || bccomp($plan->oldGrandTotal, (string) $recalculated->grand_total, 2) !== 0) {
            ($this->recalculatePayments)($recalculated);
        }

        // Once, after every line points at the draw that will stand — the investors who sold the
        // plain stock are re-posted from it. See SyncOrderItems.
        if ($redraws !== []) {
            OrderStockDrawn::dispatch((int) $order->getKey());
        }

        // 5. The record.
        foreach ($plan->edits as $edit) {
            $this->record($order, $edit, $actor, $plan->oldGrandTotal, (string) $recalculated->grand_total);
        }
    }

    /**
     * @param  array<int, string>  $producedBefore
     * @param  array<int, string>  $billableBefore
     */
    private function recost(OrderItem $item, array $producedBefore, array $billableBefore, int $actorId): void
    {
        $id = (int) $item->getKey();

        // An outsourced line's vendor cost: costed at "Ready" on what it was billed for, costed
        // again on what it is billed for now.
        if ($item->productionMode() === ProductionMode::Outsourced
            && $item->outsourcing_cost !== null
            && $item->unit_cost !== null
            && bccomp($billableBefore[$id], $item->billableQuantity(), 3) !== 0) {
            $this->applyOutsourcingCosts->costLine($item, $item->billableQuantity());
        }

        // Every line's rate-driven costs, outsourced ones included: a default rate — one with no
        // product named — is applied to them at "Ready" like to any other line.
        if (bccomp($producedBefore[$id], $item->producedQuantity(), 3) !== 0) {
            ($this->rescaleRateCosts)($item, $actorId);
        }
    }

    private function record(Order $order, PlannedLineEdit $edit, User $actor, string $grandBefore, string $grandAfter): void
    {
        // The same instance every step above wrote through, so it already holds what was saved.
        $item = $edit->item;

        $row = new OrderLineEdit;
        $row->forceFill([
            'order_id' => $order->getKey(),
            'order_item_id' => $item->getKey(),
            'user_id' => $actor->getKey(),
            'order_status' => $order->status,
            'old_quantity' => $edit->oldQuantity,
            'new_quantity' => (string) $item->quantity,
            'old_stock_quantity' => $edit->oldStockQuantity,
            'new_stock_quantity' => $item->fulfillment_stock_movement_id === null ? null : $item->producedQuantity(),
            'old_unit_price' => $edit->oldUnitPrice,
            'new_unit_price' => $item->unit_price === null ? null : (string) $item->unit_price,
            'old_line_total' => $edit->oldLineTotal,
            'new_line_total' => $item->line_total === null ? null : (string) $item->line_total,
            'old_grand_total' => $grandBefore,
            'new_grand_total' => $grandAfter,
        ])->save();
    }
}
