<?php

declare(strict_types=1);

namespace App\Domain\Order\Queries;

use App\Domain\Order\Actions\AllocateOrderBundleIdentifier;
use App\Domain\Order\Enums\OrderBundleListState;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\OrderBundle;
use App\Domain\Order\Support\OrderBundleReadiness;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;

/**
 * The bundles list, newest first: one query for the page plus one eager load per relation.
 */
final class OrderBundleListQuery
{
    /**
     * @return LengthAwarePaginator<int, OrderBundle>
     */
    public function __invoke(OrderBundleFilters $filters, int $perPage = 15): LengthAwarePaginator
    {
        $query = OrderBundle::query()
            ->with('customer')
            // The figures a row shows are derived from its orders, so they travel with the page
            // in one query instead of one per row.
            ->with('orderFigures');

        if ($filters->search !== null) {
            $this->search($query, $filters->search);
        }

        if ($filters->customerId !== null) {
            $query->where('customer_id', $filters->customerId);
        }

        if ($filters->hasOpenOrders !== null) {
            // Read from the enum, so a status that becomes an ending later changes one place.
            $closed = array_values(array_map(
                fn (OrderStatus $status) => $status->value,
                array_filter(OrderStatus::cases(), fn (OrderStatus $status) => $status->isClosed()),
            ));
            $open = fn (Builder $q) => $q->whereNotIn('status', $closed);

            $filters->hasOpenOrders ? $query->whereHas('orders', $open) : $query->whereDoesntHave('orders', $open);
        }

        if ($filters->state !== null) {
            $this->inState($query, $filters->state);
        }

        return $query->latest('id')->paginate($perPage);
    }

    /**
     * The term is sorted by its shape, exactly as the orders search does it. A number is exact and
     * means either the bundle's own number or an order in it, so it may answer with two bundles;
     * `whereHas` keeps each of them to one row however many of its orders match.
     *
     * @param  Builder<OrderBundle>  $query
     */
    private function search(Builder $query, string $raw): void
    {
        // A name typed with a double space is still the same name.
        $term = OrderSearchTerm::from(preg_replace('/\s+/u', ' ', $raw) ?? $raw);
        $value = $term->value;

        $query->where(fn (Builder $q) => match ($term->kind) {
            OrderSearchKind::OrderCode => $q
                ->where('code', AllocateOrderBundleIdentifier::PREFIX.$value)
                ->orWhereHas('orders', fn (Builder $orders) => $orders->where('code', $value)),
            OrderSearchKind::CustomerCode => $q
                ->where('code', $value)
                ->orWhereHas('customer', fn (Builder $customer) => $customer->where('code', $value)),
            OrderSearchKind::Phone => $q
                ->whereHas('customer', fn (Builder $customer) => $customer->where('phone', 'like', $value.'%')),
            OrderSearchKind::Name => $q
                ->whereHas('customer', fn (Builder $customer) => $customer
                    ->where('name', 'ilike', '%'.addcslashes($value, '\%_').'%')),
        });
    }

    /**
     * The status lists come from the same methods {@see OrderBundleReadiness} counts with, so the
     * filter and the tag cannot disagree about a bundle.
     *
     * @param  Builder<OrderBundle>  $query
     */
    private function inState(Builder $query, OrderBundleListState $state): void
    {
        $undelivered = fn (Builder $orders) => $orders->whereIn('status', OrderStatus::valuesWhere(
            fn (OrderStatus $status) => $status->countsInBundle() && ! $status->isHandedOver(),
        ));
        $unready = fn (Builder $orders) => $orders->whereIn('status', OrderStatus::valuesWhere(
            fn (OrderStatus $status) => $status->countsInBundle() && ! $status->hasFinishedProduction(),
        ));

        match ($state) {
            OrderBundleListState::Open => $query->whereHas('orders', $undelivered),
            OrderBundleListState::NotReady => $query->whereHas('orders', $unready),
            OrderBundleListState::Ready => $query->whereHas('orders', $undelivered)->whereDoesntHave('orders', $unready),
        };
    }
}
