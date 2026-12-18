<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Support\Facades\DB;

/**
 * Takes one order out of its bundle; the order itself stays as it is.
 */
final class DetachOrderFromBundle
{
    public function __construct(private readonly GuardBundleMembership $guard) {}

    public function __invoke(OrderBundle $bundle, Order $order): void
    {
        DB::transaction(function () use ($bundle, $order): void {
            OrderBundle::query()->whereKey($bundle->getKey())->lockForUpdate()->firstOrFail();

            // Read again under the lock: the order may have left, or moved, since it was bound.
            $locked = Order::query()
                ->whereKey($order->getKey())
                ->where('order_bundle_id', $bundle->getKey())
                ->lockForUpdate()
                ->firstOrFail();

            $this->guard->mayLeave($locked);

            $locked->forceFill(['order_bundle_id' => null])->save();
        });
    }
}
