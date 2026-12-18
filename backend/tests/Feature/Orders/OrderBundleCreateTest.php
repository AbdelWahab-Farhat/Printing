<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Catalog\Enums\PricingMode;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductCategory;
use App\Domain\Catalog\Models\ProductPriceTier;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Customer\Models\Customer;
use App\Domain\Delivery\Models\City;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderFlow;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Spatie\Permission\Models\Permission;
use Tests\Support\GivesPrintableArtwork;
use Tests\TestCase;

/**
 * Creating a bundle with its orders in one request, all or nothing.
 *
 * Arrange - Act - Assert throughout.
 */
class OrderBundleCreateTest extends TestCase
{
    use GivesPrintableArtwork;
    use RefreshDatabase;

    private const URL = '/api/v1/order-bundles';

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    /** @return array<string, string> */
    private function manager(): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo([PermissionName::ViewOrders->value, PermissionName::ManageOrders->value]);

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    private function variant(bool $outsourced = false): ProductVariant
    {
        $product = Product::factory()->create(array_filter([
            'pricing_mode' => PricingMode::Tiered,
            'min_order_quantity' => '10',
            'product_category_id' => $outsourced ? ProductCategory::factory()->outsourced()->create()->id : null,
        ]));
        $variant = ProductVariant::factory()->create([
            'product_id' => $product->getKey(),
            'label' => '25*35',
        ]);
        if ($outsourced) {
            // An outsourced size sits on no shelf of ours.
            $variant->forceFill(['cost_price' => '1.000', 'stock_item_id' => null])->save();
        }
        ProductPriceTier::factory()->create([
            'product_variant_id' => $variant->getKey(),
            'min_quantity' => '10',
            'unit_price' => '1.100',
        ]);

        return $variant;
    }

    /**
     * One per-order block.
     *
     * @param  array<string, mixed>  $overrides
     * @return array<string, mixed>
     */
    private function order(ProductVariant $variant, int $customerId, array $overrides = []): array
    {
        return array_merge([
            'items' => [[
                'product_id' => $variant->product_id,
                'product_variant_id' => $variant->getKey(),
                'quantity' => '10',
            ]],
            'design_ids' => [$this->printableDesignId($customerId)],
        ], $overrides);
    }

    /**
     * @param  array<string, mixed>  $overrides
     * @return array<string, mixed>
     */
    private function shared(Customer $customer, array $overrides = []): array
    {
        return array_merge([
            'customer_id' => $customer->getKey(),
            'city_id' => City::factory()->create(['delivery_price' => '20.00'])->getKey(),
            'recipient_phone' => '0910000000',
        ], $overrides);
    }

    public function test_one_request_creates_a_bundle_and_three_orders_of_mixed_kinds(): void
    {
        $customer = Customer::factory()->create();
        $id = (int) $customer->getKey();
        $vendorA = Vendor::factory()->create();
        $vendorB = Vendor::factory()->create();
        $payload = $this->shared($customer, ['notes' => 'together', 'orders' => [
            $this->order($this->variant(), $id),
            $this->order($this->variant(true), $id, ['vendor_id' => $vendorA->getKey()]),
            $this->order($this->variant(true), $id, ['vendor_id' => $vendorB->getKey()]),
        ]]);

        $response = $this->withHeaders($this->manager())->postJson(self::URL, $payload);

        $response->assertCreated()->assertJsonStructure(['status', 'message', 'data' => ['id', 'code', 'orders']]);
        $this->assertStringStartsWith('G', $response->json('data.code'));
        $this->assertCount(3, $response->json('data.orders'));
        $orders = Order::query()->orderBy('id')->get();
        $this->assertSame([$response->json('data.id')], $orders->pluck('order_bundle_id')->unique()->all());
        $this->assertSame(
            [OrderFlow::Standard, OrderFlow::Outsourced, OrderFlow::Outsourced],
            $orders->pluck('production_flow')->all(),
        );
        $this->assertSame([null, $vendorA->getKey(), $vendorB->getKey()], $orders->pluck('vendor_id')->all());
        $this->assertSame([$payload['city_id']], $orders->pluck('city_id')->unique()->all());
        $this->assertSame(['0910000000'], $orders->pluck('recipient_phone')->unique()->all());
        $this->assertSame('together', OrderBundle::query()->firstOrFail()->notes);
    }

