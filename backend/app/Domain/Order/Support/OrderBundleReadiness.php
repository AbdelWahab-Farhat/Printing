<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use App\Domain\Order\Enums\OrderBundleState;
use App\Domain\Order\Models\Order;

/**
 * How ready a bundle is, worked out from its orders at each read and never stored.
 *
 * Which orders count, and which of them are ready or handed over, is answered by the order's
 * status; this class only turns the counts into one state (ORDER-BUNDLES-READINESS-DESIGN.md §3).
 */
final readonly class OrderBundleReadiness
{
    private function __construct(
        public OrderBundleState $state,
        public int $readyCount,
        /** The orders that count: the denominator the app shows. */
        public int $activeCount,
        public int $deliveredCount,
    ) {}

    /**
     * @param  int  $orders  every live order of the bundle, cancelled ones included
     */
    public static function fromCounts(int $orders, int $active, int $ready, int $delivered): self
    {
        $state = match (true) {
            $orders === 0 => OrderBundleState::Empty,
            $active === 0 => OrderBundleState::AllCancelled,
            $delivered === $active => OrderBundleState::Delivered,
            $ready === $active => OrderBundleState::Ready,
            $ready > 0 => OrderBundleState::PartiallyReady,
            default => OrderBundleState::NotReady,
        };

        return new self($state, $ready, $active, $delivered);
    }

    /**
     * @param  iterable<Order>  $orders
     */
    public static function of(iterable $orders): self
    {
        $all = $active = $ready = $delivered = 0;

        foreach ($orders as $order) {
            $all++;
            $active += (int) $order->status->countsInBundle();
            $ready += (int) $order->status->hasFinishedProduction();
            $delivered += (int) $order->status->isHandedOver();
        }

        return self::fromCounts($all, $active, $ready, $delivered);
    }

    /**
     * @return array{state: string, ready_count: int, active_count: int, delivered_count: int}
     */
    public function toArray(): array
    {
        return [
            'state' => $this->state->value,
            'ready_count' => $this->readyCount,
            'active_count' => $this->activeCount,
            'delivered_count' => $this->deliveredCount,
        ];
    }
}
