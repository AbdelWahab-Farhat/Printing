<?php

namespace Database\Factories;

use App\Domain\Customer\Models\Customer;
use App\Domain\Order\Actions\AllocateOrderBundleIdentifier;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<OrderBundle>
 */
class OrderBundleFactory extends Factory
{
    /** @var class-string<OrderBundle> */
    protected $model = OrderBundle::class;

    /**
     * The code is normally allocated by the action that creates a bundle, which the factory
     * bypasses, so it reserves an id the same way.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        $identifier = app(AllocateOrderBundleIdentifier::class)();

        return [
            'id' => $identifier->id,
            'code' => $identifier->code,
            'customer_id' => Customer::factory(),
        ];
    }
}
