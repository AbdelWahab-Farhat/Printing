<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Queries;

use App\Domain\Inventory\Models\StockBatch;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Investor\InvestorService;
use App\Domain\PurchaseOrder\Enums\PurchaseOrderStatus;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderItem;
use App\Domain\PurchaseOrder\Support\Money;
use App\Domain\PurchaseOrder\Support\UnbilledGoods;
use App\Domain\PurchaseOrder\Support\VendorBillCostShares;
use App\Domain\Vendor\Models\StockArrival;
use Illuminate\Support\Collection;

/**
 * What an order may still give back to the vendor, and at what price — read only, writes
 * nothing. Spec: Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md §3 and §4.
 *
 * A line's returnable quantity is what is still on the shelf from **this order's own layers**
 * (the ones its standing arrivals opened), per warehouse: units already used are costed into
 * orders, and a transfer copies the layers to the other warehouse, so each warehouse answers
 * for itself.
 */
final class PurchaseOrderReturnables
{
    public function __construct(
        private readonly InvestorService $investors,
        private readonly VendorPaymentSummary $summary,
    ) {}

    /**
     * `remaining` is the order's own figure before any new return (negative while a refund is
     * still due), so the sheet can show the cash a return will make due. `unbilled_value` is what
     * is left here beyond the vendor's bill, which a return brings no money for.
     *
     * @return array{currency: string, refund_cap: string, unbilled_value: string, remaining: ?string, warehouses: list<array{id: int, name: string, lines: list<array<string, mixed>>}>}
     */
    public function __invoke(PurchaseOrder $order): array
    {
        $warehouses = [];

        if ($this->isReturnable($order)) {
            foreach ($this->layersByWarehouse($order) as $warehouseId => $unused) {
                $lines = $this->linesIn($order, (int) $warehouseId);

                if ($lines === []) {
                    continue;
                }

                $warehouses[] = [
                    'id' => (int) $warehouseId,
                    'name' => (string) Warehouse::query()->whereKey($warehouseId)->value('name'),
                    'lines' => array_values($lines),
                ];
            }
        }

        return [
            'currency' => $order->currency->value,
            'refund_cap' => $this->refundCap($order),
            'unbilled_value' => UnbilledGoods::leftOn($order)->value,
            'remaining' => $this->summary->forPurchaseOrder($order)['remaining'],
            'warehouses' => $warehouses,
        ];
    }

    /**
     * What the vendor may still hand back in money across all standing returns: what the order
     * billed, less credits, less what earlier returns already took. Never below zero.
     */
    public function refundCap(PurchaseOrder $order): string
    {
        if ($order->vendor_amount === null) {
            return '0.00';
        }

        $credited = $this->summary->forPurchaseOrder($order)['credited'];
        $returned = Money::sum('0', ...$order->returns()
            ->whereNull('reversed_at')
            ->pluck('refund_amount')
            ->map(fn ($amount) => (string) $amount)
            ->all());

        $cap = bcsub(bcsub((string) $order->vendor_amount, $credited, 8), $returned, 8);

        return bccomp($cap, '0', 8) <= 0 ? '0.00' : Money::round($cap);
    }

    /**
     * The lines with something on the shelf in one warehouse, keyed by order line id.
     *
     * `is_funded` is an older investor deal's line, which cannot go back: such a deal has no cash
     * ledger to pay. `is_fund_line` is the fund's, which can — its refund goes to the fund's cash.
     *
     * `unbilled_quantity` is the line's own surplus still here, whichever warehouse holds it.
     *
     * @return array<int, array{purchase_order_item_id: int, stock_item_id: int, returnable_quantity: string, unbilled_quantity: string, unit_price: string, unit_cost_share: string, is_funded: bool, is_fund_line: bool}>
     */
    public function linesIn(PurchaseOrder $order, int $warehouseId): array
    {
        if (! $this->isReturnable($order)) {
            return [];
        }

        $remaining = $this->layersByWarehouse($order)[$warehouseId] ?? [];

        if ($remaining === []) {
            return [];
        }

        $shares = VendorBillCostShares::of($order);
        $unbilled = UnbilledGoods::leftOn($order)->quantities;
        $lines = [];

        /** @var Collection<int, PurchaseOrderItem> $items */
        $items = $order->items()->get();

        foreach ($items as $item) {
            $quantity = $remaining[(int) $item->stock_item_id] ?? '0';

            if (bccomp($quantity, '0', 3) <= 0) {
                continue;
            }

            $received = (string) $item->quantity_received;
            $share = $shares[(int) $item->stock_item_id] ?? '0';
            $dealId = $this->investors->dealForSupply((int) $order->getKey(), (int) $item->stock_item_id)?->dealId;
            $isFundLine = $dealId !== null && $this->investors->isFund($dealId);

            $lines[(int) $item->getKey()] = [
                'purchase_order_item_id' => (int) $item->getKey(),
                'stock_item_id' => (int) $item->stock_item_id,
                'returnable_quantity' => bcadd($quantity, '0', 3),
                'unbilled_quantity' => bcadd($unbilled[(int) $item->getKey()], '0', 3),
                'unit_price' => $item->billedUnitPrice(),
                'unit_cost_share' => bccomp($received, '0', 3) > 0 ? bcdiv($share, $received, 8) : '0.00000000',
                'is_funded' => $dealId !== null && ! $isFundLine,
                'is_fund_line' => $isFundLine,
            ];
        }

        return $lines;
    }

    private function isReturnable(PurchaseOrder $order): bool
    {
        return $order->status === PurchaseOrderStatus::Completed && ! $order->predates_treasury;
    }

    /**
     * Quantity still on the standing arrivals' layers, by warehouse then stock item.
     *
     * @return array<int, array<int, string>>
     */
    private function layersByWarehouse(PurchaseOrder $order): array
    {
        $movementIds = $order->stockArrivals()
            ->whereNull('reversed_at')
            ->with('items')
            ->get()
            ->flatMap(fn (StockArrival $arrival) => $arrival->items->pluck('stock_movement_id'))
            ->filter()
            ->unique()
            ->values()
            ->all();

        if ($movementIds === []) {
            return [];
        }

        $rows = StockBatch::query()
            ->whereIn('stock_movement_id', $movementIds)
            ->where('quantity_remaining', '>', 0)
            ->selectRaw('warehouse_id, stock_item_id, SUM(quantity_remaining) as remaining')
            ->groupBy('warehouse_id', 'stock_item_id')
            ->orderBy('warehouse_id')
            ->get();

        $byWarehouse = [];

        foreach ($rows as $row) {
            $byWarehouse[(int) $row->warehouse_id][(int) $row->stock_item_id] = (string) $row->remaining;
        }

        return $byWarehouse;
    }
}
