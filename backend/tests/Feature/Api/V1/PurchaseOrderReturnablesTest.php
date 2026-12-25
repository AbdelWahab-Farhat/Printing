<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\DTOs\StockMovementData;
use App\Domain\Inventory\InventoryService;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Investor\Models\InvestorDeal;
use App\Domain\Investor\Models\InvestorDealSupply;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderAdditionalCost;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * What a purchase order may give back and at what price: the quantity still on its own cost
 * layers per warehouse, the item price, the share of the costs on the vendor's bill, and the
 * most money the returns may take back. PURCHASE-ORDER-RETURNS.md §3 and §4.
 *
 * Arrange - Act - Assert throughout.
 */
class PurchaseOrderReturnablesTest extends TestCase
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
        $this->app->get('auth')->forgetGuards();

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /** Raises, receives, pays and credits. @return array<string, string> */
    private function owner(): array
    {
        return $this->auth(
            PermissionName::ViewPurchaseOrders,
            PermissionName::ManagePurchaseOrders,
            PermissionName::ViewInventory,
            PermissionName::ManageInventory,
            PermissionName::RecordTreasuryOperations,
            PermissionName::ViewVendorPayments,
            PermissionName::RecordVendorPayments,
        );
    }

    private function cash(): TreasuryAccount
    {
        return TreasuryAccount::query()
            ->where('kind', AccountKind::Cash->value)
            ->where('is_default', true)
            ->firstOrFail();
    }

    /**
     * An order of one line, through the real endpoint.
     *
     * @param  list<array<string, mixed>>  $costs
     * @return array<string, mixed>
     */
    private function order(StockItem $shelf, array $costs = [], int $quantity = 100, int $total = 1000, ?string $currency = null): array
    {
        return $this->withHeaders($this->owner())->postJson('/api/v1/purchase-orders', array_filter([
            'vendor_id' => Vendor::factory()->create()->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'order_date' => now()->toDateString(),
            'currency' => $currency,
            'items' => [['stock_item_id' => $shelf->id, 'quantity_ordered' => $quantity, 'base_total_cost' => $total]],
            'additional_costs' => $costs,
        ], fn ($value) => $value !== null))->assertCreated()->json('data');
    }

    /**
     * @param  array<string, mixed>  $order
     * @param  list<array<string, mixed>>  $costs
     */
    private function receive(array $order, StockItem $shelf, int $quantity = 100, array $costs = [], ?string $rate = null): void
    {
        $this->withHeaders($this->owner())->postJson("/api/v1/purchase-orders/{$order['id']}/arrivals", array_filter([
            'items' => [['stock_item_id' => $shelf->id, 'quantity' => $quantity]],
            'additional_costs' => $costs,
            'arrival_rate' => $rate,
        ], fn ($value) => $value !== null))->assertCreated();
    }

    /** @param  array<string, mixed>  $order */
    private function returnables(array $order, ?array $headers = null): TestResponse
    {
        $headers ??= $this->auth(PermissionName::ReturnPurchaseOrders, PermissionName::ViewPurchaseOrders);

        return $this->withHeaders($headers)->getJson("/api/v1/purchase-orders/{$order['id']}/returnables");
    }

    public function test_the_spec_example_prices_a_bag_at_10_with_a_share_of_1(): void
    {
        // Arrange — 100 bags for 1,000; 100 on the vendor's bill; 200 out of a drawer
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, [
            ['name' => 'توصيل', 'amount' => 100],
            ['name' => 'شحن', 'amount' => 200, 'treasury_account_id' => $this->cash()->id],
        ]);
        $this->receive($order, $bags);

        // Act
        $response = $this->returnables($order);

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.currency', 'LYD')
            ->assertJsonPath('data.refund_cap', '1100.00')
            ->assertJsonCount(1, 'data.warehouses')
            ->assertJsonPath('data.warehouses.0.lines.0.stock_item_id', $bags->id)
            ->assertJsonPath('data.warehouses.0.lines.0.returnable_quantity', '100.000')
            ->assertJsonPath('data.warehouses.0.lines.0.unit_price', '10.00000000')
            ->assertJsonPath('data.unbilled_value', '0.00')
            ->assertJsonPath('data.warehouses.0.lines.0.unbilled_quantity', '0.000')
            ->assertJsonPath('data.warehouses.0.lines.0.unit_cost_share', '1.00000000')
            ->assertJsonPath('data.warehouses.0.lines.0.is_funded', false);
    }

    public function test_units_past_the_ordered_quantity_are_published_as_unbilled(): void
    {
        // Arrange — 100 ordered for 1,000, 120 arrived
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags, 120);

        // Act
        $response = $this->returnables($order);

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.unbilled_value', '200.00')
            ->assertJsonPath('data.warehouses.0.lines.0.unbilled_quantity', '20.000');
    }

    public function test_arrival_costs_on_the_vendor_bill_count_in_the_share(): void
    {
        // Arrange — 40 more on the vendor's bill typed on the receive screen, 60 from the drawer
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, [['name' => 'توصيل', 'amount' => 100]]);
        $this->receive($order, $bags, 100, [
            ['name' => 'تفريغ', 'amount' => 40],
            ['name' => 'رافعة', 'amount' => 60, 'treasury_account_id' => $this->cash()->id],
        ]);

        // Act
        $response = $this->returnables($order);

        // Assert — (100 + 40) / 100 received
        $response->assertOk()
            ->assertJsonPath('data.warehouses.0.lines.0.unit_cost_share', '1.40000000')
            ->assertJsonPath('data.refund_cap', '1140.00');
    }

    public function test_a_dinar_cost_on_a_dollar_order_is_not_in_the_share(): void
    {
        // Arrange — a dollar order with 100 dollars of cost on the bill and a dinar cost beside it
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, [['name' => 'توصيل', 'amount' => 100]], currency: 'USD');
        $this->receive($order, $bags, rate: '7');
        PurchaseOrderAdditionalCost::query()->forceCreate([
            'purchase_order_id' => $order['id'],
            'name' => 'جمارك',
            'amount' => '50.00',
            'currency' => 'LYD',
        ]);

        // Act
        $response = $this->returnables($order);

        // Assert — only the dollar cost, 100 / 100 received
        $response->assertOk()
            ->assertJsonPath('data.currency', 'USD')
            ->assertJsonPath('data.warehouses.0.lines.0.unit_cost_share', '1.00000000');
    }

    public function test_returnable_follows_the_layers_per_warehouse(): void
    {
        // Arrange — 30 used by an order, 40 moved to warehouse B
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);
        $a = PurchaseOrder::query()->findOrFail($order['id'])->warehouse_id;
        $b = Warehouse::factory()->create();
        $employeeId = (int) User::factory()->create()->id;
        $inventory = app(InventoryService::class);
        $inventory->recordMovement(StockMovementData::fulfillment([
            'stock_item_id' => $bags->id,
            'from_warehouse_id' => $a,
            'quantity' => '30',
        ], $employeeId));
        $inventory->recordMovement(StockMovementData::transfer([
            'stock_item_id' => $bags->id,
            'from_warehouse_id' => $a,
            'to_warehouse_id' => $b->id,
            'quantity' => '40',
        ], $employeeId));

        // Act
        $response = $this->returnables($order);

        // Assert — A keeps 30, B holds 40
        $response->assertOk()->assertJsonCount(2, 'data.warehouses');
        $byWarehouse = collect($response->json('data.warehouses'))->keyBy('id');
        $this->assertSame('30.000', $byWarehouse[$a]['lines'][0]['returnable_quantity']);
        $this->assertSame('40.000', $byWarehouse[$b->id]['lines'][0]['returnable_quantity']);
    }

    public function test_a_funded_line_is_flagged(): void
    {
        // Arrange
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);
        $supply = new InvestorDealSupply;
        $supply->investor_deal_id = InvestorDeal::factory()->open()->create()->getKey();
        $supply->source_type = AuditSubject::PurchaseOrder->value;
        $supply->source_id = $order['id'];
        $supply->stock_item_id = $bags->id;
        $supply->save();

        // Act
        $response = $this->returnables($order);

        // Assert
        $response->assertOk()->assertJsonPath('data.warehouses.0.lines.0.is_funded', true);
    }

    public function test_the_cap_subtracts_credits(): void
    {
        // Arrange — owed 1,000; the vendor gives 110 off
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);
        $this->withHeaders($this->owner())->postJson("/api/v1/vendors/{$this->vendorOf($order)}/payments", [
            'type' => 'credit',
            'amount' => '110',
            'purchase_order_id' => $order['id'],
        ])->assertCreated();

        // Act
        $response = $this->returnables($order);

        // Assert
        $response->assertOk()->assertJsonPath('data.refund_cap', '890.00');
    }

    public function test_an_order_not_yet_received_has_nothing_to_return(): void
    {
        // Arrange
        $order = $this->order(StockItem::factory()->create());

        // Act
        $response = $this->returnables($order);

        // Assert
        $response->assertOk()->assertJsonCount(0, 'data.warehouses');
    }

    public function test_without_the_permission_it_is_forbidden(): void
    {
        // Arrange
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);

        // Act
        $response = $this->returnables($order, $this->auth(PermissionName::ViewPurchaseOrders));

        // Assert
        $response->assertForbidden();
    }

    public function test_the_share_of_every_line_matches_what_the_allocation_wrote_on_it(): void
    {
        // Arrange — A: 100 x 10 = 1,000 and B: 50 x 10 = 500; 90 planned and 30 typed at receipt, both on the bill
        $a = StockItem::factory()->create();
        $b = StockItem::factory()->create();
        $order = $this->withHeaders($this->owner())->postJson('/api/v1/purchase-orders', [
            'vendor_id' => Vendor::factory()->create()->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'order_date' => now()->toDateString(),
            'items' => [
                ['stock_item_id' => $a->id, 'quantity_ordered' => 100, 'base_total_cost' => 1000],
                ['stock_item_id' => $b->id, 'quantity_ordered' => 50, 'base_total_cost' => 500],
            ],
            'additional_costs' => [['name' => 'توصيل', 'amount' => 90]],
        ])->assertCreated()->json('data');
        $this->withHeaders($this->owner())->postJson("/api/v1/purchase-orders/{$order['id']}/arrivals", [
            'items' => [
                ['stock_item_id' => $a->id, 'quantity' => 100],
                ['stock_item_id' => $b->id, 'quantity' => 50],
            ],
            'additional_costs' => [['name' => 'تفريغ', 'amount' => 30]],
        ])->assertCreated();

        // Act
        $lines = $this->returnables($order)->assertOk()->json('data.warehouses.0.lines');

        // Assert — per line, share x received equals the planned share plus the arrival share, within a cent
        $this->assertCount(2, $lines);

        foreach ($lines as $line) {
            $item = PurchaseOrder::query()->findOrFail($order['id'])->items()
                ->where('stock_item_id', $line['stock_item_id'])->firstOrFail();
            $written = bcadd((string) $item->allocated_additional_cost, (string) $item->arrival_additional_cost, 8);
            $fromShare = bcmul($line['unit_cost_share'], (string) $item->quantity_received, 8);

            $this->assertLessThanOrEqual(
                0.01,
                abs((float) bcsub($fromShare, $written, 8)),
                "line {$line['stock_item_id']}: share gives {$fromShare}, the allocation wrote {$written}",
            );
        }

        $this->assertSame('120.00', bcadd(
            (string) PurchaseOrder::query()->findOrFail($order['id'])->items()->sum('allocated_additional_cost'),
            (string) PurchaseOrder::query()->findOrFail($order['id'])->items()->sum('arrival_additional_cost'),
            2,
        ));
    }

    /** @param  array<string, mixed>  $order */
    private function vendorOf(array $order): int
    {
        return (int) PurchaseOrder::query()->findOrFail($order['id'])->vendor_id;
    }
}