    public function test_a_failing_order_rolls_back_the_whole_bundle(): void
    {
        $customer = Customer::factory()->create();
        $id = (int) $customer->getKey();
        $payload = $this->shared($customer, ['orders' => [
            $this->order($this->variant(), $id),
            $this->order($this->variant(), $id),
            $this->order($this->variant(true), $id),
        ]]);

        $response = $this->withHeaders($this->manager())->postJson(self::URL, $payload);

        $response->assertUnprocessable();
        $this->assertArrayHasKey('orders.2.vendor_id', $response->json('errors'));
        $this->assertSame(0, OrderBundle::query()->count());
        $this->assertSame(0, Order::query()->count());
    }

    public function test_an_inactive_customer_is_refused_for_the_bundle_not_its_first_order(): void
    {
        $customer = Customer::factory()->create(['is_active' => false]);
        $payload = $this->shared($customer, ['orders' => [
            $this->order($this->variant(), (int) $customer->getKey()),
        ]]);

        $response = $this->withHeaders($this->manager())->postJson(self::URL, $payload);

        $response->assertUnprocessable();
        $this->assertStringContainsString((string) $customer->name, (string) $response->json('message'));
        $this->assertArrayNotHasKey('orders.0', $response->json('errors') ?? []);
        $this->assertSame(0, OrderBundle::query()->count());
        $this->assertSame(0, Order::query()->count());
    }

    public function test_an_inactive_customer_cannot_get_even_an_empty_bundle(): void
    {
        $customer = Customer::factory()->create(['is_active' => false]);

        $response = $this->withHeaders($this->manager())
            ->postJson(self::URL, ['customer_id' => $customer->getKey()]);

        $response->assertUnprocessable();
        $this->assertSame(0, OrderBundle::query()->count());
    }

    public function test_mixed_benches_inside_one_order_are_still_refused(): void
    {
        $customer = Customer::factory()->create();
        $id = (int) $customer->getKey();
        $inHouse = $this->variant();
        $outsourced = $this->variant(true);
        $mixed = $this->order($inHouse, $id, ['vendor_id' => Vendor::factory()->create()->getKey()]);
        $mixed['items'][] = [
            'product_id' => $outsourced->product_id,
            'product_variant_id' => $outsourced->getKey(),
            'quantity' => '10',
        ];

        $response = $this->withHeaders($this->manager())
            ->postJson(self::URL, $this->shared($customer, ['orders' => [$mixed]]));

        $response->assertUnprocessable();
        $this->assertArrayHasKey('orders.0.items', $response->json('errors'));
        $this->assertSame(0, OrderBundle::query()->count());
    }

    /** @return array<string, array{string, mixed}> */
    public static function compensationKeys(): array
    {
        return [
            'flag' => ['is_compensation', true],
            'reason' => ['compensation_reason', 'other'],
            'note' => ['compensation_note', 'x'],
            'original order' => ['compensates_order_id', 1],
        ];
    }

    #[DataProvider('compensationKeys')]
    public function test_compensation_fields_are_prohibited_in_a_bundle(string $key, mixed $value): void
    {
        $customer = Customer::factory()->create();
        $payload = $this->shared($customer, ['orders' => [
            $this->order($this->variant(), (int) $customer->getKey(), [$key => $value]),
        ]]);

        $response = $this->withHeaders($this->manager())->postJson(self::URL, $payload);

        $response->assertUnprocessable();
        $this->assertArrayHasKey("orders.0.{$key}", $response->json('errors'));
    }

    public function test_the_same_client_token_returns_the_first_bundle(): void
    {
        $customer = Customer::factory()->create();
        $id = (int) $customer->getKey();
        $variant = $this->variant();
        $payload = $this->shared($customer, ['client_token' => 'abc-123', 'orders' => [
            $this->order($variant, $id),
            $this->order($variant, $id),
        ]]);
        $headers = $this->manager();

        $first = $this->withHeaders($headers)->postJson(self::URL, $payload);
        $second = $this->withHeaders($headers)->postJson(self::URL, $payload);

        $first->assertCreated();
        $second->assertCreated();
        $this->assertSame($first->json('data.id'), $second->json('data.id'));
        $this->assertSame(1, OrderBundle::query()->count());
        $this->assertSame(2, Order::query()->count());
        $this->assertCount(2, $second->json('data.orders'));
    }

