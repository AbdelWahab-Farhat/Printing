<?php

declare(strict_types=1);

namespace Tests\Feature\Investors;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductCategory;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Models\StockBatch;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Investor\Actions\DepositToFund;
use App\Domain\Investor\Actions\OpenInvestmentPeriod;
use App\Domain\Investor\Actions\RecordWalletEntry;
use App\Domain\Investor\DTOs\WalletEntryData;
use App\Domain\Investor\Enums\WalletEntryType;
use App\Domain\Investor\Models\FundExpenseCharge;
use App\Domain\Investor\Models\InvestmentCashEntry;
use App\Domain\Investor\Models\Investor;
use App\Domain\Investor\Models\InvestorDeal;
use App\Domain\Investor\Models\InvestorDealSupply;
use App\Domain\Investor\Queries\DealStockPosition;
use App\Domain\Investor\Queries\FundValuation;
use App\Domain\Investor\Queries\UnitPrice;
use App\Domain\Investor\Support\FundDeal;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderReturn;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * Goods the fund paid for go back to the vendor: the refund returns to the fund's cash, and the
 * person recording the return says whether the fund or the company takes the loss.
 *
 * Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md, "Fund lines".
 *
 * Unless a test says otherwise: the fund holds 5,000, buys 100 bags for 1,000, and all of them
 * arrive — cash 4,000, shelf 1,000.
 */
class FundVendorReturnTest extends TestCase
{
    use RefreshDatabase;

