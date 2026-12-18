<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Actions;

use App\Domain\Order\Models\Order;
use App\Domain\PrintSchedule\Exceptions\OrderAlreadyScheduled;
use App\Domain\PrintSchedule\Exceptions\OrderNotSchedulable;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Support\PrintCompletion;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Support\Collection;

/**
 * Locks the orders a write wants to schedule and refuses the whole request if any is unfit.
 *
 * Archived orders are loaded on purpose so they are refused by name instead of reading as
 * missing. Runs inside the caller's transaction.
 */
final class GuardSchedulableOrders
{
    /**
     * @param  list<int>  $orderIds
     * @return Collection<int, Order> the orders in request order
     */
    public function __invoke(array $orderIds, ?PrintSchedule $into = null): Collection
    {
        $orders = Order::query()->withTrashed()->whereKey($orderIds)->orderBy('id')->lockForUpdate()->get()->keyBy('id');

        $missing = array_values(array_diff($orderIds, $orders->modelKeys()));

        if ($missing !== []) {
            throw (new ModelNotFoundException)->setModel(Order::class, $missing);
        }

        $placed = $into === null
            ? collect()
            : $into->entries()->whereIn('order_id', $orderIds)->pluck('position', 'order_id');

        $ordered = collect($orderIds)->map(fn (int $id) => $orders->get($id));

        foreach ($ordered as $order) {
            if ($order->trashed()) {
                throw OrderNotSchedulable::archived($order->code);
            }

            if (! PrintCompletion::isSchedulable($order->status)) {
                throw OrderNotSchedulable::wrongStatus($order->code, $order->status->label());
            }

            if ($placed->has($order->id)) {
                throw OrderAlreadyScheduled::make($order->code, (int) $placed->get($order->id));
            }
        }

        return $ordered->values();
    }
}
