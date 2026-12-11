<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Carrier\CarrierService;
use App\Domain\Order\DTOs\OrderData;
use App\Domain\Order\Exceptions\BundleBelongsToAnotherCustomer;
use App\Domain\Order\Exceptions\CompensationOrderCannotBeBundled;
use App\Domain\Order\Exceptions\InstantOrderCannotBeBundled;
use App\Domain\Order\Exceptions\OrderAlreadyInABundle;
use App\Domain\Order\Exceptions\OrderBundleMembershipIsFixed;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;

/**
 * The rules for who may be in a bundle (ORDER-BUNDLES-DESIGN.md §4).
 *
 * One customer per bundle, no compensation or instant orders, one bundle per order, and no
 * membership change once an order is closed or out with the carrier.
 */
final class GuardBundleMembership
{
    /**
     * @throws BundleBelongsToAnotherCustomer
     * @throws CompensationOrderCannotBeBundled
     */
    public function forNewOrder(OrderBundle $bundle, OrderData $data): void
    {
        if ((int) $bundle->customer_id !== $data->customerId) {
            throw BundleBelongsToAnotherCustomer::make((string) $bundle->code);
        }

        if ($data->isCompensation) {
            throw CompensationOrderCannotBeBundled::make();
        }
    }

    /**
     * @throws BundleBelongsToAnotherCustomer
     * @throws InstantOrderCannotBeBundled
     * @throws OrderAlreadyInABundle
     * @throws OrderBundleMembershipIsFixed
     */
    public function mayJoin(OrderBundle $bundle, Order $order): void
    {
        if ((int) $bundle->customer_id !== (int) $order->customer_id) {
            throw BundleBelongsToAnotherCustomer::make((string) $bundle->code);
        }

        if ($order->isInstant()) {
            throw InstantOrderCannotBeBundled::make((string) $order->code);
        }

        // An order already in this bundle never reaches here: AttachOrdersToBundle skips it, so
        // this refuses only an order in another bundle.
        if ($order->order_bundle_id !== null) {
            // Read without the relation: strict mode forbids lazy loading on a multi-row result,
            // and the bundle may be soft-deleted.
            $currentCode = OrderBundle::withTrashed()->whereKey($order->order_bundle_id)->value('code');

            throw OrderAlreadyInABundle::make((string) $order->code, (string) $currentCode);
        }

        $this->mayChange($order);
    }

    /**
     * @throws OrderBundleMembershipIsFixed
     */
    public function mayLeave(Order $order): void
    {
        $this->mayChange($order);
    }

    /**
     * The codes of the orders that may not leave, for a caller that must name them all instead of
     * stopping at the first.
     *
     * @param  iterable<Order>  $orders
     * @return list<string>
     */
    public function codesThatMayNotLeave(iterable $orders): array
    {
        $codes = [];

        foreach ($orders as $order) {
            if ($this->fixedBecauseOf($order) !== null) {
                $codes[] = (string) $order->code;
            }
        }

        return $codes;
    }

    /**
     * @throws OrderBundleMembershipIsFixed
     */
    private function mayChange(Order $order): void
    {
        $fixed = $this->fixedBecauseOf($order);

        if ($fixed !== null) {
            throw $fixed;
        }
    }

    private function fixedBecauseOf(Order $order): ?OrderBundleMembershipIsFixed
    {
        if ($order->status->isClosed()) {
            return OrderBundleMembershipIsFixed::closed((string) $order->code);
        }

        // Asked through the Service like `DeleteOrder` does, but resolved here rather than injected:
        // OrderService builds the action that owns this guard, and CarrierService reaches
        // OrderService again through the settlement import, so a constructor dependency would be
        // a cycle the container cannot build.
        $parcel = app(CarrierService::class)->openParcelFor($order);

        return $parcel !== null
            ? OrderBundleMembershipIsFixed::inParcel((string) $order->code, (string) $parcel->code)
            : null;
    }
}
