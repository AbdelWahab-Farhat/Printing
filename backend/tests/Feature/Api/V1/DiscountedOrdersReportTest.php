<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Customer\Models\Customer;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * Where the period's discounts went: the orders behind «الخصومات», largest first.
 *
 * The same orders the profit report counts — delivered or settled in the period, compensation
 * orders aside — so the rows add up to its discount line.
 *
 * Arrange - Act - Assert throughout.
 */
class DiscountedOrdersReportTest extends TestCase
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
    private function auth(PermissionName ...$permissions): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, $permissions));

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /** @param  array<string, mixed>  $attributes */
    private function delivered(string $discount, string $grandTotal, string $on, array $attributes = []): Order
    {
        return Order::factory()->status(OrderStatus::Delivered)->create([
            'discount' => $discount,
            'grand_total' => $grandTotal,
            'items_total' => $grandTotal,
            'delivered_at' => $on.' 10:00:00',
        ] + $attributes);
    }

    public function test_it_needs_the_profit_report_permission(): void
    {
        // Act
        $response = $this->withHeaders($this->auth(PermissionName::ViewOrders))
            ->getJson('/api/v1/reports/profit-loss/discounts?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertForbidden();
    }

    public function test_the_period_is_required(): void
    {
        // Act
        $response = $this->withHeaders($this->auth(PermissionName::ViewProfitAndLossReport))
            ->getJson('/api/v1/reports/profit-loss/discounts');

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors(['from', 'to']);
    }

    public function test_the_discounted_orders_of_the_period_are_listed_largest_discount_first(): void
    {
        // Arrange
        $customer = Customer::factory()->create(['name' => 'مخبز النور']);
        $small = $this->delivered('40.00', '160.00', '2026-03-05');
        $large = $this->delivered('265.00', '235.00', '2026-03-20', ['customer_id' => $customer->id]);
        $this->delivered('0.00', '300.00', '2026-03-10');           // no discount
        $this->delivered('90.00', '110.00', '2026-02-27');          // another month
        Order::factory()->status(OrderStatus::Ready)->create([      // not delivered yet
            'discount' => '70.00', 'grand_total' => '30.00', 'items_total' => '100.00',
        ]);

        // Act
        $response = $this->withHeaders($this->auth(PermissionName::ViewProfitAndLossReport))
            ->getJson('/api/v1/reports/profit-loss/discounts?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertOk()
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('meta.total', 2)
            ->assertJsonPath('data.0.id', $large->id)
            ->assertJsonPath('data.0.customer_name', 'مخبز النور')
            ->assertJsonPath('data.0.recognized_on', '2026-03-20')
            ->assertJsonPath('data.0.gross', '500.00')
            ->assertJsonPath('data.0.discount', '265.00')
            ->assertJsonPath('data.0.grand_total', '235.00')
            ->assertJsonPath('data.0.discount_share', '53.0')
            ->assertJsonPath('data.1.id', $small->id)
            ->assertJsonPath('data.1.discount_share', '20.0');
    }
}
