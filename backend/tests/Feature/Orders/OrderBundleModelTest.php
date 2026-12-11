<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

/**
 * The bundle row itself: its G code, its link to orders, and what deleting it leaves behind.
 *
 * Arrange - Act - Assert throughout.
 */
class OrderBundleModelTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_bundle_gets_a_g_code_equal_to_its_id(): void
    {
        // Arrange / Act
        $bundle = OrderBundle::factory()->create();

        // Assert
        $this->assertSame('G'.$bundle->id, $bundle->code);
    }

    public function test_an_order_belongs_to_at_most_one_bundle(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();
        $order = Order::factory()->create(['customer_id' => $bundle->customer_id]);
        $order->forceFill(['order_bundle_id' => $bundle->id])->save();

        // Act
        $order = $order->fresh();

        // Assert
        $this->assertTrue($order->bundle->is($bundle));
        $this->assertSame([$order->id], $bundle->orders()->pluck('id')->all());
    }

    public function test_deleting_a_bundle_row_leaves_its_orders(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();
        $order = Order::factory()->create(['customer_id' => $bundle->customer_id]);
        $order->forceFill(['order_bundle_id' => $bundle->id])->save();

        // Act
        $bundle->forceDelete();

        // Assert
        $this->assertNull($order->fresh()->order_bundle_id);
    }

    public function test_the_bundle_foreign_key_on_orders_is_indexed(): void
    {
        // Assert
        $indexed = collect(Schema::getIndexes('orders'))
            ->contains(fn (array $index) => $index['columns'] === ['order_bundle_id']);

        $this->assertTrue($indexed);
    }
}
