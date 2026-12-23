<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * The bundles list filtered by how ready a bundle is.
 */
class OrderBundleListStateTest extends TestCase
{
    use RefreshDatabase;

    /** @var array<string, string> */
    private array $headers;

    private string $notReady;

    private string $partial;

    private string $ready;

    private string $done;

    private string $cancelled;

    private string $empty;

    protected function setUp(): void
    {
        parent::setUp();

        Permission::findOrCreate(PermissionName::ViewOrders->value, 'web');
        $user = User::factory()->create();
        $user->givePermissionTo(PermissionName::ViewOrders->value);
        $this->headers = ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];

        $this->notReady = $this->bundleOf(OrderStatus::Printing);
        $this->partial = $this->bundleOf(OrderStatus::Delivered, OrderStatus::Manufacturing);
        $this->ready = $this->bundleOf(OrderStatus::Ready, OrderStatus::Delivered);
        $this->done = $this->bundleOf(OrderStatus::Settled, OrderStatus::Cancelled);
        $this->cancelled = $this->bundleOf(OrderStatus::Cancelled, OrderStatus::RequestRejected);
        $this->empty = $this->bundleOf();
    }

    private function bundleOf(OrderStatus ...$statuses): string
    {
        $bundle = OrderBundle::factory()->create();
        foreach ($statuses as $status) {
            Order::factory()->status($status)->create([
                'customer_id' => $bundle->customer_id,
                'order_bundle_id' => $bundle->id,
            ]);
        }

        return $bundle->code;
    }

    /** @return list<string> */
    private function codes(string $query): array
    {
        return $this->getJson('/api/v1/order-bundles'.$query, $this->headers)->assertOk()->json('data.*.code');
    }

    public function test_open_holds_every_bundle_with_an_order_still_to_deliver(): void
    {
        $this->assertEqualsCanonicalizing([$this->notReady, $this->partial, $this->ready], $this->codes('?state=open'));
    }

    public function test_not_ready_and_ready_make_up_open(): void
    {
        $this->assertEqualsCanonicalizing([$this->notReady, $this->partial], $this->codes('?state=not_ready'));
        $this->assertEqualsCanonicalizing([$this->ready], $this->codes('?state=ready'));
    }

    public function test_no_state_or_an_unknown_one_restricts_nothing(): void
    {
        $all = [$this->notReady, $this->partial, $this->ready, $this->done, $this->cancelled, $this->empty];

        $this->assertEqualsCanonicalizing($all, $this->codes(''));
        $this->assertEqualsCanonicalizing($all, $this->codes('?state=nonsense'));
        $this->assertEqualsCanonicalizing($all, $this->codes('?state[]=open'));
    }

    public function test_open_is_what_older_apps_ask_for_as_has_open_orders(): void
    {
        $this->assertEqualsCanonicalizing(
            [$this->notReady, $this->partial, $this->ready],
            $this->codes('?has_open_orders=1'),
        );
    }

    public function test_a_deleted_order_holds_no_bundle_back(): void
    {
        $bundle = OrderBundle::query()->where('code', $this->notReady)->firstOrFail();
        $bundle->orders()->firstOrFail()->delete();

        $this->assertNotContains($this->notReady, $this->codes('?state=not_ready'));
        $this->assertNotContains($this->notReady, $this->codes('?state=open'));
    }
}
