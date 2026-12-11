<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Carrier\Models\NawrisParcel;
use App\Domain\Carrier\Models\NawrisParcelOrder;
use App\Domain\Customer\Models\Customer;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Spatie\Activitylog\Models\Activity;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * Attaching existing orders to a bundle, taking one out, and deleting a bundle.
 *
 * Arrange - Act - Assert throughout.
 */
class OrderBundleMembershipChangeTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    /** @param list<string> $permissions
     * @return array<string, string>
     */
    private function as(array $permissions): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo($permissions);

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /** @return array<string, string> */
    private function manager(): array
    {
        return $this->as([PermissionName::ViewOrders->value, PermissionName::ManageOrders->value]);
    }

    private function bundleOf(Customer $customer): OrderBundle
    {
        return OrderBundle::factory()->create(['customer_id' => $customer->getKey()]);
    }

    private function inBundle(OrderBundle $bundle, OrderStatus $status = OrderStatus::New): Order
    {
        $factory = Order::factory();
        $order = ($status === OrderStatus::New ? $factory : $factory->status($status))
            ->create(['customer_id' => $bundle->customer_id]);
        $order->forceFill(['order_bundle_id' => $bundle->getKey()])->save();

        return $order;
    }

    public function test_existing_orders_can_be_attached(): void
    {
        $customer = Customer::factory()->create();
        $bundle = $this->bundleOf($customer);
        $orders = Order::factory()->count(2)->create(['customer_id' => $customer->getKey()]);

        $response = $this->withHeaders($this->manager())
            ->postJson("/api/v1/order-bundles/{$bundle->getKey()}/attach", ['order_ids' => $orders->modelKeys()]);

        $response->assertOk()->assertJsonCount(2, 'data.orders');
        $this->assertSame(2, Order::query()->where('order_bundle_id', $bundle->getKey())->count());
    }

    public function test_attach_is_all_or_nothing(): void
    {
        $customer = Customer::factory()->create();
        $bundle = $this->bundleOf($customer);
        $mine = Order::factory()->create(['customer_id' => $customer->getKey()]);
        $foreign = Order::factory()->create();

        $response = $this->withHeaders($this->manager())
            ->postJson("/api/v1/order-bundles/{$bundle->getKey()}/attach", ['order_ids' => [$mine->getKey(), $foreign->getKey()]]);

        $response->assertStatus(422);
        $this->assertStringContainsString((string) $bundle->code, (string) $response->json('message'));
        $this->assertSame(0, Order::query()->whereNotNull('order_bundle_id')->count());
    }

    public function test_a_delivered_order_cannot_be_attached(): void
    {
        $customer = Customer::factory()->create();
        $bundle = $this->bundleOf($customer);
        $order = Order::factory()->status(OrderStatus::Delivered)->create(['customer_id' => $customer->getKey()]);

        $response = $this->withHeaders($this->manager())
            ->postJson("/api/v1/order-bundles/{$bundle->getKey()}/attach", ['order_ids' => [$order->getKey()]]);

        $response->assertStatus(422);
        $this->assertStringContainsString((string) $order->code, (string) $response->json('message'));
        $this->assertNull($order->fresh()->order_bundle_id);
    }

    public function test_an_order_in_an_open_parcel_cannot_leave(): void
    {
        $bundle = $this->bundleOf(Customer::factory()->create());
        $order = $this->inBundle($bundle);
        $parcel = NawrisParcel::factory()->create(['closed_at' => null]);
        NawrisParcelOrder::factory()->create(['nawris_parcel_id' => $parcel->getKey(), 'order_id' => $order->getKey()]);

        $response = $this->withHeaders($this->manager())
            ->deleteJson("/api/v1/order-bundles/{$bundle->getKey()}/orders/{$order->getKey()}");

        $response->assertStatus(422);
        $this->assertSame($bundle->getKey(), $order->fresh()->order_bundle_id);
    }

    public function test_an_order_can_be_detached(): void
    {
        $bundle = $this->bundleOf(Customer::factory()->create());
        $order = $this->inBundle($bundle);
        $kept = $this->inBundle($bundle);

        $response = $this->withHeaders($this->manager())
            ->deleteJson("/api/v1/order-bundles/{$bundle->getKey()}/orders/{$order->getKey()}");

        $response->assertOk()->assertJsonCount(1, 'data.orders');
        $this->assertNull($order->fresh()->order_bundle_id);
        $this->assertTrue($this->orderLogChangesBundle($order));
        $this->assertSame($bundle->getKey(), $kept->fresh()->order_bundle_id);
    }

    public function test_detaching_an_order_of_another_bundle_is_404(): void
    {
        $customer = Customer::factory()->create();
        $bundle = $this->bundleOf($customer);
        $other = $this->bundleOf($customer);
        $order = $this->inBundle($other);

        $response = $this->withHeaders($this->manager())
            ->deleteJson("/api/v1/order-bundles/{$bundle->getKey()}/orders/{$order->getKey()}");

        $response->assertNotFound();
        $this->assertSame($other->getKey(), $order->fresh()->order_bundle_id);
    }

    public function test_a_bundle_with_only_open_orders_can_be_deleted_and_its_orders_stay(): void
    {
        $bundle = $this->bundleOf(Customer::factory()->create());
        $order = $this->inBundle($bundle);

        $response = $this->withHeaders($this->manager())->deleteJson("/api/v1/order-bundles/{$bundle->getKey()}");

        $response->assertOk()->assertJsonPath('data', null);
        $this->assertSoftDeleted('order_bundles', ['id' => $bundle->getKey()]);
        $this->assertNull(Order::query()->findOrFail($order->getKey())->order_bundle_id);
        $this->assertTrue(
            Activity::query()
                ->where('subject_type', $bundle->getMorphClass())
                ->where('subject_id', $bundle->getKey())
                ->where('event', 'deleted')
                ->exists(),
        );
    }

    public function test_deleting_a_bundle_also_frees_a_trashed_order(): void
    {
        $customer = Customer::factory()->create();
        $bundle = $this->bundleOf($customer);
        $order = $this->inBundle($bundle);
        $order->delete();

        $this->withHeaders($this->manager())->deleteJson("/api/v1/order-bundles/{$bundle->getKey()}")->assertOk();
        $order->restore();

        $this->assertNull($order->fresh()->order_bundle_id);
        $other = $this->bundleOf($customer);
        $this->withHeaders($this->manager())
            ->postJson("/api/v1/order-bundles/{$other->getKey()}/attach", ['order_ids' => [$order->getKey()]])
            ->assertOk();
        $this->assertSame($other->getKey(), $order->fresh()->order_bundle_id);
    }

    private function orderLogChangesBundle(Order $order): bool
    {
        return Activity::query()
            ->where('subject_type', $order->getMorphClass())
            ->where('subject_id', $order->getKey())
            ->get()
            ->contains(fn (Activity $row) => array_key_exists('order_bundle_id', $row->attribute_changes?->get('attributes') ?? []));
    }

    public function test_a_bundle_holding_a_delivered_order_cannot_be_deleted(): void
    {
        $bundle = $this->bundleOf(Customer::factory()->create());
        $open = $this->inBundle($bundle);
        $delivered = $this->inBundle($bundle, OrderStatus::Delivered);

        $response = $this->withHeaders($this->manager())->deleteJson("/api/v1/order-bundles/{$bundle->getKey()}");

        $response->assertStatus(422);
        $this->assertStringContainsString((string) $delivered->code, (string) $response->json('message'));
        $this->assertNotSoftDeleted('order_bundles', ['id' => $bundle->getKey()]);
        $this->assertSame($bundle->getKey(), $open->fresh()->order_bundle_id);
    }

    public function test_attaching_writes_the_order_history(): void
    {
        $customer = Customer::factory()->create();
        $bundle = $this->bundleOf($customer);
        $order = Order::factory()->create(['customer_id' => $customer->getKey()]);

        $this->withHeaders($this->manager())
            ->postJson("/api/v1/order-bundles/{$bundle->getKey()}/attach", ['order_ids' => [$order->getKey()]])
            ->assertOk();

        $logged = Activity::query()
            ->where('subject_type', $order->getMorphClass())
            ->where('subject_id', $order->getKey())
            ->get()
            ->contains(fn (Activity $row) => array_key_exists('order_bundle_id', $row->attribute_changes?->get('attributes') ?? []));
        $this->assertTrue($logged);
    }

    public function test_attaching_an_order_already_in_this_bundle_again_is_a_quiet_success(): void
    {
        $customer = Customer::factory()->create();
        $bundle = $this->bundleOf($customer);
        $order = Order::factory()->create(['customer_id' => $customer->getKey()]);
        $attach = fn () => $this->withHeaders($this->manager())
            ->postJson("/api/v1/order-bundles/{$bundle->getKey()}/attach", ['order_ids' => [$order->getKey()]]);

        $attach()->assertOk();
        $retry = $attach();

        $retry->assertOk()->assertJsonCount(1, 'data.orders');
        $this->assertSame($bundle->getKey(), $order->fresh()->order_bundle_id);
        $entries = Activity::query()
            ->where('subject_type', $order->getMorphClass())
            ->where('subject_id', $order->getKey())
            ->get()
            ->filter(fn (Activity $row) => ($row->attribute_changes?->get('attributes')['order_bundle_id'] ?? null) === $bundle->getKey());
        $this->assertCount(1, $entries);
    }

    /** @return array<string, array{0: string, 1: string}> */
    public static function routes(): array
    {
        return [
            'attach' => ['POST', 'attach'],
            'detach' => ['DELETE', 'orders/{order}'],
            'destroy' => ['DELETE', ''],
        ];
    }

    #[DataProvider('routes')]
    public function test_the_routes_need_a_token(string $method, string $tail): void
    {
        $bundle = $this->bundleOf(Customer::factory()->create());
        $tail = str_replace('{order}', (string) $this->inBundle($bundle)->getKey(), $tail);

        $this->json($method, rtrim("/api/v1/order-bundles/{$bundle->getKey()}/{$tail}", '/'), ['order_ids' => [1]])
            ->assertUnauthorized();
    }

    #[DataProvider('routes')]
    public function test_the_routes_need_the_manage_permission(string $method, string $tail): void
    {
        $bundle = $this->bundleOf(Customer::factory()->create());
        $tail = str_replace('{order}', (string) $this->inBundle($bundle)->getKey(), $tail);

        $this->withHeaders($this->as([PermissionName::ViewOrders->value]))
            ->json($method, rtrim("/api/v1/order-bundles/{$bundle->getKey()}/{$tail}", '/'), ['order_ids' => [1]])
            ->assertForbidden();
    }
}
