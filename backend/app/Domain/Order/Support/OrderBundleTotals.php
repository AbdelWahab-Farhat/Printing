<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;

/**
 * The money of a bundle, read from its orders and never stored.
 *
 * A cancelled order and a rejected request owe nothing and are owed nothing, so they stay out of
 * every figure while still being listed on the bundle. The remainder is summed per order with
 * each overpaid order floored at zero: a customer who overpaid one order has not settled another.
 */
final class OrderBundleTotals
{
    /**
     * @param  iterable<Order>  $orders
     * @return array{grand_total: string, paid_amount: string, remaining_amount: string}
     */
    public static function of(iterable $orders): array
    {
        $grandTotal = '0';
        $paid = '0';
        $remaining = '0';

        foreach ($orders as $order) {
            if ($order->status === OrderStatus::Cancelled || $order->status === OrderStatus::RequestRejected) {
                continue;
            }

            $grandTotal = bcadd($grandTotal, (string) $order->grand_total, 8);
            $paid = bcadd($paid, (string) $order->paid_amount, 8);

            $left = $order->remainingAmount();
            if (bccomp($left, '0', Money::SCALE) > 0) {
                $remaining = bcadd($remaining, $left, 8);
            }
        }

        return [
            'grand_total' => Money::round($grandTotal),
            'paid_amount' => Money::round($paid),
            'remaining_amount' => Money::round($remaining),
        ];
    }
}
