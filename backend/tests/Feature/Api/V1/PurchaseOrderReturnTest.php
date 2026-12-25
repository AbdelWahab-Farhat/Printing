<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\DTOs\StockMovementData;
use App\Domain\Inventory\InventoryService;
use App\Domain\Inventory\Models\StockBatch;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Investor\Models\InvestorDeal;
use App\Domain\Investor\Models\InvestorDealSupply;
use App\Domain\PurchaseOrder\Enums\VendorPaymentType;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\VendorPayment;
use App\Domain\PurchaseOrder\Queries\VendorPaymentSummary;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Enums\Currency;
use App\Domain\Treasury\Enums\MovementKind;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Treasury\Models\TreasurySetting;
use App\Domain\Treasury\TreasuryService;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * Returning received goods to the vendor. This part pins the schema: the two new
 * `vendor_payments` shapes, the types' behaviour and the permission row.
 */
class PurchaseOrderReturnTest extends TestCase
{
    use RefreshDatabase;

    /**
     * @param  array<string, mixed>  $overrides
     * @return array<string, mixed>
     */
    private function row(Vendor $vendor, array $overrides): array
    {
        return array_merge([
            'vendor_id' => $vendor->id,
            'amount' => '10.00',
            'currency' => 'LYD',
            'paid_at' => now(),
            'created_at' => now(),
            'updated_at' => now(),
        ], $overrides);
    }

