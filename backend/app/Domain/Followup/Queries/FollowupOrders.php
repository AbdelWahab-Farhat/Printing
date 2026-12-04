<?php

declare(strict_types=1);

namespace App\Domain\Followup\Queries;

use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Followup\Support\FollowupCalendar;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\OrderType;
use App\Domain\Order\Models\Order;
use Illuminate\Contracts\Database\Query\Builder as QueryBuilder;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Collection;

/**
 * Which orders follow-up may claim — CUSTOMER-FOLLOWUP-PLAN.md D10, D11.
 */
final class FollowupOrders
{
    /**
     * Not yet a confirmed order: waiting on review or on the deposit answer, refused, or cancelled
     * (D10). An instant order is confirmed from the start, so «جديدة» counts for it.
     */
    private const UNCONFIRMED = [
        OrderStatus::Requested,
        OrderStatus::RequestRejected,
        OrderStatus::New,
        OrderStatus::AwaitingDeposit,
        OrderStatus::Cancelled,
    ];

    /** Orders that never happened — never linked, never credited. */
    private const DEAD = [OrderStatus::Cancelled, OrderStatus::RequestRejected];

    /**
     * Narrows an order query to confirmed orders — an Eloquent query, or a plain one on `orders`
     * (the sweep's `whereExists`).
     *
     * @template TQuery of QueryBuilder
     *
     * @param  TQuery  $query
     * @return TQuery
     */
    public static function confirmed(QueryBuilder $query): QueryBuilder
    {
        $unconfirmed = array_map(fn (OrderStatus $s) => $s->value, self::UNCONFIRMED);

        return $query->where(fn (QueryBuilder $query) => $query
            ->whereNotIn('orders.status', $unconfirmed)
            ->orWhere(fn (QueryBuilder $query) => $query
                ->where('orders.order_type', OrderType::Instant->value)
                ->where('orders.status', OrderStatus::New->value)));
    }

    /**
     * The orders an employee may link to «تم إنشاء طلب» (D11): this customer's, placed in the
     * last `$windowDays`, not cancelled or refused, and not linked to another contact already.
     * Newest first.
     *
     * @return Collection<int, Order>
     */
    public function linkable(int $customerId, string $today, int $windowDays): Collection
    {
        return $this->linkableQuery($customerId, $today, $windowDays)
            ->orderByDesc('placed_at')
            ->orderByDesc('id')
            ->limit(20)
            ->get();
    }

    public function isLinkable(int $orderId, int $customerId, string $today, int $windowDays): bool
    {
        return $this->linkableQuery($customerId, $today, $windowDays)->whereKey($orderId)->exists();
    }

    /**
     * @return Builder<Order>
     */
    private function linkableQuery(int $customerId, string $today, int $windowDays): Builder
    {
        return Order::query()
            ->where('customer_id', $customerId)
            ->whereNotIn('status', array_map(fn (OrderStatus $s) => $s->value, self::DEAD))
            ->where('placed_at', '>=', FollowupCalendar::startOf(FollowupCalendar::addDays($today, -$windowDays + 1)))
            ->whereNotIn('id', CustomerFollowupAttempt::query()->whereNotNull('order_id')->select('order_id'));
    }
}
