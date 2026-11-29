<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * Staff app 1.20.0 and 1.20.1 still send the removed full edit's fields on the ordinary edit.
 * Each one is refused with a sentence asking for the update, never dropped while the save answers
 * 200 — a typed delivery price that silently did not save would read as saved.
 *
 * Arrange - Act - Assert throughout.
 */
class RemovedFullEditFieldsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    /**
     * @return array<string, array{0: string, 1: mixed}>
     */
    public static function removedFields(): array
    {
        return [
            'delivery price' => ['delivery_price', '45.00'],
            'delivery cost' => ['delivery_cost', '12.00'],
            'shipping company' => ['shipping_company_id', 1],
            'courier name' => ['courier_name', 'سالم'],
            'courier phone' => ['courier_phone', '0921234567'],
            'expected deposit' => ['deposit_expected_amount', '100.00'],
            'order date' => ['placed_at', '2026-11-01'],
        ];
    }

    #[DataProvider('removedFields')]
    public function test_a_removed_field_asks_for_the_app_to_be_updated(string $field, mixed $value): void
    {
        // Arrange — a holder of the old grant, whose app sends the admin section on every save.
        $user = User::factory()->create();
        $user->givePermissionTo([
            PermissionName::ViewOrders->value,
            PermissionName::ManageOrders->value,
            PermissionName::EditOrdersFully->value,
        ]);
        $order = Order::factory()->status(OrderStatus::New)->create();

        // Act
        $response = $this->withHeaders(['Authorization' => 'Bearer '.$user->createToken('t')->plainTextToken])
            ->putJson("/api/v1/orders/{$order->id}", [
                'city_id' => $order->city_id,
                'design_source' => $order->design_source->value,
                'address_details' => $order->address_details,
                'discount' => '0.00',
                'additional_cost' => '0.00',
                $field => $value,
            ]);

        // Assert
        $response->assertStatus(422);
        $this->assertSame(
            ['حدّث التطبيق: هذه الحقول لم تعد تُعدَّل من هنا'],
            $response->json("errors.{$field}"),
        );
    }
}