    /** @var array<string, string> */
    private array $headers;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }

        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, [
            PermissionName::ViewInvestors,
            PermissionName::ManageInvestors,
            PermissionName::RecordInvestorMoney,
            PermissionName::RecordDealExpenses,
            PermissionName::ReverseInvestorMoney,
            PermissionName::ViewInventory,
            PermissionName::ManageInventory,
            PermissionName::ViewPurchaseOrders,
            PermissionName::ManagePurchaseOrders,
            PermissionName::ReturnPurchaseOrders,
            PermissionName::RecordTreasuryOperations,
            PermissionName::ViewVendorPayments,
            PermissionName::RecordVendorPayments,
        ]));

        $this->headers = ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    // ── arranging ───────────────────────────────────────────────────────────────────────

    private function fundHolding(string $amount): void
    {
        app(OpenInvestmentPeriod::class)(actorId: null);

        $investor = Investor::factory()->create();

        app(RecordWalletEntry::class)(
            new WalletEntryData(
                investorId: (int) $investor->id,
                type: WalletEntryType::Deposit,
                amount: $amount,
                method: 'cash',
            ),
            null,
        );

        app(DepositToFund::class)(investorId: (int) $investor->id, amount: $amount, actorId: null);
    }

    /** A shelf the fund may own: every product selling it sits in an investable category. */
    private function investableShelf(string $name): StockItem
    {
        $shelf = StockItem::factory()->named($name)->unit(PricingUnit::Kilogram)->create();
        $product = Product::factory()->create([
            'pricing_unit' => PricingUnit::Kilogram,
            'product_category_id' => ProductCategory::factory()->investable()->create()->getKey(),
            'is_active' => true,
        ]);

        ProductVariant::factory()->for($product)->create(['stock_item_id' => $shelf->getKey()]);

        return $shelf;
    }

    /**
     * 100 of each shelf, at the total given for it.
     *
     * @param  list<array{0: StockItem, 1: int}>  $lines
     */
    private function order(array $lines, ?string $currency = null): PurchaseOrder
    {
        $id = $this->withHeaders($this->headers)->postJson('/api/v1/purchase-orders', array_filter([
            'vendor_id' => Vendor::factory()->create(['name' => 'مصنع الشرق للأكياس'])->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'order_date' => now()->toDateString(),
            'currency' => $currency,
            'items' => array_map(fn (array $line): array => [
                'stock_item_id' => $line[0]->id, 'quantity_ordered' => 100, 'base_total_cost' => $line[1],
            ], $lines),
            'additional_costs' => [],
        ], fn ($value) => $value !== null))->assertCreated()->json('data.id');

        return PurchaseOrder::query()->findOrFail($id);
    }

    /** @param  array<string, mixed>  $body */
    private function fundBuys(PurchaseOrder $order, StockItem $shelf, array $body = []): void
    {
        $this->withHeaders($this->headers)->postJson(
            "/api/v1/purchase-orders/{$order->id}/fund-purchase",
            ['stock_item_ids' => [$shelf->id]] + $body,
        )->assertOk();
    }

    private function receiveAll(PurchaseOrder $order, ?string $rate = null): void
    {
        $this->withHeaders($this->headers)->postJson("/api/v1/purchase-orders/{$order->id}/arrivals", array_filter([
            'items' => $order->items()->pluck('stock_item_id')
                ->map(fn ($id): array => ['stock_item_id' => $id, 'quantity' => 100])->all(),
            'arrival_rate' => $rate,
        ], fn ($value) => $value !== null))->assertCreated();
    }

    /** @return array{0: PurchaseOrder, 1: StockItem} */
    private function receivedFundOrder(string $fund = '5000.00'): array
    {
        $this->fundHolding($fund);
        $bags = $this->investableShelf('كيس 25×35');
        $order = $this->order([[$bags, 1000]]);
        $this->fundBuys($order, $bags);
        $this->receiveAll($order);

        return [$order->refresh(), $bags];
    }

    /** @param  array<string, mixed>  $overrides */
    private function giveBack(PurchaseOrder $order, string $quantity = '20', array $overrides = []): TestResponse
    {
        return $this->withHeaders($this->headers)->postJson("/api/v1/purchase-orders/{$order->id}/returns", array_merge([
            'warehouse_id' => $order->warehouse_id,
            'lines' => $order->items()->orderBy('id')->pluck('id')
                ->map(fn ($id): array => ['purchase_order_item_id' => $id, 'quantity' => $quantity])->all(),
            'refund_mode' => 'item_price',
            'reason' => 'Wrong print colour',
            'returned_at' => now()->toDateString(),
        ], $overrides));
    }

    // ── reading ─────────────────────────────────────────────────────────────────────────

    private function assertFund(string $cash, string $shelf, string $total, string $price): void
    {
        $value = app(FundValuation::class)();

        $this->assertSame(
            ['cash' => $cash, 'shelf' => $shelf, 'total' => $total, 'price' => $price],
            [
                'cash' => $value['cash'], 'shelf' => $value['stock_on_shelf'],
                'total' => $value['total'], 'price' => app(UnitPrice::class)(),
            ],
        );
    }

    /**
     * The return's own rows still standing in the fund's cash, oldest first.
     *
     * @return list<array{0: string, 1: string}>
     */
    private function returnRows(): array
    {
        return InvestmentCashEntry::query()
            ->where('source_type', AuditSubject::PurchaseOrderReturn->value)
            ->whereDoesntHave('reversedBy')
            ->orderBy('id')
            ->get()
            ->map(fn (InvestmentCashEntry $entry): array => [$entry->type->value, (string) $entry->amount])
            ->all();
    }

    // ── returning ───────────────────────────────────────────────────────────────────────

    public function test_a_fund_line_returned_at_cost_leaves_the_fund_value_unchanged(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();
        $wallet = DB::table('investor_wallet_entries')->count();
        $units = DB::table('investment_units')->count();

        // Act
        $response = $this->giveBack($order);

        // Assert — 200 of goods became 200 of cash, and no investor's own ledger was touched.
        $response->assertCreated();
        $this->assertFund(cash: '4200.00', shelf: '800.00', total: '5000.00', price: '1.000000');
        $this->assertSame($wallet, DB::table('investor_wallet_entries')->count());
        $this->assertSame($units, DB::table('investment_units')->count());
    }

    public function test_the_fund_takes_the_loss_unless_told_otherwise(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();

        // Act — goods worth 200, the vendor gives 150.
        $response = $this->giveBack($order, '20', ['refund_mode' => 'custom', 'amount' => '150']);

        // Assert
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.lost_value', '50.00')
            ->assertJsonPath('data.returns.0.loss_borne_by', 'fund')
            ->assertJsonPath('data.returns.0.loss_borne_by_label', 'الصندوق');
        $this->assertFund(cash: '4150.00', shelf: '800.00', total: '4950.00', price: '0.990000');
        $this->assertSame([['vendor_return', '150.00']], $this->returnRows());
    }

    public function test_the_company_can_take_the_loss_instead(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();

        // Act
        $response = $this->giveBack($order, '20', [
            'refund_mode' => 'custom', 'amount' => '150', 'loss_borne_by' => 'company',
        ]);

        // Assert — the return still lost 50; the company paid it in, so the fund is whole.
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.lost_value', '50.00')
            ->assertJsonPath('data.returns.0.loss_borne_by', 'company')
            ->assertJsonPath('data.returns.0.loss_borne_by_label', 'الشركة');
        $this->assertFund(cash: '4200.00', shelf: '800.00', total: '5000.00', price: '1.000000');
        $this->assertSame([['vendor_return', '150.00'], ['return_loss_by_company', '50.00']], $this->returnRows());
    }

    public function test_the_company_does_not_cover_a_surplus_nobody_paid_for(): void
    {
        // Arrange — the fund bought 100 and 120 arrived
        $this->fundHolding('5000.00');
        $bags = $this->investableShelf('كيس 25×35');
        $order = $this->order([[$bags, 1000]]);
        $this->fundBuys($order, $bags);
        $this->withHeaders($this->headers)->postJson("/api/v1/purchase-orders/{$order->id}/arrivals", [
            'items' => [['stock_item_id' => $bags->id, 'quantity' => 120]],
        ])->assertCreated();

        // Act
        $response = $this->giveBack($order->refresh(), '20', ['loss_borne_by' => 'company']);

        // Assert — no refund and no loss, so no money moves
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.refund_amount', '0.00')
            ->assertJsonPath('data.returns.0.fund_lost_value', '0.00');
        $this->assertSame([], $this->returnRows());
    }

    public function test_no_cover_row_when_nothing_was_lost(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();

        // Act
        $this->giveBack($order, '20', ['loss_borne_by' => 'company'])->assertCreated();

        // Assert
        $this->assertSame([['vendor_return', '200.00']], $this->returnRows());
    }

    public function test_a_company_only_return_keeps_no_loss_bearer(): void
    {
        // Arrange — the fund exists, but did not buy this order.
        $this->fundHolding('5000.00');
        $order = $this->order([[$this->investableShelf('رول نايلون'), 500]]);
        $this->receiveAll($order);

        // Act
        $response = $this->giveBack($order->refresh(), '20', ['loss_borne_by' => 'company']);

        // Assert
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.loss_borne_by', null)
            ->assertJsonPath('data.returns.0.loss_borne_by_label', null)
            ->assertJsonPath('data.returns.0.fund_lost_value', null);
        $this->assertSame([], $this->returnRows());
    }

    public function test_an_unknown_loss_bearer_is_refused(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();

        // Act
        $response = $this->giveBack($order, '20', ['loss_borne_by' => 'vendor']);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('loss_borne_by');
        $this->assertSame(0, PurchaseOrderReturn::query()->count());
    }

    public function test_only_the_fund_lines_share_reaches_the_fund(): void
    {
        // Arrange — bags are the fund's, rolls the company's.
        $this->fundHolding('5000.00');
        $bags = $this->investableShelf('كيس 25×35');
        $rolls = $this->investableShelf('رول نايلون');
        $order = $this->order([[$bags, 1000], [$rolls, 500]]);
        $this->fundBuys($order, $bags);
        $this->receiveAll($order);

        // Act — 20 of each.
        $response = $this->giveBack($order->refresh());

        // Assert
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.refund_amount', '300.00')
            ->assertJsonPath('data.returns.0.lost_value', '0.00')
            ->assertJsonPath('data.returns.0.fund_lost_value', '0.00');
        $this->assertSame([['vendor_return', '200.00']], $this->returnRows());
        $this->assertFund(cash: '4200.00', shelf: '800.00', total: '5000.00', price: '1.000000');
    }

    public function test_the_company_covers_only_what_the_fund_lines_lost(): void
    {
        // Arrange
        $this->fundHolding('5000.00');
        $bags = $this->investableShelf('كيس 25×35');
        $rolls = $this->investableShelf('رول نايلون');
        $order = $this->order([[$bags, 1000], [$rolls, 500]]);
        $this->fundBuys($order, $bags);
        $this->receiveAll($order);

        // Act — 300 of goods for 150: 100 of it is the bags', 50 the rolls'.
        $response = $this->giveBack($order->refresh(), '20', [
            'refund_mode' => 'custom', 'amount' => '150', 'loss_borne_by' => 'company',
        ]);

        // Assert
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.lost_value', '150.00')
            ->assertJsonPath('data.returns.0.fund_lost_value', '100.00');
        $this->assertSame([['vendor_return', '100.00'], ['return_loss_by_company', '100.00']], $this->returnRows());
        $this->assertFund(cash: '4200.00', shelf: '800.00', total: '5000.00', price: '1.000000');
    }

    public function test_a_zero_refund_writes_no_refund_row(): void
    {
        // Arrange — the vendor already gave the whole bill off, so nothing more can come back.
        [$order] = $this->receivedFundOrder();
        $this->withHeaders($this->headers)->postJson("/api/v1/vendors/{$order->vendor_id}/payments", [
            'type' => 'credit', 'amount' => '1000', 'purchase_order_id' => $order->id,
        ])->assertCreated();

        // Act
        $response = $this->giveBack($order);

        // Assert
        $response->assertCreated()->assertJsonPath('data.returns.0.refund_amount', '0.00');
        $this->assertSame([], $this->returnRows());
        $this->assertFund(cash: '4000.00', shelf: '800.00', total: '4800.00', price: '0.960000');
    }

    public function test_the_company_covers_everything_when_nothing_is_refunded(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();
        $this->withHeaders($this->headers)->postJson("/api/v1/vendors/{$order->vendor_id}/payments", [
            'type' => 'credit', 'amount' => '1000', 'purchase_order_id' => $order->id,
        ])->assertCreated();

        // Act
        $this->giveBack($order, '20', ['loss_borne_by' => 'company'])->assertCreated();

        // Assert
        $this->assertSame([['return_loss_by_company', '200.00']], $this->returnRows());
        $this->assertFund(cash: '4200.00', shelf: '800.00', total: '5000.00', price: '1.000000');
    }

    public function test_the_same_return_twice_credits_the_fund_once(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();

        // Act — a double tap.
        $this->giveBack($order, '20', ['client_token' => 'tap'])->assertSuccessful();
        $this->giveBack($order, '20', ['client_token' => 'tap'])->assertSuccessful();

        // Assert
        $this->assertSame(1, PurchaseOrderReturn::query()->count());
        $this->assertSame([['vendor_return', '200.00']], $this->returnRows());
    }

    public function test_a_dollar_order_credits_the_fund_at_the_funding_rate(): void
    {
        // Arrange — $1,000 bought at 7, arriving at 8.
        $this->fundHolding('10000.00');
        $bags = $this->investableShelf('كيس 25×35');
        $order = $this->order([[$bags, 1000]], 'USD');
        $this->fundBuys($order, $bags, ['rate' => '7']);
        $this->receiveAll($order, '8');

        // Act — $200 back.
        $response = $this->giveBack($order->refresh());

        // Assert — 200 × 7, what those bags cost the fund.
        $response->assertCreated()
            ->assertJsonPath('data.returns.0.refund_amount', '200.00')
            ->assertJsonPath('data.returns.0.stock_value', '1400.00')
            ->assertJsonPath('data.returns.0.lost_value', '0.00');
        $this->assertSame([['vendor_return', '1400.00']], $this->returnRows());
        $this->assertFund(cash: '4400.00', shelf: '5600.00', total: '10000.00', price: '1.000000');
    }

    public function test_an_older_deals_line_is_still_refused(): void
    {
        // Arrange
        $bags = $this->investableShelf('كيس 25×35');
        $order = $this->dealOrder($bags);

        // Act
        $response = $this->giveBack($order);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('lines');
        $this->assertStringContainsString('صفقة مستثمر', (string) $response->json('message'));
        $this->assertSame('100.000', (string) StockBatch::query()->where('stock_item_id', $bags->id)->sum('quantity_remaining'));
    }

    public function test_returnables_marks_fund_lines_apart_from_an_older_deals(): void
    {
        // Arrange
        [$fund] = $this->receivedFundOrder();
        $deal = $this->dealOrder($this->investableShelf('رول نايلون'));

        // Act
        $fundLine = $this->withHeaders($this->headers)->getJson("/api/v1/purchase-orders/{$fund->id}/returnables");
        $dealLine = $this->withHeaders($this->headers)->getJson("/api/v1/purchase-orders/{$deal->id}/returnables");

        // Assert
        $fundLine->assertOk()
            ->assertJsonPath('data.warehouses.0.lines.0.is_fund_line', true)
            ->assertJsonPath('data.warehouses.0.lines.0.is_funded', false);
        $dealLine->assertOk()
            ->assertJsonPath('data.warehouses.0.lines.0.is_fund_line', false)
            ->assertJsonPath('data.warehouses.0.lines.0.is_funded', true);
    }

    public function test_the_cash_ledger_names_the_return(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();
        $this->giveBack($order, '20', [
            'refund_mode' => 'custom', 'amount' => '150', 'loss_borne_by' => 'company',
        ])->assertCreated();

        // Act — newest first: the company's cover, then the refund.
        $response = $this->withHeaders($this->headers)->getJson('/api/v1/investment/fund/cash');

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.0.type', 'return_loss_by_company')
            ->assertJsonPath('data.0.type_label', 'خسارة مرتجع على الشركة')
            ->assertJsonPath('data.0.balance_after', '4200.00')
            ->assertJsonPath('data.1.type', 'vendor_return')
            ->assertJsonPath('data.1.type_label', 'مرتجع للمورد')
            ->assertJsonPath('data.1.is_inflow', true)
            ->assertJsonPath('data.1.moves_through_an_account', false)
            ->assertJsonPath('data.1.purchase_order_id', $order->id)
            ->assertJsonPath('data.1.description', "مرتجع أمر شراء #{$order->id} · مصنع الشرق للأكياس");
    }

    public function test_returned_goods_still_count_as_received(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();

        // Act
        $this->giveBack($order)->assertCreated();

        // Assert
        $position = app(DealStockPosition::class)((int) app(FundDeal::class)->idOrNull());
        $this->assertSame('100.000', $position['quantity_received']);
        $this->assertSame('20.000', $position['quantity_returned']);
        $this->assertSame('200.00', $position['cost_returned']);
        $this->assertSame('80.000', $position['quantity_remaining']);
    }

    public function test_an_undone_return_is_not_counted_as_returned(): void
    {
        // Arrange — goods with a press price, and a cancelled customer order that happens to carry
        // the same number as the return.
        $this->fundHolding('5000.00');
        $bags = $this->investableShelf('كيس 25×35');
        $order = $this->order([[$bags, 1000]]);
        $this->fundBuys($order, $bags, ['printing_sale_prices' => [$bags->id => '12.000']]);
        $this->receiveAll($order);
        $this->giveBack($order->refresh())->assertCreated();
        $cancelled = Order::factory()->create(['status' => OrderStatus::Cancelled]);
        DB::table('orders')->where('id', $cancelled->id)->update(['id' => PurchaseOrderReturn::query()->value('id')]);

        // Act
        $this->undo($order)->assertOk();

        // Assert
        $position = app(DealStockPosition::class)((int) app(FundDeal::class)->idOrNull());
        $this->assertSame('100.000', $position['quantity_remaining']);
        $this->assertSame('0.000', $position['quantity_returned']);
        $this->assertSame('100.000', $position['quantity_received']);
    }

    public function test_a_return_recorded_after_midnight_in_libya_keeps_its_own_moment(): void
    {
        // Arrange — 00:30 on the 22nd in Tripoli, still the 21st in UTC.
        $this->travelTo('2026-12-21 22:30:00');
        [$order] = $this->receivedFundOrder();

        // Act — the app sends no date.
        $this->giveBack($order, '20', ['returned_at' => null])->assertCreated();

        // Assert
        $entry = InvestmentCashEntry::query()->where('type', 'vendor_return')->sole();
        $this->assertSame('2026-12-21 22:30:00', $entry->occurred_at->utc()->toDateTimeString());
    }

    // ── undoing ─────────────────────────────────────────────────────────────────────────

    public function test_undoing_a_return_takes_the_money_back_out(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();
        $this->giveBack($order)->assertCreated();

        // Act
        $this->undo($order)->assertOk();

        // Assert
        $this->assertFund(cash: '4000.00', shelf: '1000.00', total: '5000.00', price: '1.000000');
        $this->assertSame([], $this->returnRows());
        $ledger = $this->withHeaders($this->headers)->getJson('/api/v1/investment/fund/cash')->assertOk();
        $this->assertNotContains('vendor_return', array_column($ledger->json('data'), 'type'));
    }

    public function test_undoing_a_return_the_company_covered_takes_both_rows_back(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();
        $this->giveBack($order, '20', [
            'refund_mode' => 'custom', 'amount' => '150', 'loss_borne_by' => 'company',
        ])->assertCreated();

        // Act
        $this->undo($order)->assertOk();

        // Assert
        $this->assertFund(cash: '4000.00', shelf: '1000.00', total: '5000.00', price: '1.000000');
        $this->assertSame([], $this->returnRows());
    }

    public function test_undo_is_refused_when_the_fund_has_spent_the_money(): void
    {
        // Arrange — 4,200 in cash after the return; the fund then buys for 4,100.
        [$order, $bags] = $this->receivedFundOrder();
        $this->giveBack($order)->assertCreated();
        $rolls = $this->investableShelf('رول نايلون');
        $this->fundBuys($this->order([[$rolls, 4100]]), $rolls);
        $debts = DB::table('vendor_payments')->count();

        // Act
        $response = $this->undo($order);

        // Assert — nothing half done.
        $response->assertUnprocessable();
        $this->assertStringContainsString('نقدُ الصندوق', (string) $response->json('message'));
        $this->assertSame('100.00', app(FundValuation::class)()['cash']);
        $this->assertSame('80.000', $this->onShelf($bags));
        $this->assertFalse(PurchaseOrderReturn::query()->firstOrFail()->isReversed());
        $this->assertSame($debts, DB::table('vendor_payments')->count());
    }

    public function test_undo_waits_for_an_expense_recorded_after_the_return(): void
    {
        // Arrange — 80 of freight on the 80 bags that stayed: they now cost 11.
        [$order, $bags] = $this->receivedFundOrder();
        $this->giveBack($order)->assertCreated();
        $expense = $this->expenseOn($order, '80');

        // Act
        $refused = $this->undo($order);

        // Assert — the 20 would have come back at 11 and made the fund 20 richer.
        $refused->assertUnprocessable()->assertJsonValidationErrors('return');
        $this->assertSame('80.000', $this->onShelf($bags));

        // Act — the expense first, then the return.
        $this->reverseExpense($expense)->assertCreated();
        $this->undo($order)->assertOk();

        // Assert
        $this->assertFund(cash: '4000.00', shelf: '1000.00', total: '5000.00', price: '1.000000');
    }

    public function test_undo_goes_through_after_an_earlier_expense_was_reversed(): void
    {
        // Arrange — the bags left at 11 each; the expense behind the extra 1 is gone since.
        [$order] = $this->receivedFundOrder();
        $expense = $this->expenseOn($order, '100');
        $this->giveBack($order)->assertCreated();
        $this->reverseExpense($expense)->assertCreated();

        // Act
        $this->undo($order)->assertOk();

        // Assert — as if neither had happened.
        $this->assertFund(cash: '4000.00', shelf: '1000.00', total: '5000.00', price: '1.000000');
    }

    public function test_goods_with_a_press_price_go_back_to_the_funds_shelf(): void
    {
        // Arrange
        $this->fundHolding('5000.00');
        $bags = $this->investableShelf('كيس 25×35');
        $order = $this->order([[$bags, 1000]]);
        $this->fundBuys($order, $bags, ['printing_sale_prices' => [$bags->id => '12.000']]);
        $this->receiveAll($order);
        $this->giveBack($order->refresh())->assertCreated();

        // Act
        $this->undo($order)->assertOk();

        // Assert — one layer, still the fund's, whole again.
        $layers = StockBatch::query()->where('stock_item_id', $bags->id)->get();
        $this->assertCount(1, $layers);
        $this->assertSame(app(FundDeal::class)->idOrNull(), (int) $layers[0]->investor_deal_id);
        $this->assertSame('100.000', (string) $layers[0]->quantity_remaining);
    }

    // ── expenses on the same goods ──────────────────────────────────────────────────────

    public function test_an_expense_after_a_return_falls_on_the_units_that_stayed(): void
    {
        // Arrange
        [$order, $bags] = $this->receivedFundOrder();
        $this->giveBack($order)->assertCreated();

        // Act
        $this->expenseOn($order, '80');

        // Assert — 1.00 on each of the 80, and nothing left over for the period.
        $this->assertSame('11.000', (string) StockBatch::query()->where('stock_item_id', $bags->id)->value('unit_cost'));
        $this->assertSame(
            [['shelf', '80.00']],
            FundExpenseCharge::query()->get()->map(fn ($c): array => [$c->kind->value, (string) $c->amount])->all(),
        );
    }

    public function test_reversing_an_earlier_expense_after_a_return_gives_the_fund_all_of_it_back(): void
    {
        // Arrange — 100 of freight, then 20 bags go back at 10 while costing 11.
        [$order] = $this->receivedFundOrder();
        $expense = $this->expenseOn($order, '100');
        $this->giveBack($order)->assertCreated();
        $this->assertFund(cash: '4100.00', shelf: '880.00', total: '4980.00', price: '0.996000');

        // Act
        $this->reverseExpense($expense)->assertCreated();

        // Assert
        $this->assertFund(cash: '4200.00', shelf: '800.00', total: '5000.00', price: '1.000000');
    }

    public function test_an_expense_the_company_already_paid_through_a_return_is_not_reversed(): void
    {
        // Arrange — the company covered the 20 the bags lost, which is that freight.
        [$order] = $this->receivedFundOrder();
        $expense = $this->expenseOn($order, '100');
        $this->giveBack($order, '20', ['loss_borne_by' => 'company'])->assertCreated();
        $this->assertSame([['vendor_return', '200.00'], ['return_loss_by_company', '20.00']], $this->returnRows());

        // Act
        $response = $this->reverseExpense($expense);

        // Assert — or the fund would get that 20 twice.
        $response->assertUnprocessable();
        $this->assertStringContainsString('المرتجع', (string) $response->json('message'));
        $this->assertFund(cash: '4120.00', shelf: '880.00', total: '5000.00', price: '1.000000');

        // Act — the return first.
        $this->undo($order)->assertOk();
        $this->reverseExpense($expense)->assertCreated();

        // Assert
        $this->assertFund(cash: '4000.00', shelf: '1000.00', total: '5000.00', price: '1.000000');
    }

    public function test_an_order_returned_in_full_takes_no_expense(): void
    {
        // Arrange
        [$order] = $this->receivedFundOrder();
        $listed = fn (): array => array_column(
            $this->withHeaders($this->headers)->getJson('/api/v1/investment/purchase-orders')->assertOk()->json('data'),
            'id',
        );
        $this->assertSame([$order->id], $listed());

        // Act
        $this->giveBack($order, '100')->assertCreated();

        // Assert
        $this->assertSame([], $listed());
        $this->withHeaders($this->headers)
            ->postJson('/api/v1/investment/expenses', $this->expenseBody($order, '80'))
            ->assertUnprocessable();

        // Act — undone, it counts again.
        $this->undo($order)->assertOk();

        // Assert
        $this->assertSame([$order->id], $listed());
    }

    private function undo(PurchaseOrder $order): TestResponse
    {
        $id = PurchaseOrderReturn::query()->where('purchase_order_id', $order->id)->latest('id')->value('id');

        return $this->withHeaders($this->headers)->postJson(
            "/api/v1/purchase-orders/{$order->id}/returns/{$id}/reversal",
            ['reason' => 'Recorded by mistake'],
        );
    }

    /** @return array<string, mixed> */
    private function expenseBody(PurchaseOrder $order, string $amount): array
    {
        return [
            'kind' => 'shipping', 'name' => 'شحن الحاوية', 'amount' => $amount,
            'incurred_on' => now()->toDateString(), 'purchase_order_id' => $order->id,
        ];
    }

    private function expenseOn(PurchaseOrder $order, string $amount): int
    {
        return (int) $this->withHeaders($this->headers)
            ->postJson('/api/v1/investment/expenses', $this->expenseBody($order, $amount))
            ->assertOk()->json('data.id');
    }

    private function reverseExpense(int $id): TestResponse
    {
        return $this->withHeaders($this->headers)
            ->postJson("/api/v1/investment/expenses/{$id}/reverse", ['reason' => 'مبلغٌ خاطئ']);
    }

    private function onShelf(StockItem $item): string
    {
        return bcadd((string) StockBatch::query()->where('stock_item_id', $item->id)->sum('quantity_remaining'), '0', 3);
    }

    /** A received order whose line belongs to an ordinary investor deal, not the fund. */
    private function dealOrder(StockItem $shelf): PurchaseOrder
    {
        $order = $this->order([[$shelf, 1000]]);
        $this->receiveAll($order);

        $supply = new InvestorDealSupply;
        $supply->investor_deal_id = InvestorDeal::factory()->open()->create()->getKey();
        $supply->source_type = AuditSubject::PurchaseOrder->value;
        $supply->source_id = $order->id;
        $supply->stock_item_id = $shelf->id;
        $supply->save();

        return $order->refresh();
    }
}
