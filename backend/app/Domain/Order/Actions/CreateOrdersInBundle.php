<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\Order\DTOs\OrderData;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use App\Support\Exceptions\FailureScope;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Takes several orders into one bundle, each exactly as {@see CreateOrder} takes it alone.
 *
 * One transaction, so a refused order rolls the whole set back. When [$scoped] is set, each order
 * announces its position to {@see FailureScope} first, so a refusal reads `orders.2.vendor_id`
 * rather than `vendor_id`. The scope is left set when something throws on purpose: the exception
 * renderer reads it after this action has unwound, and the binding dies with the request.
 */
final class CreateOrdersInBundle
{
    public function __construct(
        private readonly CreateOrder $createOrder,
        private readonly GuardBundleMembership $guard,
        private readonly FailureScope $scope,
    ) {}

    /**
     * @param  list<OrderData>  $orders
     * @return Collection<int, Order>
     */
    public function __invoke(OrderBundle $bundle, array $orders, ?User $actor, bool $scoped): Collection
    {
        return DB::transaction(function () use ($bundle, $orders, $actor, $scoped): Collection {
            // Locked so a delete of the bundle cannot slip in between the checks and the inserts.
            $locked = OrderBundle::query()->whereKey($bundle->getKey())->lockForUpdate()->firstOrFail();

            $created = new Collection;

            foreach (array_values($orders) as $index => $data) {
                if ($scoped) {
                    $this->scope->enter("orders.{$index}");
                }

                $this->guard->forNewOrder($locked, $data);

                $created->push(($this->createOrder)($this->inBundle($data, (int) $locked->getKey()), $actor));
            }

            if ($scoped) {
                $this->scope->leave();
            }

            return $created;
        });
    }

    private function inBundle(OrderData $data, int $bundleId): OrderData
    {
        return new OrderData(...[...get_object_vars($data), 'orderBundleId' => $bundleId]);
    }
}
