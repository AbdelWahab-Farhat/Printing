<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Order\Enums\OrderBundleState;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use App\Domain\Order\Support\OrderBundleReadiness;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Testing\TestResponse;
use PHPUnit\Framework\Attributes\DataProvider;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * How ready a bundle is: the rule itself, and the one answer the API gives on every screen.
 */
class OrderBundleReadinessTest extends TestCase
{
    use RefreshDatabase;

    private const URL = '/api/v1/order-bundles';

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    /**
     * @param  list<PermissionName>  $permissions
     * @return array<string, string>
     */
    private function as(array $permissions): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, $permissions));

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /** @return array<string, string> */
    private function reader(): array
    {
        return $this->as([PermissionName::ViewOrders]);
    }

    private function orderIn(OrderBundle $bundle, string $total, string $paid, OrderStatus $status = OrderStatus::New): Order
    {
        return Order::factory()->create([
            'customer_id' => $bundle->customer_id,
            'order_bundle_id' => $bundle->id,
            'grand_total' => $total,
            'paid_amount' => $paid,
            'status' => $status,
        ]);
    }

    // ───────────────────────────────────── the rule ─────────────────────────────────────────

    #[DataProvider('states')]
    public function test_the_counts_give_the_state(int $orders, int $active, int $ready, int $delivered, OrderBundleState $expected): void
    {
        $this->assertSame($expected, OrderBundleReadiness::fromCounts($orders, $active, $ready, $delivered)->state);
    }

    /** @return array<string, array{int, int, int, int, OrderBundleState}> */
    public static function states(): array
    {
        return [
            'no orders' => [0, 0, 0, 0, OrderBundleState::Empty],
            'all cancelled' => [2, 0, 0, 0, OrderBundleState::AllCancelled],
            'none ready' => [3, 3, 0, 0, OrderBundleState::NotReady],
            'some ready' => [3, 3, 2, 0, OrderBundleState::PartiallyReady],
            'some delivered, one still in production' => [3, 3, 2, 2, OrderBundleState::PartiallyReady],
            'all ready' => [3, 3, 3, 0, OrderBundleState::Ready],
            'all ready, some delivered' => [3, 3, 3, 2, OrderBundleState::Ready],
            'all delivered' => [3, 3, 3, 3, OrderBundleState::Delivered],
            'delivered beside a cancelled one' => [3, 2, 2, 2, OrderBundleState::Delivered],
        ];
    }

    public function test_every_status_answers_the_three_questions(): void
    {
        $this->assertEqualsCanonicalizing(
            ['cancelled', 'request_rejected'],
            OrderStatus::valuesWhere(fn (OrderStatus $s) => ! $s->countsInBundle()),
        );
        $this->assertEqualsCanonicalizing(
            ['ready', 'office_pickup', 'out_for_delivery', 'returned_courier', 'returned_carrier',
                'returned_office', 'resend', 'delivered', 'settled'],
            OrderStatus::valuesWhere(fn (OrderStatus $s) => $s->hasFinishedProduction()),
        );
        $this->assertEqualsCanonicalizing(
            ['delivered', 'settled'],
            OrderStatus::valuesWhere(fn (OrderStatus $s) => $s->isHandedOver()),
        );
    }

    public function test_it_is_read_from_orders(): void
    {
        $orders = array_map(
            fn (OrderStatus $status) => (new Order)->forceFill(['status' => $status]),
            [OrderStatus::Ready, OrderStatus::ReturnedCarrier, OrderStatus::Manufacturing, OrderStatus::Cancelled],
        );

        $this->assertSame(
            ['state' => 'partially_ready', 'ready_count' => 2, 'active_count' => 3, 'delivered_count' => 0],
            OrderBundleReadiness::of($orders)->toArray(),
        );
    }

    // ───────────────────────────────────── the API ──────────────────────────────────────────

    /** @return array<string, string> */
    private function manager(): array
    {
        return $this->as([PermissionName::ViewOrders, PermissionName::ManageOrders]);
    }

    private function readinessOf(OrderBundle $bundle): TestResponse
    {
        return $this->getJson(self::URL.'/'.$bundle->id, $this->reader())->assertOk();
    }

    public function test_a_bundle_and_its_orders_say_the_same_readiness(): void
    {
        $bundle = OrderBundle::factory()->create();
        $order = $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Ready);
        $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Printing);
        $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Cancelled);
        $expected = ['state' => 'partially_ready', 'ready_count' => 1, 'active_count' => 2, 'delivered_count' => 0];
        $reader = $this->reader();

        $this->getJson('/api/v1/order-bundles', $reader)->assertJsonPath('data.0.readiness', $expected);
        $this->getJson('/api/v1/order-bundles/'.$bundle->id, $reader)
            ->assertJsonPath('data.readiness', $expected)
            ->assertJsonPath('data.orders.0.bundle.readiness', $expected)
            ->assertJsonPath('data.orders_count', 3);
        $this->getJson('/api/v1/orders/'.$order->id, $reader)->assertJsonPath('data.bundle.readiness', $expected);
        $this->getJson('/api/v1/orders?bundle_id='.$bundle->id, $reader)->assertJsonPath('data.0.bundle.readiness', $expected);
    }

    public function test_it_follows_an_order_out_of_the_bundle(): void
    {
        $bundle = OrderBundle::factory()->create();
        $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Ready);
        $printing = $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Printing);

        $this->deleteJson('/api/v1/order-bundles/'.$bundle->id.'/orders/'.$printing->id, [], $this->manager())
            ->assertOk()->assertJsonPath('data.readiness.state', 'ready');
    }

    public function test_attaching_an_unready_order_makes_a_ready_bundle_partial(): void
    {
        $bundle = OrderBundle::factory()->create();
        $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Ready);
        $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Ready);
        $printing = Order::factory()->status(OrderStatus::Printing)->create(['customer_id' => $bundle->customer_id]);
        $this->readinessOf($bundle)->assertJsonPath('data.readiness.state', 'ready');

        $this->postJson(self::URL.'/'.$bundle->id.'/attach', ['order_ids' => [$printing->id]], $this->manager())
            ->assertOk();

        $this->readinessOf($bundle)
            ->assertJsonPath('data.readiness.state', 'partially_ready')
            ->assertJsonPath('data.readiness.active_count', 3);
    }

    public function test_a_deleted_order_is_not_counted(): void
    {
        $bundle = OrderBundle::factory()->create();
        $kept = $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Ready);
        $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Printing)->delete();

        $this->readinessOf($bundle)
            ->assertJsonPath('data.readiness.state', 'ready')
            ->assertJsonPath('data.readiness.active_count', 1);
        $this->getJson('/api/v1/orders/'.$kept->id, $this->reader())
            ->assertJsonPath('data.bundle.readiness.active_count', 1);
    }

    public function test_undoing_an_order_takes_readiness_back(): void
    {
        $bundle = OrderBundle::factory()->create();
        $order = $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Printing);
        $foreman = $this->as([
            PermissionName::ViewOrders, PermissionName::ManageOrders,
            PermissionName::MoveOrderToReady, PermissionName::UndoOrderStatus,
        ]);
        $this->postJson('/api/v1/orders/'.$order->id.'/status', [
            'status' => OrderStatus::Ready->value,
            'fields' => ['warehouse_id' => Warehouse::factory()->create()->id],
        ], $foreman)->assertOk();
        $this->readinessOf($bundle)->assertJsonPath('data.readiness.state', 'ready');

        $this->postJson('/api/v1/orders/'.$order->id.'/undo-status', [
            'reason' => 'خطأ في الضغط',
            'from_status' => OrderStatus::Ready->value,
            'answers' => [],
        ], $foreman)->assertOk()->assertJsonPath('data.bundle.readiness.state', 'not_ready');

        $this->readinessOf($bundle)->assertJsonPath('data.readiness.state', 'not_ready');
    }

    public function test_a_cancelled_order_does_not_hold_a_delivered_bundle_back(): void
    {
        $bundle = OrderBundle::factory()->create();
        $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Delivered);
        $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Cancelled);

        $this->readinessOf($bundle)
            ->assertJsonPath('data.readiness.state', 'delivered')
            ->assertJsonPath('data.readiness.active_count', 1);
    }

    public function test_an_empty_bundle_is_neither_ready_nor_delivered(): void
    {
        $this->readinessOf(OrderBundle::factory()->create())->assertJsonPath('data.readiness.state', 'empty');
    }

    public function test_the_orders_list_does_not_grow_queries_with_bundles(): void
    {
        $this->freezeTime();
        $headers = $this->reader();
        $count = function () use ($headers): int {
            DB::flushQueryLog();
            DB::enableQueryLog();
            $this->getJson('/api/v1/orders', $headers)->assertOk();

            return count(DB::getQueryLog());
        };

        $this->orderIn(OrderBundle::factory()->create(), '10.00', '0.00');
        $count(); // warms the permission cache, which a first request pays for once
        $few = $count();

        foreach (range(1, 4) as $_) {
            $bundle = OrderBundle::factory()->create();
            $this->orderIn($bundle, '10.00', '0.00', OrderStatus::Ready);
            $this->orderIn($bundle, '10.00', '0.00');
        }

        $this->assertSame($few, $count());
    }
}
