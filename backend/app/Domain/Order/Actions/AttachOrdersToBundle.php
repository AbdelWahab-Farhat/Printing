<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Support\Facades\DB;

/**
 * Puts existing orders into a bundle, all or nothing.
 *
 * The bundle row is locked first, the same lock {@see CreateOrdersInBundle} takes, so membership
 * changes and order creation into the bundle line up one behind the other. Each order is saved on
 * its own, not by a mass update, so the audit trail records the change. An order already in this
 * bundle is left alone, so attaching it again is not an error.
 *
 * Joining orders take the bundle's delivery details ({@see SyncBundleDelivery::alignJoining()}):
 * one that cannot refuses the whole attach, and one that would move to «إعادة إرسال» needs
 * [$confirmResend].
 */
final class AttachOrdersToBundle
{
    public function __construct(
        private readonly GuardBundleMembership $guard,
        private readonly SyncBundleDelivery $syncDelivery,
    ) {}

    /**
     * @param  list<int>  $orderIds
     */
    public function __invoke(OrderBundle $bundle, array $orderIds, ?User $actor = null, bool $confirmResend = false): void
    {
        DB::transaction(function () use ($bundle, $orderIds, $actor, $confirmResend): void {
            $locked = OrderBundle::query()->whereKey($bundle->getKey())->lockForUpdate()->firstOrFail();

            $orders = Order::query()->whereKey($orderIds)->orderBy('id')->lockForUpdate()->get();

            // An order deleted after validation must not be skipped quietly: all or nothing.
            $missing = array_values(array_diff($orderIds, $orders->modelKeys()));

            if ($missing !== []) {
                throw (new ModelNotFoundException)->setModel(Order::class, $missing);
            }

            // An order already in this bundle is already where it was asked to be: skipped, with
            // nothing written, so a retry after a lost reply is answered as a success.
            $joining = $orders->reject(
                fn (Order $order) => (int) $order->order_bundle_id === (int) $locked->getKey(),
            );

            foreach ($joining as $order) {
                $this->guard->mayJoin($locked, $order);
            }

            // Aligned before they join, so the reference is always one of the orders already there.
            $this->syncDelivery->alignJoining($locked, $joining, $actor, $confirmResend);

            foreach ($joining as $order) {
                $order->refresh()->forceFill(['order_bundle_id' => $locked->getKey()])->save();
            }
        });
    }
}
