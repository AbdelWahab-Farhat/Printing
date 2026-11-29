<?php

declare(strict_types=1);

namespace Database\Factories;

use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderLineEdit;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<OrderLineEdit>
 */
class OrderLineEditFactory extends Factory
{
    protected $model = OrderLineEdit::class;

    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'order_id' => Order::factory(),
            'order_item_id' => fn (array $attributes) => OrderItem::factory()->create(['order_id' => $attributes['order_id']]),
            'user_id' => null,
            'order_status' => OrderStatus::ReadyToPrint,
            'old_quantity' => '300.000',
            'new_quantity' => '250.000',
            'old_stock_quantity' => null,
            'new_stock_quantity' => null,
            'old_unit_price' => '1.100',
            'new_unit_price' => '1.100',
            'old_line_total' => '330.00',
            'new_line_total' => '275.00',
            'old_grand_total' => '330.00',
            'new_grand_total' => '275.00',
        ];
    }
}
