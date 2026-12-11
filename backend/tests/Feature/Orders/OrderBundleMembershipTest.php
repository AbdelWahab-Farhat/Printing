<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Carrier\Models\NawrisParcel;
use App\Domain\Carrier\Models\NawrisParcelOrder;
use App\Domain\Catalog\Enums\PricingMode;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductPriceTier;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Customer\Models\Customer;
use App\Domain\Delivery\Models\City;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Actions\GuardBundleMembership;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\OrderType;
use App\Domain\Order\Exceptions\InstantOrderCannotBeBundled;
use App\Domain\Order\Exceptions\OrderAlreadyInABundle;
use App\Domain\Order\Exceptions\OrderBundleMembershipIsFixed;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Permission;
use Tests\Support\GivesPrintableArtwork;
use Tests\TestCase;

/**
 * Who may be in an order bundle, and taking an order straight into one.
 *
 * Arrange - Act - Assert throughout.
 */
class OrderBundleMembershipTest extends TestCase
{
    use GivesPrintableArtwork;
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    /** @return array<string, string> */
    private function compensator(): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo([
            PermissionName::ViewOrders->value,
            PermissionName::ManageOrders->value,
            PermissionName::CompensationOrders->value,
        ]);

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /**
     * A new-order body: 300 bags at 1.100.
     *
     * @param  array<string, mixed>  $overrides
     * @return array<string, mixed>
     */
    private function payload(Customer $customer, array $overrides = []): array
    {
        $product = Product::factory()->create(['pricing_mode' => PricingMode::Tiered, 'min_order_quantity' => '100']);
        $variant = ProductVariant::factory()->create(['product_id' => $product->getKey(), 'label' => '25*35']);
        ProductPriceTier::factory()->create(['product_variant_id' => $variant->getKey(), 'min_quantity' => '100', 'unit_price' => '1.100']);

        return array_merge([
            'customer_id' => $customer->getKey(),
            'city_id' => City::factory()->create(['delivery_price' => '20.00'])->getKey(),
            'address_details' => 'شارع الجمهورية',
            'items' => [[
                'product_id' => $variant->product_id,
                'product_variant_id' => $variant->getKey(),
                'quantity' => '300',
            ]],
            'design_ids' => [$this->printableDesignId((int) $customer->getKey())],
        ], $overrides);
    }

    private function guard(): GuardBundleMembership
    {
        return app(GuardBundleMembership::class);
    }

    public function test_an_order_taken_without_a_bundle_has_none(): void
    {
        $customer = Customer::factory()->create();

        $response = $this->withHeaders($this->compensator())->postJson('/api/v1/orders', $this->payload($customer));

        $response->assertCreated();
        $this->assertNull(Order::query()->firstOrFail()->order_bundle_id);
    }

    public function test_an_order_can_be_taken_straight_into_a_bundle(): void
    {
        $customer = Customer::factory()->create();
        $bundle = OrderBundle::factory()->create(['customer_id' => $customer->getKey()]);

        $response = $this->withHeaders($this->compensator())
            ->postJson('/api/v1/orders', $this->payload($customer, ['order_bundle_id' => $bundle->getKey()]));

        $response->assertCreated();
        $this->assertSame($bundle->getKey(), Order::query()->firstOrFail()->order_bundle_id);
    }

    public function test_another_customers_bundle_is_refused(): void
    {
        $customer = Customer::factory()->create();
        $bundle = OrderBundle::factory()->create();

        $response = $this->withHeaders($this->compensator())
            ->postJson('/api/v1/orders', $this->payload($customer, ['order_bundle_id' => $bundle->getKey()]));

        $response->assertStatus(422)->assertJsonValidationErrors('order_bundle_id');
        $this->assertSame(0, Order::query()->count());
    }

    public function test_a_compensation_order_cannot_be_taken_into_a_bundle(): void
    {
        $customer = Customer::factory()->create();
        $bundle = OrderBundle::factory()->create(['customer_id' => $customer->getKey()]);

        $response = $this->withHeaders($this->compensator())->postJson('/api/v1/orders', $this->payload($customer, [
            'order_bundle_id' => $bundle->getKey(),
            'is_compensation' => true,
            'compensation_reason' => 'print_defect',
        ]));

        $response->assertStatus(422)->assertJsonValidationErrors('is_compensation');
        $this->assertSame(0, Order::query()->count());
    }

    public function test_a_deleted_bundle_is_not_found_by_validation(): void
    {
        $customer = Customer::factory()->create();
        $bundle = OrderBundle::factory()->create(['customer_id' => $customer->getKey()]);
        $bundle->delete();

        $response = $this->withHeaders($this->compensator())
            ->postJson('/api/v1/orders', $this->payload($customer, ['order_bundle_id' => $bundle->getKey()]));

        $response->assertStatus(422)->assertJsonValidationErrors('order_bundle_id');
    }

    public function test_may_join_refuses_an_instant_order(): void
    {
        $customer = Customer::factory()->create();
        $bundle = OrderBundle::factory()->create(['customer_id' => $customer->getKey()]);
        $order = Order::factory()->create(['customer_id' => $customer->getKey(), 'order_type' => OrderType::Instant]);

        $this->expectException(InstantOrderCannotBeBundled::class);

        $this->guard()->mayJoin($bundle, $order);
    }

    public function test_may_join_refuses_an_order_in_another_bundle(): void
    {
        $customer = Customer::factory()->create();
        $bundle = OrderBundle::factory()->create(['customer_id' => $customer->getKey()]);
        $other = OrderBundle::factory()->create(['customer_id' => $customer->getKey()]);
        $order = Order::factory()->create(['customer_id' => $customer->getKey()]);
        $order->forceFill(['order_bundle_id' => $other->getKey()])->save();

        $second = Order::factory()->create(['customer_id' => $customer->getKey()]);
        $loaded = Order::query()->whereKey([$order->getKey(), $second->getKey()])->orderBy('id')->get()->first();

        $this->expectException(OrderAlreadyInABundle::class);
        $this->expectExceptionMessage("الطلبية {$loaded->code} في المجموعة {$other->code} بالفعل — أزلها منها أولاً");

        $this->guard()->mayJoin($bundle, $loaded);
    }

    public function test_may_leave_refuses_a_delivered_order(): void
    {
        $order = Order::factory()->status(OrderStatus::Delivered)->create();

        $this->expectException(OrderBundleMembershipIsFixed::class);

        $this->guard()->mayLeave($order);
    }

    public function test_may_leave_refuses_an_order_in_an_open_parcel(): void
    {
        $order = Order::factory()->create();
        $parcel = NawrisParcel::factory()->create(['closed_at' => null]);
        NawrisParcelOrder::factory()->create(['nawris_parcel_id' => $parcel->getKey(), 'order_id' => $order->getKey()]);

        $this->expectException(OrderBundleMembershipIsFixed::class);

        $this->guard()->mayLeave($order);
    }
}
