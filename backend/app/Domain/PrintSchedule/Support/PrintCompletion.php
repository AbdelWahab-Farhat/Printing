<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Support;

use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;

/**
 * The rules of the print schedule about an order, in one place.
 *
 * The two status rules are explicit lists rather than "everything after printing": the test walks every
 * {@see OrderStatus} case, so a new status cannot slip to either side unnoticed.
 */
final class PrintCompletion
{
    /**
     * Whether [$order] has been printed: the one answer behind an entry's "completed".
     *
     * The status alone cannot say it for a cancelled order, which may have been written off
     * before the press or after it. `ready_at` can: it is set on reaching "Ready", and undoing
     * that move puts back the value it had before, so it never outlives an undone print.
     * An archived order does not count, whatever its status.
     */
    public static function isPrinted(Order $order): bool
    {
        if ($order->trashed()) {
            return false;
        }

        return self::countsAsPrinted($order->status)
            || ($order->status === OrderStatus::Cancelled && $order->ready_at !== null);
    }

    /**
     * Whether an order in this status has been printed. Everything past the press counts,
     * including returns and resends: the bags were made.
     */
    public static function countsAsPrinted(OrderStatus $status): bool
    {
        return match ($status) {
            OrderStatus::Ready,
            OrderStatus::OfficePickup,
            OrderStatus::OutForDelivery,
            OrderStatus::ReturnedCourier,
            OrderStatus::ReturnedCarrier,
            OrderStatus::ReturnedOffice,
            OrderStatus::Resend,
            OrderStatus::Delivered,
            OrderStatus::Settled => true,
            default => false,
        };
    }

    /** Whether an order in this status may be put on a schedule: only the press queue. */
    public static function isSchedulable(OrderStatus $status): bool
    {
        return $status === OrderStatus::ReadyToPrint || $status === OrderStatus::Printing;
    }

    /**
     * What the press makes for [$order] in [$unit]: the sum of its printed lines, shortage
     * excluded. The one rule behind an entry's live figures and a candidate's figures.
     *
     * Callers must eager-load `items.product.productCategory.parent` (and `items.archivedProduct`
     * likewise): strict mode turns a forgotten load into an exception, not a query per line.
     */
    public static function printQuantity(?Order $order, PricingUnit $unit): string
    {
        $sum = '0.000';

        foreach ($order?->items ?? [] as $line) {
            if ($line->pricing_unit === $unit && $line->isPrinted()) {
                $sum = bcadd($sum, $line->printQuantity(), 3);
            }
        }

        return $sum;
    }
}
