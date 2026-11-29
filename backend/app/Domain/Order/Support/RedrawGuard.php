<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use App\Domain\Order\Actions\ManageOrderLines;
use App\Domain\Order\Actions\SyncOrderItems;
use App\Domain\Order\Exceptions\FulfillmentWarehouseIsDeleted;
use App\Domain\Order\Exceptions\RedrawnOrderLinesAreLocked;
use App\Domain\Order\Models\Order;
use App\Support\Exceptions\DomainException;

/**
 * Whether the stock an order drew may be drawn again — put back and taken anew, line by line.
 *
 * **One answer for the two doors that redraw.** {@see SyncOrderItems} throws it when an edit of a
 * drawn order would move stock; {@see ManageLineFields} turns the same answer into the lock reason
 * on every field that would move it, and {@see ManageOrderLines} enforces those fields. Asked in
 * two places with two copies, the screen would offer a field the save then refuses.
 *
 * Only meaningful for an order whose stock has left (`stock_deducted_at` set).
 */
final class RedrawGuard
{
    /**
     * Null when the draw may move; otherwise the refusal, ready to throw or to read.
     */
    public static function refusal(Order $order): ?DomainException
    {
        // **A restore drew this order a second time**, beside a first draw the ledger settled —
        // re-posting the lines would correct that settled payment. See the exception.
        if ($order->stock_redrawn_at !== null) {
            return RedrawnOrderLinesAreLocked::make();
        }

        // **And a reinstated cancellation left its lines pointing at draws already put back.**
        // Redrawing one would reverse a reversed movement — the partial UNIQUE refuses that with
        // a raw 500 — and the order has no stock on it to move in the first place.
        $pointing = $order->items()->whereNotNull('fulfillment_stock_movement_id')->count();

        if ($pointing !== $order->linesWithStockStillDrawn()->count()) {
            return RedrawnOrderLinesAreLocked::make();
        }

        if (! $order->fulfillmentWarehouse()->exists()) {
            return FulfillmentWarehouseIsDeleted::make((string) $order->code);
        }

        return null;
    }
}
