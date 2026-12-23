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
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * One search box over the bundles: the bundle's number, an order in it, or its customer.
 */
class OrderBundleSearchTest extends TestCase
{
    use RefreshDatabase;

    /** @var array<string, string> */
    private array $headers;

    private int $phones = 100000;

    protected function setUp(): void
    {
        parent::setUp();

        Permission::findOrCreate(PermissionName::ViewOrders->value, 'web');
        $user = User::factory()->create();
        $user->givePermissionTo(PermissionName::ViewOrders->value);
        $this->headers = ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /** @param  array<string, mixed>  $customer */
    private function bundle(array $customer = []): OrderBundle
    {
        return OrderBundle::factory()->create([
            'customer_id' => Customer::factory()->create(['name' => 'Someone Else', 'phone' => '0929'.(++$this->phones), ...$customer]),
        ]);
    }

    /** @param  array<string, mixed>  $attributes */
    private function orderIn(OrderBundle $bundle, array $attributes = []): Order
    {
        return Order::factory()->create([
            'customer_id' => $bundle->customer_id,
            'order_bundle_id' => $bundle->id,
            ...$attributes,
        ]);
    }

    /** @return list<string> */
    private function search(string $term, string $state = ''): array
    {
        $query = http_build_query(array_filter(['search' => $term, 'state' => $state]));

        return $this->getJson('/api/v1/order-bundles?'.$query, $this->headers)->assertOk()->json('data.*.code');
    }

    public function test_a_number_finds_the_bundle_and_the_bundle_holding_that_order(): void
    {
        $named = $this->bundle();
        $holder = $this->bundle();
        $this->bundle();
        $number = substr($named->code, 1);
        $this->orderIn($holder, ['code' => $number]);

        $this->assertSame([$holder->code, $named->code], $this->search($number));
    }

    public function test_a_number_is_exact(): void
    {
        $bundle = $this->bundle();
        $this->orderIn($bundle, ['code' => '187900']);

        $this->assertSame([], $this->search('18790'));
        $this->assertSame([$bundle->code], $this->search('187900'));
    }

    public function test_arabic_digits_find_the_same_bundle(): void
    {
        $bundle = $this->bundle();
        $this->orderIn($bundle, ['code' => '187900']);

        $this->assertSame([$bundle->code], $this->search('١٨٧٩٠٠'));
    }

    public function test_the_code_ignores_case_and_spaces(): void
    {
        $bundle = $this->bundle();
        $this->bundle();

        $this->assertSame([$bundle->code], $this->search($bundle->code));
        $this->assertSame([$bundle->code], $this->search(strtolower($bundle->code)));
        $this->assertSame([$bundle->code], $this->search('g '.$bundle->id));
        $this->assertSame([$bundle->code], $this->search(' '.$bundle->code.' '));
    }

    public function test_a_customer_code_finds_all_their_bundles(): void
    {
        $first = $this->bundle(['code' => 'A991']);
        $second = OrderBundle::factory()->create(['customer_id' => $first->customer_id]);
        $this->bundle();

        $this->assertSame([$second->code, $first->code], $this->search('a991'));
    }

    public function test_a_phone_prefix_and_part_of_a_name_find_their_bundles(): void
    {
        $bundle = $this->bundle(['name' => 'Eyad Fhima', 'phone' => '0911111111']);
        $this->bundle();

        $this->assertSame([$bundle->code], $this->search('0911'));
        $this->assertSame([$bundle->code], $this->search('fhi'));
        $this->assertSame([$bundle->code], $this->search('eyad   fhima'));
    }

    public function test_a_name_with_a_wildcard_is_taken_literally(): void
    {
        $this->bundle();

        $this->assertSame([], $this->search('%'));
        $this->assertSame([], $this->search('Some_ne'));
    }

    public function test_two_matching_orders_do_not_repeat_the_bundle(): void
    {
        $bundle = $this->bundle(['name' => 'Eyad Fhima']);
        $this->orderIn($bundle);
        $this->orderIn($bundle);
        $this->orderIn($bundle);

        $this->assertSame([$bundle->code], $this->search('eyad'));
    }

    public function test_a_deleted_order_does_not_find_its_bundle(): void
    {
        $bundle = $this->bundle();
        $this->orderIn($bundle, ['code' => '187900'])->delete();

        $this->assertSame([], $this->search('187900'));
    }

    public function test_search_and_state_combine(): void
    {
        $bundle = $this->bundle();
        $this->orderIn($bundle, ['code' => '187900', 'status' => OrderStatus::Settled]);

        $this->assertSame([], $this->search('187900', 'open'));
        $this->assertSame([$bundle->code], $this->search('187900'));
    }
}
