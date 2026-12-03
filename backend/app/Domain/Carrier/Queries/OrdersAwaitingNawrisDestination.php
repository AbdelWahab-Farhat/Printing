<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Queries;

use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;

/**
 * Orders that use a city or region and have not been sent yet — the ones a lost Nawris link hurts.
 *
 * **"Not sent yet" is two conditions, and both matter.** The destination must still be editable
 * ({@see Order::destinationIsEditable()}: not «جاري التوصيل», not closed), because an order
 * nobody may re-address is not something an admin can act on. And it must not sit in an open
 * parcel, because that parcel already carries the name it was sent with and nothing here changes
 * it. What is left is exactly the list the review screen hands the admin to fix one by one.
 *
 * The status rule is spelled out as a `whereIn` over every case rather than repeated as SQL, so a
 * status added to the enum lands on the right side of it without anyone editing this file.
 */
final class OrdersAwaitingNawrisDestination
{
    /**
     * @return Builder<Order>
     */
    public function forCity(int $cityId): Builder
    {
        return $this->awaiting()->where('orders.city_id', $cityId);
    }

    /**
     * @return Builder<Order>
     */
    public function forRegion(int $regionId): Builder
    {
        return $this->awaiting()->where('orders.region_id', $regionId);
    }

    /**
     * @return Builder<Order>
     */
    private function awaiting(): Builder
    {
        $editable = array_values(array_map(
            fn (OrderStatus $status): string => $status->value,
            array_filter(
                OrderStatus::cases(),
                fn (OrderStatus $status): bool => $status !== OrderStatus::OutForDelivery && ! $status->isClosed(),
            ),
        ));

        return Order::query()
            ->whereIn('orders.status', $editable)
            // A soft-deleted link or parcel is history, not a parcel on the road — the same reading
            // CarrierService::ordersNotLodged() makes.
            ->whereNotExists(
                fn ($link) => $link->select(DB::raw('1'))
                    ->from('nawris_parcel_orders')
                    ->join('nawris_parcels', 'nawris_parcels.id', '=', 'nawris_parcel_orders.nawris_parcel_id')
                    ->whereColumn('nawris_parcel_orders.order_id', 'orders.id')
                    ->whereNull('nawris_parcel_orders.deleted_at')
                    ->whereNull('nawris_parcels.deleted_at')
                    ->whereNull('nawris_parcels.closed_at'),
            );
    }
}
