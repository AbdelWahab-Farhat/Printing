<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Order\Exceptions\OrderBundleCannotBeDeleted;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Support\Facades\DB;

/**
 * Deletes a bundle while every order in it could still leave it. The orders stay, each saved on
 * its own so its trail shows the bundle going.
 */
final class DeleteOrderBundle
{
    public function __construct(private readonly GuardBundleMembership $guard) {}

    /**
     * @throws OrderBundleCannotBeDeleted
     */
    public function __invoke(OrderBundle $bundle): void
    {
        DB::transaction(function () use ($bundle): void {
            $locked = OrderBundle::query()->whereKey($bundle->getKey())->lockForUpdate()->firstOrFail();

            $orders = Order::query()->where('order_bundle_id', $locked->getKey())->orderBy('id')->lockForUpdate()->get();

            $fixed = $this->guard->codesThatMayNotLeave($orders);

            if ($fixed !== []) {
                throw OrderBundleCannotBeDeleted::make($fixed);
            }

            // Trashed orders too: one left pointing at a deleted bundle could never be attached
            // again after a restore, and no endpoint could take it out.
            $holders = Order::withTrashed()->where('order_bundle_id', $locked->getKey())->orderBy('id')->lockForUpdate()->get();

            foreach ($holders as $order) {
                $order->forceFill(['order_bundle_id' => null])->save();
            }

            $locked->delete();
        });
    }
}
