<?php

declare(strict_types=1);

namespace App\Domain\Order\Queries;

use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\OrderBundle;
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
            $like = '%'.addcslashes($filters->search, '\%_').'%';

            $query->where(fn (Builder $q) => $q
                ->where('code', 'ilike', $like)
                ->orWhereHas('customer', fn (Builder $c) => $c
                    ->where('name', 'ilike', $like)
                    ->orWhere('code', 'ilike', $like)
                    ->orWhere('phone', 'ilike', $like)));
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

        return $query->latest('id')->paginate($perPage);
    }
}
