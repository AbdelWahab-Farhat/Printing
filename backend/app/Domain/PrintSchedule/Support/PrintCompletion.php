<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Support;

use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;

/**
 * The two status rules of the print schedule, in one place.
 *
 * Both are explicit lists rather than "everything after printing": the test walks every
 * {@see OrderStatus} case, so a new status cannot slip to either side unnoticed.
 */
final class PrintCompletion
{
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
