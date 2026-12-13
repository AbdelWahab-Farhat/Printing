<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Customer\Exceptions\CustomerIsInactive;
use App\Domain\Customer\Models\Customer;
use App\Domain\Identity\Models\User;
use App\Domain\Order\DTOs\OrderBundleData;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Support\Facades\DB;

/**
 * A bundle and its first orders, written together or not at all.
 *
 * **Placed once, like {@see PlaceOrderOnce}**: under the customer's row lock, a `client_token`
 * already used by this customer returns that bundle unchanged, deleted ones included, so a resend
 * after a lost reply never makes a second bundle or a second set of orders.
 */
final class CreateOrderBundle
{
    public function __construct(
        private readonly AllocateOrderBundleIdentifier $allocate,
        private readonly CreateOrdersInBundle $createOrders,
    ) {}

    public function __invoke(OrderBundleData $data, ?User $actor): OrderBundle
    {
        return DB::transaction(function () use ($data, $actor): OrderBundle {
            $customer = Customer::query()->whereKey($data->customerId)->lockForUpdate()->firstOrFail();

            if ($data->clientToken !== null) {
                $placed = OrderBundle::withTrashed()
                    ->where('customer_id', $data->customerId)
                    ->where('client_token', $data->clientToken)
                    ->first();

                if ($placed !== null) {
                    return $placed;
                }
            }

            // The same refusal CreateOrder makes, said here for the bundle as a whole: checked
            // before any order enters the failure scope, so it is not filed under `orders.0`.
            if (! $customer->is_active) {
                throw CustomerIsInactive::make((string) $customer->name);
            }

            $identifier = ($this->allocate)();

            $bundle = new OrderBundle(['notes' => $data->notes]);
            $bundle->forceFill([
                'id' => $identifier->id,
                'code' => $identifier->code,
                'customer_id' => $data->customerId,
                'client_token' => $data->clientToken,
                'created_by' => $actor?->getKey(),
            ])->save();

            ($this->createOrders)($bundle, $data->ordersAsData(), $actor, scoped: true);

            return $bundle;
        });
    }
}
