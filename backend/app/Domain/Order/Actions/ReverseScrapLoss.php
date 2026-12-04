<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Inventory\DTOs\StockMovementData;
use App\Domain\Inventory\InventoryService;
use App\Domain\Order\Enums\ManufacturingCostType;
use App\Domain\Order\Events\OrderScrapReversed;
use App\Domain\Order\Exceptions\OrderStatusUndoRefused;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\ProductionCostEntry;
use Illuminate\Support\Facades\DB;

/**
 * Takes back a scrap entered by mistake — ORDER-STATUS-UNDO.md, decision ١٤.
 *
 * {@see RecordScrapLoss} did three things, and this undoes each:
 *
 * 1. **the bags come back to the exact layers they left**, through an `orderReversal()` of the
 *    scrap movement — `ApplyStockChange::creditBack()` reads the movement's own consumptions, so
 *    a scrap movement credits back like a fulfilment does, and the partial UNIQUE on
 *    `reverses_movement_id` refuses doing it twice;
 * 2. **the loss entry gets a reversing entry** (`reverses_entry_id`), never an edit;
 * 3. **what the scrap paid the deals is taken back**, announced as {@see OrderScrapReversed}.
 *
 * **Which movement is the entry's** is answered by order: RecordScrapLoss writes one movement and
 * one entry per scrap, in the same transaction and the same sequence, so the n-th scrap movement
 * on the order is its n-th scrap entry. A mismatch refuses by name rather than guessing.
 */
final class ReverseScrapLoss
{
    public function __construct(private readonly InventoryService $inventory) {}

    public function __invoke(Order $order, ProductionCostEntry $entry, int $employeeId, string $notes): ProductionCostEntry
    {
        return DB::transaction(function () use ($order, $entry, $employeeId, $notes): ProductionCostEntry {
            $movementId = $this->movementFor($order, $entry);

            $item = $entry->orderItem()->with('variant.stockItem')->firstOrFail();

            $this->inventory->recordMovement(StockMovementData::orderReversal(
                stockItemId: (int) $this->inventory->stockItemFor($item->variant)->getKey(),
                warehouseId: (int) $order->fulfillment_warehouse_id,
                quantity: (string) $entry->quantity,
                reversedMovementId: $movementId,
                referenceId: (int) $order->getKey(),
                employeeId: $employeeId,
            ));

            $reversal = new ProductionCostEntry;
            $reversal->order_id = $entry->order_id;
            $reversal->order_item_id = $entry->order_item_id;
            $reversal->cost_type = $entry->cost_type;
            $reversal->quantity = $entry->quantity;
            $reversal->rate = $entry->rate;
            $reversal->amount = $entry->amount;
            $reversal->recorded_by = $employeeId;
            $reversal->incurred_at = now();
            $reversal->notes = $notes;
            $reversal->reverses_entry_id = $entry->getKey();
            $reversal->save();

            OrderScrapReversed::dispatch((int) $order->getKey(), $movementId);

            return $reversal;
        });
    }

    /**
     * The order's scrap entries that still stand, oldest first.
     *
     * @return list<ProductionCostEntry>
     */
    public static function standingScrapOf(Order $order): array
    {
        return ProductionCostEntry::query()
            ->with('orderItem.variant.stockItem')
            ->where('order_id', $order->getKey())
            ->where('cost_type', ManufacturingCostType::ScrapLoss->value)
            ->whereNull('reverses_entry_id')
            ->whereDoesntHave('reversal')
            ->orderBy('id')
            ->get()
            ->all();
    }

    private function movementFor(Order $order, ProductionCostEntry $entry): int
    {
        $entries = ProductionCostEntry::query()
            ->where('order_id', $order->getKey())
            ->where('cost_type', ManufacturingCostType::ScrapLoss->value)
            ->whereNull('reverses_entry_id')
            ->orderBy('id')
            ->pluck('id')
            ->map(fn ($id): int => (int) $id)
            ->all();

        $movements = $this->inventory->scrapMovementIdsForOrder((int) $order->getKey());
        $index = array_search((int) $entry->getKey(), $entries, true);

        if ($index === false || count($entries) !== count($movements)) {
            throw OrderStatusUndoRefused::because('لا يُعرف أيّ حركة مخزن تخصّ هذا الهالك، فلا يُعكس آلياً');
        }

        return $movements[$index];
    }
}
