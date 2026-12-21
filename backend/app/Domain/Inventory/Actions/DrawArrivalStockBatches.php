<?php

declare(strict_types=1);

namespace App\Domain\Inventory\Actions;

use App\Domain\Inventory\Exceptions\NotEnoughOnArrivalLayers;
use App\Domain\Inventory\Models\StockBatch;
use App\Domain\Inventory\Models\StockBatchConsumption;
use App\Domain\Inventory\Support\Money;

/**
 * Draws N units from the cost layers one arrival opened, for a purchase return.
 *
 * Called only from {@see ApplyStockChange::withdrawFromArrival()}, after the balance row is
 * already locked. Like {@see WithdrawArrivalStockBatches} it never draws FIFO: the goods going
 * back to the vendor are the ones that vendor delivered, so the layers named by the arrival
 * movement are the only ones touched and the shelf keeps the cost of everything else.
 *
 * Unlike that class it is partial and tolerant: it takes only what was asked, oldest layer
 * first, and it accepts layers that were already sold from or repriced by hand. A return is a
 * legitimate thing to do after either; what it may not do is take more than the layers hold.
 *
 * Scoped to one warehouse, because `stock_movement_id` is copied onto the layers an internal
 * transfer recreates at the destination — see {@see WithdrawArrivalStockBatches}.
 *
 * @throws NotEnoughOnArrivalLayers
 */
final class DrawArrivalStockBatches
{
    /**
     * @return string the total quantity drawn, for the caller to shrink the balance by
     */
    public function __invoke(
        int $warehouseId,
        int $stockItemId,
        int $arrivalMovementId,
        string $quantity,
        int $stockMovementId,
    ): string {
        // Locked in ascending id order, the deadlock-avoidance reasoning the other batch actions
        // document.
        $batches = StockBatch::query()
            ->where('warehouse_id', $warehouseId)
            ->where('stock_item_id', $stockItemId)
            ->where('stock_movement_id', $arrivalMovementId)
            ->where('quantity_remaining', '>', 0)
            ->orderBy('id')
            ->lockForUpdate()
            ->get();

        $held = '0';

        foreach ($batches as $batch) {
            $held = bcadd($held, (string) $batch->quantity_remaining, 3);
        }

        if (bccomp($held, $quantity, 3) < 0) {
            throw NotEnoughOnArrivalLayers::make($held);
        }

        $left = $quantity;

        foreach ($batches as $batch) {
            if (bccomp($left, '0', 3) <= 0) {
                break;
            }

            $remaining = (string) $batch->quantity_remaining;
            $take = bccomp($remaining, $left, 3) <= 0 ? $remaining : $left;

            $batch->quantity_remaining = bcsub($remaining, $take, 3);
            $batch->save();

            $consumption = new StockBatchConsumption;
            $consumption->stock_batch_id = $batch->id;
            $consumption->stock_movement_id = $stockMovementId;
            $consumption->quantity = $take;
            $consumption->unit_cost = $batch->unit_cost;
            $consumption->total_cost = Money::round(bcmul($take, (string) $batch->unit_cost, 8));
            $consumption->save();

            $left = bcsub($left, $take, 3);
        }

        return $quantity;
    }
}
