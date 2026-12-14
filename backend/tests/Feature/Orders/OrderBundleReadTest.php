<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Customer\Models\Customer;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * Reading bundles: the list, one bundle with its derived figures, the order's chip, notes and
 * the history.
 *
 * Arrange - Act - Assert throughout.
 */
class OrderBundleReadTest extends TestCase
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

    public function test_totals_skip_cancelled_orders_but_still_list_them(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();
        $this->orderIn($bundle, '100.00', '40.00');
        $this->orderIn($bundle, '50.00', '0.00', OrderStatus::Cancelled);
        $this->orderIn($bundle, '30.00', '30.00');

        // Act
        $response = $this->getJson(self::URL.'/'.$bundle->id, $this->reader());

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.code', 'G'.$bundle->id)
            ->assertJsonPath('data.totals.grand_total', '130.00')
            ->assertJsonPath('data.totals.paid_amount', '70.00')
            ->assertJsonPath('data.totals.remaining_amount', '60.00')
            ->assertJsonPath('data.orders_count', 3)
            ->assertJsonPath('data.status_counts.cancelled', 1)
            ->assertJsonPath('data.status_counts.new', 2)
            ->assertJsonCount(3, 'data.orders');
    }

    public function test_a_rejected_request_adds_nothing_to_the_totals(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();
        $this->orderIn($bundle, '100.00', '40.00');
        $this->orderIn($bundle, '70.00', '0.00', OrderStatus::RequestRejected);

        // Act
        $response = $this->getJson(self::URL.'/'.$bundle->id, $this->reader());

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.totals.grand_total', '100.00')
            ->assertJsonPath('data.totals.remaining_amount', '60.00')
            ->assertJsonPath('data.orders_count', 2)
            ->assertJsonPath('data.status_counts.request_rejected', 1);
    }

    public function test_a_deleted_order_is_not_counted_anywhere(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();
        $kept = $this->orderIn($bundle, '100.00', '0.00');
        $this->orderIn($bundle, '50.00', '0.00')->delete();

        // Act
        $show = $this->getJson(self::URL.'/'.$bundle->id, $this->reader());
        $list = $this->getJson(self::URL, $this->reader());
        $chip = $this->getJson('/api/v1/orders/'.$kept->id, $this->reader());

        // Assert
        $show->assertOk()
            ->assertJsonPath('data.orders_count', 1)
            ->assertJsonPath('data.status_counts.new', 1)
            ->assertJsonPath('data.totals.grand_total', '100.00')
            ->assertJsonCount(1, 'data.orders');
        $list->assertOk()->assertJsonPath('data.0.orders_count', 1)->assertJsonPath('data.0.totals.grand_total', '100.00');
        $chip->assertOk()->assertJsonPath('data.bundle.orders_count', 1);
    }

    public function test_an_empty_bundle_sends_status_counts_as_an_object(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();

        // Act
        $show = $this->get(self::URL.'/'.$bundle->id, $this->reader() + ['Accept' => 'application/json']);
        $list = $this->get(self::URL, $this->reader() + ['Accept' => 'application/json']);

        // Assert
        $this->assertStringContainsString('"status_counts":{}', $show->getContent());
        $this->assertStringContainsString('"status_counts":{}', $list->getContent());
    }

    public function test_a_customer_filter_that_is_not_a_number_is_ignored(): void
    {
        // Arrange
        OrderBundle::factory()->count(2)->create();

        // Act
        $response = $this->getJson(self::URL.'?customer_id=abc', $this->reader());

        // Assert
        $response->assertOk()->assertJsonCount(2, 'data');
    }

    public function test_an_overpaid_order_does_not_hide_another_orders_debt(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();
        $this->orderIn($bundle, '100.00', '120.00');
        $this->orderIn($bundle, '50.00', '0.00');

        // Act
        $response = $this->getJson(self::URL.'/'.$bundle->id, $this->reader());

        // Assert
        $response->assertOk()->assertJsonPath('data.totals.remaining_amount', '50.00');
    }

    public function test_the_list_searches_by_code_and_customer_phone(): void
    {
        // Arrange
        $first = OrderBundle::factory()->create([
            'customer_id' => Customer::factory()->create(['phone' => '0911111111', 'name' => 'Alpha Shop']),
        ]);
        $second = OrderBundle::factory()->create([
            'customer_id' => Customer::factory()->create(['phone' => '0922222222', 'name' => 'Beta Shop']),
        ]);

        // Act / Assert
        $this->getJson(self::URL.'?search='.$second->code, $this->reader())
            ->assertOk()->assertJsonPath('data.0.id', $second->id)->assertJsonCount(1, 'data');
        $this->getJson(self::URL.'?search=0911', $this->reader())
            ->assertOk()->assertJsonPath('data.0.id', $first->id)->assertJsonCount(1, 'data');
        $this->getJson(self::URL.'?search=beta', $this->reader())
            ->assertOk()->assertJsonPath('data.0.id', $second->id)->assertJsonCount(1, 'data');
    }

    public function test_the_list_filters_open_bundles(): void
    {
        // Arrange
        $open = OrderBundle::factory()->create();
        $this->orderIn($open, '10.00', '0.00', OrderStatus::Delivered);
        $this->orderIn($open, '10.00', '0.00', OrderStatus::Printing);
        $closed = OrderBundle::factory()->create();
        $this->orderIn($closed, '10.00', '10.00', OrderStatus::Delivered);
        $this->orderIn($closed, '10.00', '0.00', OrderStatus::Cancelled);

        // Act
        $response = $this->getJson(self::URL.'?has_open_orders=1', $this->reader());

        // Assert
        $response->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $open->id);
    }

    public function test_the_list_is_paginated_and_clamps_per_page(): void
    {
        // Arrange
        OrderBundle::factory()->count(3)->create();

        // Act / Assert
        $this->getJson(self::URL.'?per_page=1000', $this->reader())
            ->assertOk()->assertJsonPath('meta.per_page', 100)->assertJsonCount(3, 'data');
        $this->getJson(self::URL.'?per_page=2', $this->reader())
            ->assertOk()->assertJsonCount(2, 'data')->assertJsonPath('meta.total', 3);
    }

    public function test_the_list_is_newest_first_and_carries_figures_without_orders(): void
    {
        // Arrange
        $older = OrderBundle::factory()->create();
        $newer = OrderBundle::factory()->create();
        $this->orderIn($newer, '40.00', '10.00');

        // Act
        $response = $this->getJson(self::URL, $this->reader());

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.0.id', $newer->id)
            ->assertJsonPath('data.1.id', $older->id)
            ->assertJsonPath('data.0.orders_count', 1)
            ->assertJsonPath('data.0.totals.remaining_amount', '30.00')
            ->assertJsonPath('data.0.customer.id', $newer->customer_id)
            ->assertJsonMissingPath('data.0.orders');
    }

    public function test_an_empty_list(): void
    {
        // Act
        $response = $this->getJson(self::URL, $this->reader());

        // Assert
        $response->assertOk()->assertJsonCount(0, 'data')->assertJsonPath('meta.total', 0);
    }

    public function test_an_order_in_a_bundle_shows_its_chip(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();
        $inside = $this->orderIn($bundle, '10.00', '0.00');
        $this->orderIn($bundle, '10.00', '0.00');
        $alone = Order::factory()->create();

        // Act / Assert
        $this->getJson('/api/v1/orders/'.$inside->id, $this->reader())
            ->assertOk()
            ->assertJsonPath('data.bundle.id', $bundle->id)
            ->assertJsonPath('data.bundle.code', $bundle->code)
            ->assertJsonPath('data.bundle.orders_count', 2);
        $this->getJson('/api/v1/orders/'.$alone->id, $this->reader())
            ->assertOk()->assertJsonPath('data.bundle', null);
        $this->getJson('/api/v1/orders', $this->reader())
            ->assertOk()->assertJsonFragment(['code' => $bundle->code]);
    }

    public function test_the_orders_list_filters_by_bundle(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();
        $inside = $this->orderIn($bundle, '10.00', '0.00');
        Order::factory()->create();

        // Act
        $response = $this->getJson('/api/v1/orders?bundle_id='.$bundle->id, $this->reader());

        // Assert
        $response->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $inside->id);
    }

    public function test_the_list_does_not_grow_queries_with_rows(): void
    {
        // Arrange
        $this->freezeTime();
        $headers = $this->reader();
        $count = function () use ($headers): int {
            DB::flushQueryLog();
            DB::enableQueryLog();
            $this->getJson(self::URL, $headers)->assertOk();

            return count(DB::getQueryLog());
        };

        foreach (range(1, 2) as $_) {
            $this->orderIn(OrderBundle::factory()->create(), '10.00', '0.00');
        }
        $count(); // warms the permission cache, which a first request pays for once
        $few = $count();

        foreach (range(1, 4) as $_) {
            $bundle = OrderBundle::factory()->create();
            $this->orderIn($bundle, '10.00', '0.00');
            $this->orderIn($bundle, '10.00', '5.00');
        }

        // Act
        $many = $count();

        // Assert
        $this->assertSame($few, $many);
    }

    public function test_one_bundle_does_not_grow_queries_with_its_orders(): void
    {
        // Arrange
        $this->freezeTime();
        $headers = $this->reader();
        $bundle = OrderBundle::factory()->create();
        $count = function () use ($headers, $bundle): int {
            DB::flushQueryLog();
            DB::enableQueryLog();
            $this->getJson(self::URL.'/'.$bundle->id, $headers)->assertOk();

            return count(DB::getQueryLog());
        };
        $this->orderIn($bundle, '10.00', '0.00');
        $count(); // warms the permission cache, which a first request pays for once
        $few = $count();
        foreach (range(1, 4) as $_) {
            $this->orderIn($bundle, '10.00', '0.00');
        }

        // Act
        $many = $count();

        // Assert
        $this->assertSame($few, $many);
    }

    public function test_notes_can_be_edited(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();
        $manager = $this->as([PermissionName::ViewOrders, PermissionName::ManageOrders]);

        // Act
        $response = $this->patchJson(self::URL.'/'.$bundle->id, ['notes' => 'Ship together'], $manager);

        // Assert
        $response->assertOk()->assertJsonPath('data.notes', 'Ship together');
        $this->assertSame('Ship together', $bundle->fresh()->notes);
        $this->patchJson(self::URL.'/'.$bundle->id, ['notes' => str_repeat('a', 2001)], $manager)
            ->assertUnprocessable();
        $this->patchJson(self::URL.'/'.$bundle->id, ['notes' => 'x'], $this->reader())->assertForbidden();
    }

    public function test_logs_need_logs_view(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();

        // Act / Assert
        $this->getJson(self::URL.'/'.$bundle->id.'/logs', $this->reader())->assertForbidden();
        $this->getJson(self::URL.'/'.$bundle->id.'/logs', $this->as([PermissionName::ViewActivityLogs]))
            ->assertOk();
    }

    public function test_reading_needs_orders_view(): void
    {
        // Arrange
        $bundle = OrderBundle::factory()->create();
        $nobody = $this->as([]);

        // Act / Assert
        $this->getJson(self::URL, $nobody)->assertForbidden();
        $this->getJson(self::URL.'/'.$bundle->id, $nobody)->assertForbidden();
    }
}