    public function test_a_bundle_can_be_created_empty(): void
    {
        $customer = Customer::factory()->create();

        $response = $this->withHeaders($this->manager())
            ->postJson(self::URL, ['customer_id' => $customer->getKey()]);

        $response->assertCreated();
        $this->assertSame([], $response->json('data.orders'));
        $this->assertSame(0, Order::query()->count());
    }

    public function test_orders_can_be_added_to_an_existing_bundle(): void
    {
        $customer = Customer::factory()->create();
        $id = (int) $customer->getKey();
        $bundle = OrderBundle::factory()->create(['customer_id' => $id]);
        $variant = $this->variant();
        $payload = [
            'city_id' => City::factory()->create(['delivery_price' => '20.00'])->getKey(),
            'orders' => [$this->order($variant, $id), $this->order($variant, $id)],
        ];

        $response = $this->withHeaders($this->manager())
            ->postJson(self::URL."/{$bundle->getKey()}/orders", $payload);

        $response->assertCreated()->assertJsonPath('data.id', $bundle->getKey());
        $orders = Order::query()->get();
        $this->assertCount(2, $orders);
        $this->assertSame([$bundle->getKey()], $orders->pluck('order_bundle_id')->unique()->all());
        $this->assertSame([$id], $orders->pluck('customer_id')->unique()->all());
    }

    public function test_an_additional_cost_in_a_bundled_order_needs_a_reason_naming_that_order(): void
    {
        $customer = Customer::factory()->create();
        $id = (int) $customer->getKey();
        $variant = $this->variant();
        $payload = $this->shared($customer, ['orders' => [
            $this->order($variant, $id),
            $this->order($variant, $id, ['additional_cost' => '5']),
        ]]);

        $response = $this->withHeaders($this->manager())->postJson(self::URL, $payload);

        $response->assertUnprocessable();
        $this->assertArrayHasKey('orders.1.additional_cost_reason', $response->json('errors'));
        $this->assertArrayNotHasKey('orders.0.additional_cost_reason', $response->json('errors'));
    }

    public function test_the_other_reason_needs_a_note_naming_that_order(): void
    {
        $customer = Customer::factory()->create();
        $id = (int) $customer->getKey();
        $variant = $this->variant();
        $payload = $this->shared($customer, ['orders' => [
            $this->order($variant, $id),
            $this->order($variant, $id, ['additional_cost' => '5', 'additional_cost_reason' => 'other']),
        ]]);

        $response = $this->withHeaders($this->manager())->postJson(self::URL, $payload);

        $response->assertUnprocessable();
        $this->assertArrayHasKey('orders.1.additional_cost_note', $response->json('errors'));
    }

    public function test_colours_may_only_name_a_design_of_the_same_order(): void
    {
        $customer = Customer::factory()->create();
        $id = (int) $customer->getKey();
        $variant = $this->variant();
        $first = $this->order($variant, $id);
        $second = $this->order($variant, $id);
        $second['design_colors'] = [[
            'design_id' => $first['design_ids'][0],
            'print_colors' => [['name' => 'Red', 'hex' => '#FF0000']],
        ]];

        $response = $this->withHeaders($this->manager())
            ->postJson(self::URL, $this->shared($customer, ['orders' => [$first, $second]]));

        $response->assertUnprocessable();
        $this->assertArrayHasKey('orders.1.design_colors.0.design_id', $response->json('errors'));
    }

    public function test_unauthenticated_is_401(): void
    {
        $this->postJson(self::URL, [])->assertUnauthorized();
    }

    public function test_without_orders_manage_is_403(): void
    {
        $user = User::factory()->create();
        $user->givePermissionTo(PermissionName::ViewOrders->value);

        $this->withHeaders(['Authorization' => 'Bearer '.$user->createToken('t')->plainTextToken])
            ->postJson(self::URL, [])->assertForbidden();
    }

    public function test_unknown_bundle_is_404(): void
    {
        $this->withHeaders($this->manager())->postJson(self::URL.'/999999/orders', [])->assertNotFound();
    }
}
