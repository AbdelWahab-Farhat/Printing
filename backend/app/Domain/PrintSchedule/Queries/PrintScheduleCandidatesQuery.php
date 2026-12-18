<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Queries;

use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Queries\Concerns\FiltersOrders;
use App\Domain\Order\Queries\OrderFilters;
use App\Domain\Order\Queries\OrderListQuery;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use App\Domain\PrintSchedule\Support\PrintCompletion;
use Illuminate\Pagination\LengthAwarePaginator;

/**
 * The orders that could be put on the schedule: on the press road and not already in the active
 * one. Search goes through the order list's own predicate so it matches the orders screen.
 */
final class PrintScheduleCandidatesQuery
{
    use FiltersOrders;

    /**
     * @param  list<OrderStatus>  $statuses  anything that is not schedulable is dropped
     * @return LengthAwarePaginator<int, Order>
     */
    public function __invoke(array $statuses, ?string $search, int $perPage): LengthAwarePaginator
    {
        $statuses = array_values(array_filter($statuses, PrintCompletion::isSchedulable(...)));

        if ($statuses === []) {
            $statuses = [OrderStatus::ReadyToPrint, OrderStatus::Printing];
        }

        $scheduled = PrintScheduleEntry::query()
            ->select('order_id')
            ->whereHas('schedule', fn ($schedule) => $schedule->active());

        // The deeper loads are what the print figures need: whether a line is printed depends on its
        // product's category chain, and strict mode refuses a lazy load.
        $query = Order::query()
            ->with([
                ...OrderListQuery::relations(),
                'items.product.productCategory.parent',
                'items.archivedProduct.productCategory.parent',
            ])
            ->withCount(OrderListQuery::counts());

        return $this->applyFilters($query, new OrderFilters(search: $search, statuses: $statuses))
            ->whereNotIn('id', $scheduled)
            ->orderBy('updated_at')
            ->orderBy('id')
            ->paginate($perPage);
    }
}
