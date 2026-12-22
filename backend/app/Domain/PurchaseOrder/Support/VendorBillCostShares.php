<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Support;

use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderAdditionalCost;
use App\Domain\PurchaseOrder\Models\PurchaseOrderItem;
use App\Domain\Vendor\Models\StockArrival;

/**
 * What each line of an order carries of the costs that sit on the vendor's bill.
 *
 * `allocated_additional_cost` and `arrival_additional_cost` mix in costs paid to somebody else
 * (a drawer, a manual payable), and no column keeps the bill-only part. A purchase return needs
 * exactly that part — the vendor never had the other money — so it is worked out again here, with
 * the **same weights and the same {@see LargestRemainder} calls** the two spreading places use
 * ({@see CostSplitWeights}), over the bill-only costs.
 *
 * Only costs in the order's own currency count: a dinar cost on a dollar order never joined the
 * lines' figures.
 */
final class VendorBillCostShares
{
    /**
     * @return array<int, string> Each line's total share, in the order's currency at scale 8,
     *                            keyed by stock item id. Every line of the order is present.
     */
    public static function of(PurchaseOrder $order): array
    {
        $items = $order->items()->get();

        if ($items->isEmpty()) {
            return [];
        }

        /** @var array<int, string> $cents Whole cents by line id. */
        $cents = $items->mapWithKeys(fn (PurchaseOrderItem $item) => [$item->getKey() => '0'])->all();

        $costs = $order->additionalCosts()
            ->where('currency', $order->currency->value)
            ->get()
            ->reject(fn (PurchaseOrderAdditionalCost $cost) => $cost->isPaidElsewhere());

        // Planned costs are spread as one sum, exactly as the allocation does.
        $planned = $costs->whereNull('stock_arrival_id');

        if ($planned->isNotEmpty()) {
            $total = LargestRemainder::toCents(Money::sum(...$planned->map(fn ($cost) => (string) $cost->amount)->all()));

            foreach (LargestRemainder::split($total, CostSplitWeights::planned($items)) as $itemId => $share) {
                $cents[$itemId] = bcadd($cents[$itemId], $share, 0);
            }
        }

        // Each arrival cost is spread over what its own arrival brought, one cost at a time.
        $byLine = $items->keyBy('id');
        $lineOfItem = $items->mapWithKeys(fn (PurchaseOrderItem $item) => [$item->stock_item_id => $item->getKey()]);

        foreach ($costs->whereNotNull('stock_arrival_id')->groupBy('stock_arrival_id') as $arrivalId => $arrivalCosts) {
            $arrival = StockArrival::query()->whereNull('reversed_at')->with('items')->find($arrivalId);

            if ($arrival === null) {
                continue;
            }

            $received = [];

            foreach ($arrival->items as $arrivalItem) {
                $lineId = $lineOfItem->get($arrivalItem->stock_item_id);

                if ($lineId !== null) {
                    $received[$lineId] = (string) $arrivalItem->quantity;
                }
            }

            $weights = CostSplitWeights::arrival($byLine, $received);

            foreach ($arrivalCosts as $cost) {
                foreach (LargestRemainder::split(LargestRemainder::toCents((string) $cost->amount), $weights) as $itemId => $share) {
                    $cents[$itemId] = bcadd($cents[$itemId], $share, 0);
                }
            }
        }

        $shares = [];

        foreach ($items as $item) {
            $shares[(int) $item->stock_item_id] = bcdiv(LargestRemainder::fromCents($cents[$item->getKey()]), '1', 8);
        }

        return $shares;
    }
}