    private function insertReturnRow(Vendor $vendor, PurchaseOrder $order, ?int $accountId): void
    {
        $returnId = DB::table('purchase_order_returns')->insertGetId([
            'purchase_order_id' => $order->id,
            'warehouse_id' => $order->warehouse_id,
            'currency' => 'LYD',
            'refund_mode' => 'item_price',
            'refund_amount' => '10.00',
            'stock_value' => '10.00',
            'lost_value' => '0.00',
            'reason' => 'damaged',
            'returned_at' => now(),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        DB::table('vendor_payments')->insert($this->row($vendor, [
            'purchase_order_id' => $order->id,
            'type' => 'return',
            'purchase_order_return_id' => $returnId,
            'treasury_account_id' => $accountId,
        ]));
    }

    public function test_vendor_payment_shape_accepts_a_return_row_and_rejects_one_with_a_drawer(): void
    {
        $vendor = Vendor::factory()->create();
        $order = PurchaseOrder::factory()->create(['vendor_id' => $vendor->id]);
        $account = TreasuryAccount::factory()->create();

        $this->insertReturnRow($vendor, $order, null);
        $this->assertSame(1, DB::table('vendor_payments')->where('type', 'return')->count());

        $this->expectException(QueryException::class);
        $this->insertReturnRow($vendor, $order, $account->id);
    }

    public function test_vendor_payment_shape_rejects_a_refund_without_an_order(): void
    {
        $vendor = Vendor::factory()->create();
        $account = TreasuryAccount::factory()->create();

        $this->expectException(QueryException::class);

        DB::table('vendor_payments')->insert($this->row($vendor, [
            'type' => 'refund',
            'method' => 'cash',
            'treasury_account_id' => $account->id,
            'purchase_order_id' => null,
        ]));
    }

    public function test_a_return_has_only_one_return_row(): void
    {
        $vendor = Vendor::factory()->create();
        $order = PurchaseOrder::factory()->create(['vendor_id' => $vendor->id]);
        $this->insertReturnRow($vendor, $order, null);
        $returnId = (int) DB::table('purchase_order_returns')->value('id');

        $this->expectException(QueryException::class);

        DB::table('vendor_payments')->insert($this->row($vendor, [
            'purchase_order_id' => $order->id,
            'type' => 'return',
            'purchase_order_return_id' => $returnId,
        ]));
    }

    public function test_vendor_payment_shape_accepts_a_refund_with_a_drawer_and_an_order(): void
    {
        $vendor = Vendor::factory()->create();
        $order = PurchaseOrder::factory()->create(['vendor_id' => $vendor->id]);
        $account = TreasuryAccount::factory()->create();

        DB::table('vendor_payments')->insert($this->row($vendor, [
            'type' => 'refund',
            'method' => 'cash',
            'treasury_account_id' => $account->id,
            'purchase_order_id' => $order->id,
        ]));

        $this->assertSame(1, DB::table('vendor_payments')->where('type', 'refund')->count());
    }

    public function test_return_rows_are_not_reversible_by_hand(): void
    {
        $payment = VendorPayment::factory()->create(['type' => VendorPaymentType::OpeningDebt]);
        $this->assertTrue($payment->isReversible());

        $payment->type = VendorPaymentType::Return;

        $this->assertTrue(VendorPaymentType::Return->isWrittenBySystem());
        $this->assertFalse($payment->isReversible());
    }

    public function test_refund_moves_money_and_raises_what_is_owed(): void
    {
        $this->assertTrue(VendorPaymentType::Refund->movesMoney());
        $this->assertTrue(VendorPaymentType::Payment->movesMoney());
        $this->assertFalse(VendorPaymentType::Return->movesMoney());
        $this->assertSame(-1, VendorPaymentType::Return->owedSign());
        $this->assertSame(1, VendorPaymentType::Refund->owedSign());
    }

    public function test_new_kinds_are_allowed_in_dollars(): void
    {
        $this->assertTrue(in_array(MovementKind::VendorRefund, Currency::dollarMovementKinds(), true));
        $this->assertTrue(in_array(MovementKind::VendorReturn, Currency::dollarMovementKinds(), true));
    }

    public function test_the_return_permission_row_exists_after_migration(): void
    {
        $this->assertSame('purchase_orders.return', PermissionName::ReturnPurchaseOrders->value);
        $this->assertTrue(Permission::query()->where('name', 'purchase_orders.return')->exists());
    }

    // ---------------------------------------------------------------------------------------
    // Creating a return — PURCHASE-ORDER-RETURNS.md §3–§7, worked example in §4.
    // ---------------------------------------------------------------------------------------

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

    /** @return array<string, string> */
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
            PermissionName::ReturnPurchaseOrders,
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
     * 100 bags for 1,000 with 100 on the vendor's bill and 200 out of a drawer: a bag costs 13 on
     * the shelf, 10 on the item price, 11 with its share of the bill.
     *
     * @param  list<array<string, mixed>>|null  $costs
     * @return array<string, mixed>
     */
    private function order(StockItem $shelf, ?array $costs = null, int $quantity = 100, int $total = 1000, ?string $currency = null): array
    {
        $costs ??= [
            ['name' => 'توصيل', 'amount' => 100],
            ['name' => 'شحن', 'amount' => 200, 'treasury_account_id' => $this->cash()->id],
        ];

        return $this->withHeaders($this->owner())->postJson('/api/v1/purchase-orders', array_filter([
            'vendor_id' => Vendor::factory()->create()->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'order_date' => now()->toDateString(),
            'currency' => $currency,
            'items' => [['stock_item_id' => $shelf->id, 'quantity_ordered' => $quantity, 'base_total_cost' => $total]],
            'additional_costs' => $costs,
        ], fn ($value) => $value !== null))->assertCreated()->json('data');
    }

    /** @param  array<string, mixed>  $order */
    private function receive(array $order, StockItem $shelf, int $quantity = 100, ?string $rate = null): void
    {
        $this->withHeaders($this->owner())->postJson("/api/v1/purchase-orders/{$order['id']}/arrivals", array_filter([
            'items' => [['stock_item_id' => $shelf->id, 'quantity' => $quantity]],
            'arrival_rate' => $rate,
        ], fn ($value) => $value !== null))->assertCreated();
    }

    /** A received order of 100 bags, ready to be handed back. @return array<string, mixed> */
    private function received(?StockItem $bags = null): array
    {
        $bags ??= StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);

        return $order;
    }

    private function lineOf(array $order): int
    {
        return (int) PurchaseOrder::query()->findOrFail($order['id'])->items()->value('id');
    }

    private function warehouseOf(array $order): int
    {
        return (int) PurchaseOrder::query()->findOrFail($order['id'])->warehouse_id;
    }

    /**
     * @param  array<string, mixed>  $order
     * @param  array<string, mixed>  $overrides
     */
    private function giveBack(array $order, string $quantity = '20', array $overrides = [], ?array $headers = null): TestResponse
    {
        return $this->withHeaders($headers ?? $this->owner())->postJson("/api/v1/purchase-orders/{$order['id']}/returns", array_merge([
            'warehouse_id' => $this->warehouseOf($order),
            'lines' => [['purchase_order_item_id' => $this->lineOf($order), 'quantity' => $quantity]],
            'refund_mode' => 'item_price',
            'reason' => 'Wrong print colour',
            'returned_at' => now()->toDateString(),
        ], $overrides));
    }

    private function onShelf(StockItem $item): string
    {
        return bcadd((string) StockBatch::query()->where('stock_item_id', $item->id)->sum('quantity_remaining'), '0', 3);
    }

    /** What the vendor payable says is owed against what the summary says — they must agree. */
    private function assertPayableMirrorsSummary(array $order, Currency $currency = Currency::Lyd): string
    {
        $vendorId = (int) PurchaseOrder::query()->findOrFail($order['id'])->vendor_id;
        $account = TreasuryAccount::query()->where('vendor_id', $vendorId)->where('currency', $currency->value)->firstOrFail();
        $owed = app(VendorPaymentSummary::class)->forVendor($vendorId, $currency)['owed'];

        $this->assertSame($owed, bcmul(app(TreasuryService::class)->balanceOf($account), '-1', 2));

        return $owed;
    }

    public function test_partial_return_of_one_line(): void
    {
        // Arrange — the spec example: 20 of 100 bags, at the item price
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);

        // Act
        $response = $this->giveBack($order);

        // Assert
        $response->assertCreated()
            ->assertJsonPath('data.return_state', 'partial')
            ->assertJsonPath('data.returns.0.refund_amount', '200.00')
            ->assertJsonPath('data.returns.0.stock_value', '260.00')
            ->assertJsonPath('data.returns.0.lost_value', '60.00')
            ->assertJsonPath('data.returns.0.refund_mode', 'item_price')
            ->assertJsonPath('data.returns.0.items.0.quantity', '20.000')
            ->assertJsonPath('data.returns.0.items.0.refund_amount', '200.00')
            ->assertJsonPath('data.items.0.quantity_returned', '20.000')
            ->assertJsonPath('data.can_return', true);
        $this->assertSame('80.000', $this->onShelf($bags));
        // Owed 1,100 on the bill; 200 came off it.
        $this->assertSame('900.00', $this->assertPayableMirrorsSummary($order));
        $this->assertSame(1, VendorPayment::query()->where('type', 'return')->count());
    }

