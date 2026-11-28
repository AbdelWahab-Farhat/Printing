<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\ProductionCostEntry;
use App\Domain\Order\Support\Money;
use App\Support\DecimalText;

/**
 * Restates a line's labour, machine runtime and overhead after what it produced has changed —
 * the line management screen's half of {@see ApplyManufacturingRates}.
 *
 * **At the rate the line was costed at, not today's.** Each standing rate-driven entry is voided
 * by a reversal pointing back at it and written again at the same `rate` × the line's new
 * {@see OrderItem::producedQuantity()}. Looking the rate up again would re-price the part of the
 * run nobody touched whenever the rate table had moved since «جاهزة».
 *
 * **Never edited, never deleted** — the rule `production_cost_entries` has always followed; see
 * {@see ReverseOrderStockDeduction}. The losses are not touched: they are not rate-driven, and a
 * scrap or delivery loss is a fact about bags that existed.
 *
 * A line that had no rate when it was costed has no entry to restate, and gets none: a missing
 * rate is a gap in the setup, not a zero (see {@see ApplyManufacturingRates}).
 */
final class RescaleLineRateCosts
{
    public function __construct(
        private readonly RecalculateOrderItemManufacturingCost $recalculateManufacturingCost,
        private readonly RecalculateOrderItemCost $recalculateItemCost,
    ) {}

    public function __invoke(OrderItem $item, int $actorId): void
    {
        $quantity = $item->producedQuantity();

        $standing = ProductionCostEntry::query()
            ->where('order_item_id', $item->getKey())
            ->whereNull('reverses_entry_id')
            ->whereDoesntHave('reversal')
            ->get()
            ->filter(fn (ProductionCostEntry $entry): bool => $entry->cost_type->isRateDriven() && $entry->rate !== null);

        foreach ($standing as $entry) {
            if (bccomp((string) $entry->quantity, $quantity, 3) === 0) {
                continue;
            }

            $reversal = new ProductionCostEntry;
            $reversal->order_id = $entry->order_id;
            $reversal->order_item_id = $entry->order_item_id;
            $reversal->cost_type = $entry->cost_type;
            $reversal->quantity = $entry->quantity;
            $reversal->rate = $entry->rate;
            $reversal->amount = $entry->amount;
            $reversal->recorded_by = $actorId;
            $reversal->incurred_at = now();
            $reversal->reverses_entry_id = $entry->getKey();
            $reversal->save();

            $restated = new ProductionCostEntry;
            $restated->order_id = $entry->order_id;
            $restated->order_item_id = $entry->order_item_id;
            $restated->cost_type = $entry->cost_type;
            $restated->quantity = $quantity;
            $restated->rate = $entry->rate;
            $restated->amount = Money::round(bcmul($quantity, (string) $entry->rate, 8));
            $restated->recorded_by = $actorId;
            $restated->incurred_at = now();
            $restated->notes = 'إدارة بنود الطلبية: من '.DecimalText::trim((string) $entry->quantity)
                .' إلى '.DecimalText::trim($quantity);
            $restated->save();
        }

        ($this->recalculateManufacturingCost)($item);
        ($this->recalculateItemCost)($item);
    }
}
