<?php

declare(strict_types=1);

namespace Database\Factories;

use App\Domain\Catalog\Models\Product;
use App\Domain\Order\Models\InstantPriceRevision;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<InstantPriceRevision>
 */
class InstantPriceRevisionFactory extends Factory
{
    protected $model = InstantPriceRevision::class;

    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'product_id' => Product::factory(),
            'snapshot' => [
                'unit' => 'kilogram',
                'sizes' => [
                    ['id' => 1, 'label' => 'صغير', 'width_cm' => 25, 'height_cm' => 35, 'price' => '36.000', 'tiered' => false],
                ],
            ],
            'is_initial' => false,
            'changed_by' => null,
        ];
    }
}