    public function test_with_cost_share_refunds_220(): void
    {
        // Arrange
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);

        // Act
        $response = $this->giveBack($order, '20', ['refund_mode' => 'with_cost_share']);

        // Assert — 20 x (10 + 1)
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.refund_amount', '220.00')
            ->assertJsonPath('data.returns.0.lost_value', '40.00');
        $this->assertSame('880.00', $this->assertPayableMirrorsSummary($order));
    }

    public function test_custom_amount_is_split_over_two_lines(): void
    {
        // Arrange — two lines of one order
        $first = StockItem::factory()->create();
        $second = StockItem::factory()->create();
        $order = $this->withHeaders($this->owner())->postJson('/api/v1/purchase-orders', [
            'vendor_id' => Vendor::factory()->create()->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'order_date' => now()->toDateString(),
            'items' => [
                ['stock_item_id' => $first->id, 'quantity_ordered' => 100, 'base_total_cost' => 1000],
                ['stock_item_id' => $second->id, 'quantity_ordered' => 100, 'base_total_cost' => 1000],
            ],
        ])->assertCreated()->json('data');
        $this->withHeaders($this->owner())->postJson("/api/v1/purchase-orders/{$order['id']}/arrivals", [
            'items' => [
                ['stock_item_id' => $first->id, 'quantity' => 100],
                ['stock_item_id' => $second->id, 'quantity' => 100],
            ],
        ])->assertCreated();
        $lines = PurchaseOrder::query()->findOrFail($order['id'])->items()->orderBy('id')->pluck('id');

        // Act — 10 of each, 150 in all
        $response = $this->giveBack($order, '10', [
            'lines' => [
                ['purchase_order_item_id' => $lines[0], 'quantity' => '10'],
                ['purchase_order_item_id' => $lines[1], 'quantity' => '10'],
            ],
            'refund_mode' => 'custom',
            'amount' => '150',
        ]);

        // Assert — split by the lines' worth, to the cent
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.refund_mode', 'custom')
            ->assertJsonPath('data.returns.0.refund_amount', '150.00');
        $parts = collect($response->json('data.returns.0.items'))->pluck('refund_amount')->all();
        $this->assertSame(['75.00', '75.00'], $parts);
    }

    public function test_custom_above_the_billed_value_is_refused(): void
    {
        // Arrange — 20 bags are worth 220 with their share
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);

        // Act
        $response = $this->giveBack($order, '20', ['refund_mode' => 'custom', 'amount' => '221']);

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('amount');
        $this->assertSame(0, DB::table('purchase_order_returns')->count());
        $this->assertSame('100.000', $this->onShelf($bags));
    }

    public function test_the_cap_lowers_the_refund_after_a_credit(): void
    {
        // Arrange — owed 1,100; the vendor gives 110 off
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);
        $vendorId = PurchaseOrder::query()->findOrFail($order['id'])->vendor_id;
        $this->withHeaders($this->owner())->postJson("/api/v1/vendors/{$vendorId}/payments", [
            'type' => 'credit',
            'amount' => '110',
            'purchase_order_id' => $order['id'],
        ])->assertCreated();

        // Act — all 100 bags at 10 is 1,000, but only 990 is still owed on the bill
        $response = $this->giveBack($order, '100');

        // Assert
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.refund_amount', '990.00')
            ->assertJsonPath('data.return_state', 'full')
            ->assertJsonPath('data.can_return', false);
        $this->assertSame('0.00', $this->assertPayableMirrorsSummary($order));
    }

    public function test_over_shipped_units_return_but_the_refund_stops_at_the_bill(): void
    {
        // Arrange — 100 ordered at 10, 120 arrived, no costs
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, []);
        $this->receive($order, $bags, 120);

        // Act
        $response = $this->giveBack($order, '120');

        // Assert
        $response->assertCreated()->assertJsonPath('data.returns.0.refund_amount', '1000.00');
        $this->assertSame('0.000', $this->onShelf($bags));
        $this->assertSame('0.00', $this->assertPayableMirrorsSummary($order));
    }

    public function test_a_full_return_refunds_the_whole_bill_when_the_price_has_fractions(): void
    {
        // Arrange — 1,000 / 3,000 is 0.3333…, which three decimals cut to 0.333
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, [], 3000, 1000);
        $this->receive($order, $bags, 3000);

        // Act
        $response = $this->giveBack($order, '3000');

        // Assert
        $response->assertCreated()->assertJsonPath('data.returns.0.refund_amount', '1000.00');
        $this->assertSame('0.00', $this->assertPayableMirrorsSummary($order));
    }

    public function test_a_partial_return_is_priced_from_the_line_total(): void
    {
        // Arrange — 0.0885 a bag, which three decimals raise to 0.089
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, [], 50000, 4425);
        $this->receive($order, $bags, 50000);

        // Act — half of it
        $response = $this->giveBack($order, '25000');

        // Assert
        $response->assertCreated()->assertJsonPath('data.returns.0.refund_amount', '2212.50');
    }

    public function test_returning_only_the_unbilled_surplus_refunds_nothing(): void
    {
        // Arrange — 100 ordered for 1,000, 120 arrived on the same bill
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, []);
        $this->receive($order, $bags, 120);

        // Act
        $response = $this->giveBack($order, '20');

        // Assert — the 100 bags still here cost what they cost, and nothing was lost
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.refund_amount', '0.00')
            ->assertJsonPath('data.returns.0.lost_value', '0.00');
        $this->assertSame('100.000', $this->onShelf($bags));
        $this->assertSame('1000.00', $this->assertPayableMirrorsSummary($order));
    }

    public function test_past_the_surplus_a_return_is_refunded_even_over_two_returns(): void
    {
        // Arrange — 20 more than ordered
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, []);
        $this->receive($order, $bags, 120);

        // Act — 15 of the surplus, then the last 5 of it with 10 that were billed
        $first = $this->giveBack($order, '15');
        $second = $this->giveBack($order, '15');

        // Assert
        $first->assertCreated()->assertJsonPath('data.returns.0.refund_amount', '0.00');
        $second->assertCreated()->assertJsonPath('data.returns.0.refund_amount', '100.00');
        $this->assertSame('900.00', $this->assertPayableMirrorsSummary($order));
    }

    public function test_an_undone_return_gives_the_surplus_back_its_place(): void
    {
        // Arrange — the surplus went back, and that return was undone
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, []);
        $this->receive($order, $bags, 120);
        $returnId = $this->giveBack($order, '20')->assertCreated()->json('data.returns.0.id');
        $this->withHeaders($this->owner())
            ->postJson("/api/v1/purchase-orders/{$order['id']}/returns/{$returnId}/reversal", ['reason' => 'Entered by mistake'])
            ->assertOk();

        // Act
        $this->giveBack($order, '20')->assertCreated();

        // Assert
        $this->assertSame('1000.00', $this->assertPayableMirrorsSummary($order));
    }

    public function test_a_surplus_that_makes_up_for_a_short_line_is_refunded(): void
    {
        // Arrange — the vendor swapped 15 of one size for 15 of another at the same price
        [$order, $lines] = $this->receivedPair([30, 680], [45, 1020], 45, 30);

        // Act — the 15 extra of the first size
        $response = $this->giveBack($order, '15', ['lines' => [['purchase_order_item_id' => $lines[0], 'quantity' => '15']]]);

        // Assert — the bill paid for them, so they are worth their price
        $response->assertCreated()->assertJsonPath('data.returns.0.refund_amount', '340.00');
    }

    public function test_a_surplus_on_one_line_does_not_touch_the_refund_of_another(): void
    {
        // Arrange — 20 extra of the second size alone
        [$order, $lines] = $this->receivedPair([100, 1000], [100, 1000], 100, 120);

        // Act
        $response = $this->giveBack($order, '10', ['lines' => [['purchase_order_item_id' => $lines[0], 'quantity' => '10']]]);

        // Assert
        $response->assertCreated()->assertJsonPath('data.returns.0.refund_amount', '100.00');
    }

    public function test_no_amount_can_be_typed_for_the_surplus_alone(): void
    {
        // Arrange
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, []);
        $this->receive($order, $bags, 120);

        // Act
        $response = $this->giveBack($order, '20', ['refund_mode' => 'custom', 'amount' => '50']);

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('amount');
        $this->assertSame('120.000', $this->onShelf($bags));
    }

    /**
     * A received order of two lines with no extra costs.
     *
     * @param  array{0: int, 1: int}  $first  Ordered, and the total for it.
     * @param  array{0: int, 1: int}  $second
     * @return array{0: array<string, mixed>, 1: list<int>} The order and its line ids, in order.
     */
    private function receivedPair(array $first, array $second, int $firstArrived, int $secondArrived): array
    {
        $a = StockItem::factory()->create();
        $b = StockItem::factory()->create();
        $order = $this->withHeaders($this->owner())->postJson('/api/v1/purchase-orders', [
            'vendor_id' => Vendor::factory()->create()->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'order_date' => now()->toDateString(),
            'items' => [
                ['stock_item_id' => $a->id, 'quantity_ordered' => $first[0], 'base_total_cost' => $first[1]],
                ['stock_item_id' => $b->id, 'quantity_ordered' => $second[0], 'base_total_cost' => $second[1]],
            ],
        ])->assertCreated()->json('data');
        $this->withHeaders($this->owner())->postJson("/api/v1/purchase-orders/{$order['id']}/arrivals", [
            'items' => [
                ['stock_item_id' => $a->id, 'quantity' => $firstArrived],
                ['stock_item_id' => $b->id, 'quantity' => $secondArrived],
            ],
        ])->assertCreated();

        return [$order, PurchaseOrder::query()->findOrFail($order['id'])->items()->orderBy('id')->pluck('id')->all()];
    }

    public function test_two_returns_until_nothing_is_left_then_refused(): void
    {
        // Arrange
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);
        $this->giveBack($order, '60')->assertCreated()->assertJsonPath('data.return_state', 'partial');
        $this->giveBack($order, '40')->assertCreated()->assertJsonPath('data.return_state', 'full');

        // Act
        $third = $this->giveBack($order, '1');

        // Assert
        $third->assertStatus(422)->assertJsonValidationErrors('lines');
        $this->assertSame(2, DB::table('purchase_order_returns')->count());
    }

    public function test_units_already_used_cannot_be_returned(): void
    {
        // Arrange — 30 of the 100 went into an order
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);
        app(InventoryService::class)->recordMovement(StockMovementData::fulfillment([
            'stock_item_id' => $bags->id,
            'from_warehouse_id' => $this->warehouseOf($order),
            'quantity' => '30',
        ], (int) User::factory()->create()->id));

        // Act — 71 is one more than the 70 left
        $response = $this->giveBack($order, '71');

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('lines');
        $this->assertSame('70.000', $this->onShelf($bags));
    }

    public function test_a_funded_line_is_refused(): void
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
        $response = $this->giveBack($order);

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('lines');
        $this->assertSame('100.000', $this->onShelf($bags));
    }

    public function test_an_order_that_predates_the_treasury_is_refused(): void
    {
        // Arrange
        $order = $this->received();
        PurchaseOrder::query()->whereKey($order['id'])->update(['predates_treasury' => true]);

        // Act
        $response = $this->giveBack($order);

        // Assert
        $response->assertStatus(422);
        $this->assertSame(0, DB::table('purchase_order_returns')->count());
    }

    public function test_an_order_not_completed_is_refused(): void
    {
        // Arrange — raised, never received
        $order = $this->order(StockItem::factory()->create());

        // Act
        $response = $this->giveBack($order);

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('status');
    }

    public function test_receipt_reversal_is_refused_after_a_return(): void
    {
        // Arrange
        $order = $this->received();
        $this->giveBack($order)->assertCreated();

        // Act
        $response = $this->withHeaders($this->owner())
            ->postJson("/api/v1/purchase-orders/{$order['id']}/receipt-reversal", ['reason' => 'entered in error']);

        // Assert
        $response->assertStatus(422);
        $this->assertStringContainsString('على هذا الأمر مرتجع للمورد', (string) $response->json('message'));
    }

    public function test_receipt_reversal_is_still_refused_after_the_return_is_reversed(): void
    {
        // Arrange — a return that was taken back leaves its consumption rows behind
        $order = $this->received();
        $return = $this->giveBack($order)->assertCreated()->json('data.returns.0.id');
        $this->withHeaders($this->owner())
            ->postJson("/api/v1/purchase-orders/{$order['id']}/returns/{$return}/reversal", ['reason' => 'by mistake'])
            ->assertOk();

        // Act
        $response = $this->withHeaders($this->owner())
            ->postJson("/api/v1/purchase-orders/{$order['id']}/receipt-reversal", ['reason' => 'entered in error']);

        // Assert
        $response->assertStatus(422);
        $this->assertStringContainsString('على هذا الأمر مرتجع للمورد', (string) $response->json('message'));
    }

    public function test_a_dollar_order_refunds_dollars_and_measures_loss_in_dinars(): void
    {
        // Arrange — 100 bags for 1,000 dollars, no costs, received at 7 dinars a dollar
        $bags = StockItem::factory()->create();
        $order = $this->order($bags, [], currency: 'USD');
        $this->receive($order, $bags, rate: '7');

        // Act — 20 bags: 200 dollars back, 1,400 dinars off the shelf
        $response = $this->giveBack($order);

        // Assert
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.refund_amount', '200.00')
            ->assertJsonPath('data.returns.0.rate', '7.0000')
            ->assertJsonPath('data.returns.0.stock_value', '1400.00')
            ->assertJsonPath('data.returns.0.lost_value', '0.00');
        $this->assertSame('800.00', $this->assertPayableMirrorsSummary($order, Currency::Usd));
    }

    public function test_the_same_client_token_makes_one_return(): void
    {
        // Arrange
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);

        // Act — a double tap
        $first = $this->giveBack($order, '20', ['client_token' => 'tap-1']);
        $second = $this->giveBack($order, '20', ['client_token' => 'tap-1']);

        // Assert
        $first->assertCreated();
        $second->assertCreated();
        $this->assertSame(1, DB::table('purchase_order_returns')->count());
        $this->assertSame('80.000', $this->onShelf($bags));
    }

    public function test_concurrent_returns_cannot_oversell_a_layer(): void
    {
        // Arrange — 80 of the 100 leave first
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);
        $this->giveBack($order, '80', ['client_token' => 'a'])->assertCreated();

        // Act — a second hand-back of 80 finds only 20 left under the order's lock
        $second = $this->giveBack($order, '80', ['client_token' => 'b']);

        // Assert
        $second->assertStatus(422)->assertJsonValidationErrors('lines');
        $this->assertSame('20.000', $this->onShelf($bags));
        $this->assertSame(1, DB::table('purchase_order_returns')->count());
    }

    public function test_only_the_chosen_warehouse_is_drawn(): void
    {
        // Arrange — 40 of the 100 moved to warehouse B
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);
        $b = Warehouse::factory()->create();
        app(InventoryService::class)->recordMovement(StockMovementData::transfer([
            'stock_item_id' => $bags->id,
            'from_warehouse_id' => $this->warehouseOf($order),
            'to_warehouse_id' => $b->id,
            'quantity' => '40',
        ], (int) User::factory()->create()->id));

        // Act — 61 from A, which holds 60
        $tooMany = $this->giveBack($order, '61');
        $fromB = $this->giveBack($order, '40', ['warehouse_id' => $b->id]);

        // Assert
        $tooMany->assertStatus(422)->assertJsonValidationErrors('lines');
        $fromB->assertCreated()->assertJsonPath('data.returns.0.warehouse.id', $b->id);
        $this->assertSame('60.000', $this->onShelf($bags));
    }

    public function test_half_a_bag_is_refused_but_two_and_a_half_kilos_are_allowed(): void
    {
        // Arrange — bags by the piece, a roll by the kilo
        $bags = StockItem::factory()->create();
        $order = $this->order($bags);
        $this->receive($order, $bags);
        $kilos = StockItem::factory()->create(['unit' => PricingUnit::Kilogram]);
        $rollOrder = $this->order($kilos, [], 10, 100);
        $this->receive($rollOrder, $kilos, 10);

        // Act
        $half = $this->giveBack($order, '2.5');
        $roll = $this->giveBack($rollOrder, '2.5');

        // Assert
        $half->assertStatus(422);
        $roll->assertCreated()->assertJsonPath('data.returns.0.items.0.quantity', '2.500');
    }

    public function test_an_exponent_quantity_is_a_validation_error_not_a_crash(): void
    {
        // Arrange
        $order = $this->received();

        // Act
        $response = $this->giveBack($order, '1e2');

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('lines.0.quantity');
    }

    public function test_a_dated_return_inside_a_locked_month_is_refused(): void
    {
        // Arrange
        $order = $this->received();
        TreasurySetting::current()->forceFill(['locked_until' => now()->addDay()->toDateString()])->save();

        // Act
        $response = $this->giveBack($order);

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('returned_at');
    }

    public function test_without_the_permission_it_is_forbidden(): void
    {
        // Arrange
        $order = $this->received();

        // Act
        $response = $this->giveBack($order, '20', [], $this->auth(PermissionName::ViewPurchaseOrders));

        // Assert
        $response->assertForbidden();
    }
}
