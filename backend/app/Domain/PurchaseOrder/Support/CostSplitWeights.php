<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Support;

use App\Domain\PurchaseOrder\Actions\AllocatePurchaseOrderAdditionalCosts;
use App\Domain\PurchaseOrder\Actions\ReceivePurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderItem;
use Illuminate\Support\Collection;

/**
 * The weights a purchase order's additional costs are spread by, in whole cents.
 *
 * One definition shared by the two places that spread costs ({@see AllocatePurchaseOrderAdditionalCosts}
 * for planned costs, {@see ReceivePurchaseOrder} for arrival costs) and by
 * {@see VendorBillCostShares}, which has to spread a subset of the same costs identically so its
 * shares agree with what those two wrote.
 */
final class CostSplitWeights
{
    /**
     * Planned costs: each line weighs its `base_total_cost`, over every line of the order.
     *
     * @param  iterable<PurchaseOrderItem>  $items
     * @return array<int, string> Cents by line id.
     */
    public static function planned(iterable $items): array
    {
        $weights = [];

        foreach ($items as $item) {
            $weights[$item->getKey()] = LargestRemainder::toCents((string) $item->base_total_cost);
        }

        return $weights;
    }

    /**
     * Arrival costs: each received line weighs the base value of what arrived. A line priced
     * before cost tracking weighs nothing.
     *
     * @param  Collection<int, PurchaseOrderItem>  $items  Keyed by line id.
     * @param  array<int, string>  $received  Quantity received, by line id.
     * @return array<int, string> Cents by line id.
     */
    public static function arrival(Collection $items, array $received): array
    {
        $weights = [];

        foreach ($received as $itemId => $quantity) {
            $weights[$itemId] = LargestRemainder::toCents(Money::round(self::baseCostOf($items->get($itemId), $quantity) ?? '0'));
        }

        return $weights;
    }

    /**
     * What the line's base cost comes to for `$quantity` — its `base_total_cost` scaled from what
     * was ordered to what arrived. Null on a line priced before cost tracking.
     */
    public static function baseCostOf(PurchaseOrderItem $item, string $quantity): ?string
    {
        if ($item->base_total_cost === null) {
            return null;
        }

        return bcdiv(bcmul((string) $item->base_total_cost, $quantity, 10), (string) $item->quantity_ordered, 10);
    }
}
