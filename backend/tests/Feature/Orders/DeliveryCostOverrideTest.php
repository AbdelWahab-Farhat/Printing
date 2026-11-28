<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Delivery\Enums\FulfilmentType;
use App\Domain\Delivery\Models\City;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\DeliveryPayer;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * A delivery cost typed through the removed full order edit (`delivery_cost_override`).
 *
 * > Nothing changes data on deploy. An override already written keeps answering for the delivery
 * > cost until the city or the region changes, which is what the full edit promised; nothing can
 * > write a new one. (Owner's decision, 2026-11-28.)
 *
 * Arrange - Act - Assert throughout.
 */
class DeliveryCostOverrideTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    /** @return array<string, string> */
    private function clerk(): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo([PermissionName::ViewOrders->value, PermissionName::ManageOrders->value]);

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /** An order we pay the courier for, at a city rate of 20, carrying a typed cost of 12. */
    private function order(): Order
    {
        $city = City::factory()->create([
            'fulfilment_type' => FulfilmentType::Delivery,
            'delivery_price' => '20.00',
        ]);

        $order = Order::factory()->status(OrderStatus::New)->create([
            'city_id' => $city->getKey(),
            'city_name' => $city->name,
            'items_total' => '330.00',
            'grand_total' => '330.00',
            'delivery_price' => '20.00',
        ]);
        OrderItem::factory()->create(['order_id' => $order->getKey()]);

        $order->forceFill([
            'delivery_paid_by' => DeliveryPayer::Us,
            'delivery_cost' => '12.00',
            'delivery_cost_override' => '12.00',
        ])->save();

        return $order->refresh();
    }

    /**
     * The whole order sent back as it stands, with [$changes] on top — what the app does.
     *
     * @param  array<string, mixed>  $changes
     */
    private function save(Order $order, array $changes = []): TestResponse
    {
        return $this->withHeaders($this->clerk())->putJson("/api/v1/orders/{$order->id}", array_merge(array_filter([
            'city_id' => $order->city_id,
            'region_id' => $order->region_id,
            'design_source' => $order->design_source->value,
            'address_details' => $order->address_details,
            'discount' => (string) $order->discount,
            'additional_cost' => (string) $order->additional_cost,
        ], fn (mixed $value) => $value !== null), $changes));
    }

    public function test_an_edit_that_leaves_the_destination_keeps_the_typed_cost(): void
    {
        // Arrange
        $order = $this->order();

        // Act — the notes corrected; the delivery cost is worked out again on every save.
        $response = $this->save($order, ['notes' => 'قبل الظهر']);

        // Assert — the typed figure still answers for it.
        $response->assertOk()->assertJsonPath('data.delivery_cost', '12.00');
        $this->assertSame('12.00', (string) $order->refresh()->delivery_cost_override);
    }

    public function test_moving_the_city_lets_the_typed_cost_go(): void
    {
        // Arrange — another delivery city, at 35.
        $order = $this->order();
        $elsewhere = City::factory()->create([
            'fulfilment_type' => FulfilmentType::Delivery,
            'delivery_price' => '35.00',
        ]);

        // Act
        $response = $this->save($order, ['city_id' => $elsewhere->getKey()]);

        // Assert — the override is gone and the cost is the new city's rate.
        $response->assertOk()->assertJsonPath('data.delivery_cost', '35.00');
        $this->assertNull($order->refresh()->delivery_cost_override);
    }
}
