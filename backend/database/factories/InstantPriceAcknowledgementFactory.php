<?php

declare(strict_types=1);

namespace Database\Factories;

use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\InstantPriceAcknowledgement;
use App\Domain\Order\Models\InstantPriceRevision;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<InstantPriceAcknowledgement>
 */
class InstantPriceAcknowledgementFactory extends Factory
{
    protected $model = InstantPriceAcknowledgement::class;

    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'instant_price_revision_id' => InstantPriceRevision::factory(),
            'product_id' => fn (array $attributes) => InstantPriceRevision::query()
                ->whereKey($attributes['instant_price_revision_id'])
                ->value('product_id'),
            'acknowledged_at' => now(),
        ];
    }
}
