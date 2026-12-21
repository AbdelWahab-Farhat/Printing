<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Models\StockBatch;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Investor\Models\InvestorDeal;
use App\Domain\Investor\Models\InvestorDealSupply;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderReturn;
use App\Domain\PurchaseOrder\Models\VendorPayment;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Treasury\TreasuryService;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * The vendor's cash refund recorded in the same request as the return, into a chosen drawer.
 * Docs/superpowers/specs/2026-12-19-return-refund-now-design.md.
 */
class PurchaseOrderReturnCashRefundTest extends TestCase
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

        $this->headers = $this->headersFor([
            PermissionName::ViewPurchaseOrders,
            PermissionName::ManagePurchaseOrders,
            PermissionName::ViewInventory,
            PermissionName::ManageInventory,
            PermissionName::ViewVendorPayments,
            PermissionName::RecordVendorPayments,
            PermissionName::ViewTreasury,
            PermissionName::RecordTreasuryOperations,
            PermissionName::ManageTreasury,
            PermissionName::ReturnPurchaseOrders,
        ]);
    }

    /**
     * @param  list<PermissionName>  $permissions
     * @return array<string, string>
     */
    private function headersFor(array $permissions): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, $permissions));
        $this->app->get('auth')->forgetGuards();

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    private function cash(): TreasuryAccount
    {
        return TreasuryAccount::query()->where('kind', AccountKind::Cash->value)->where('is_default', true)->firstOrFail();
    }

    private function balance(TreasuryAccount $account): string
    {
        return app(TreasuryService::class)->balanceOf($account);
    }

    private function fund(TreasuryAccount $account, string $amount): void
    {
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'deposit', 'to_account_id' => $account->id, 'amount' => $amount,
        ], $this->headers)->assertCreated();
    }

    private function dollarBox(): TreasuryAccount
    {
        $id = $this->postJson('/api/v1/treasury/accounts', [
            'name' => 'دولار', 'kind' => 'cash', 'currency' => 'USD',
        ], $this->headers)->assertCreated()->json('data.id');

        $box = TreasuryAccount::query()->findOrFail($id);
        $this->fund($box, '5000');

        return $box;
    }

    /**
     * A received order of 100 bags for 1,000 with no extra costs, with [$paid] paid on it. A bag
     * is 10, so returning 20 is worth 200.
     */
    private function received(string $paid = '1000', string $currency = 'LYD', ?TreasuryAccount $payFrom = null): PurchaseOrder
    {
        if ($payFrom === null && $paid !== '0') {
            $this->fund($this->cash(), '5000');
        }

        $bags = StockItem::factory()->create();
        $vendor = Vendor::factory()->create();

        $order = $this->postJson('/api/v1/purchase-orders', array_filter([
            'vendor_id' => $vendor->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'order_date' => now()->toDateString(),
            'currency' => $currency === 'LYD' ? null : $currency,
            'items' => [['stock_item_id' => $bags->id, 'quantity_ordered' => 100, 'base_total_cost' => 1000]],
        ], fn ($value) => $value !== null), $this->headers)->assertCreated()->json('data');

        $this->postJson("/api/v1/purchase-orders/{$order['id']}/arrivals", array_filter([
            'items' => [['stock_item_id' => $bags->id, 'quantity' => 100]],
            'arrival_rate' => $currency === 'LYD' ? null : '7',
        ], fn ($value) => $value !== null), $this->headers)->assertCreated();

        $model = PurchaseOrder::query()->findOrFail($order['id']);

        if ($paid !== '0') {
            $this->postJson("/api/v1/vendors/{$vendor->id}/payments", array_filter([
                'amount' => $paid, 'method' => 'cash', 'purchase_order_id' => $model->id,
                'treasury_account_id' => $payFrom?->id,
            ], fn ($value) => $value !== null), $this->headers)->assertCreated();
        }

        return $model;
    }

    /**
     * Returns 20 bags at the item price, with [$cashRefund] when given.
     *
     * @param  array<string, mixed>|null  $cashRefund
     * @param  array<string, mixed>  $overrides
     */
    private function giveBack(PurchaseOrder $order, ?array $cashRefund = null, array $overrides = [], ?array $headers = null): TestResponse
    {
        return $this->postJson("/api/v1/purchase-orders/{$order->id}/returns", array_filter(array_merge([
            'warehouse_id' => $order->warehouse_id,
            'lines' => [['purchase_order_item_id' => $order->items()->value('id'), 'quantity' => '20']],
            'refund_mode' => 'item_price',
            'reason' => 'Wrong print colour',
            'returned_at' => now()->toDateString(),
            'cash_refund' => $cashRefund,
        ], $overrides), fn ($value) => $value !== null), $headers ?? $this->headers);
    }

    /** @return array<string, mixed> */
    private function summaryOf(PurchaseOrder $order): array
    {
        return $this->getJson("/api/v1/purchase-orders/{$order->id}/payments", $this->headers)
            ->assertOk()->json('data.summary');
    }

    private function onShelf(PurchaseOrder $order): string
    {
        $itemId = (int) $order->items()->value('stock_item_id');

        return bcadd((string) StockBatch::query()->where('stock_item_id', $itemId)->sum('quantity_remaining'), '0', 3);
    }

    /** Nothing of the return was written: no return, no vendor row from it, the stock in place. */
    private function assertNothingSaved(PurchaseOrder $order, int $rowsBefore): void
    {
        $this->assertSame(0, PurchaseOrderReturn::query()->where('purchase_order_id', $order->id)->count());
        $this->assertSame($rowsBefore, VendorPayment::query()->where('purchase_order_id', $order->id)->count());
        $this->assertSame('100.000', $this->onShelf($order));
    }

    public function test_returnables_answers_the_remaining(): void
    {
        // Arrange
        $paid = $this->received('1000');
        $unpaid = $this->received('0');

        // Act
        $paidAnswer = $this->getJson("/api/v1/purchase-orders/{$paid->id}/returnables", $this->headers);
        $unpaidAnswer = $this->getJson("/api/v1/purchase-orders/{$unpaid->id}/returnables", $this->headers);

        // Assert
        $paidAnswer->assertOk()->assertJsonPath('data.remaining', '0.00');
        $unpaidAnswer->assertOk()->assertJsonPath('data.remaining', '1000.00');
    }

    public function test_a_return_with_cash_refund_records_both_and_fills_the_drawer(): void
    {
        // Arrange
        $order = $this->received('1000');
        $before = $this->balance($this->cash());

        // Act
        $response = $this->giveBack($order, [
            'method' => 'cash', 'treasury_account_id' => $this->cash()->id, 'amount' => '200',
        ]);

        // Assert
        $response->assertCreated();
        $return = PurchaseOrderReturn::query()->where('purchase_order_id', $order->id)->firstOrFail();
        $refund = VendorPayment::query()->where('purchase_order_id', $order->id)->where('type', 'refund')->sole();
        $this->assertSame('200.00', (string) $refund->amount);
        $this->assertSame($this->cash()->id, $refund->treasury_account_id);
        $this->assertTrue($refund->paid_at->equalTo($return->returned_at));
        $this->assertSame(1, VendorPayment::query()->where('purchase_order_id', $order->id)->where('type', 'return')->count());
        $this->assertSame(bcadd($before, '200', 2), $this->balance($this->cash()));
        $this->assertSame('0.00', $this->summaryOf($order)['refund_due']);
    }

    public function test_part_now_leaves_the_rest_due(): void
    {
        // Arrange
        $order = $this->received('1000');

        // Act
        $response = $this->giveBack($order, [
            'method' => 'cash', 'treasury_account_id' => $this->cash()->id, 'amount' => '50',
        ]);

        // Assert
        $response->assertCreated();
        $this->assertSame('150.00', $this->summaryOf($order)['refund_due']);
    }

    public function test_a_partly_paid_order_allows_only_the_overpaid_part(): void
    {
        // Arrange — 900 of 1,000 paid: a 200 return makes only 100 cash due
        $order = $this->received('900');
        $rows = VendorPayment::query()->where('purchase_order_id', $order->id)->count();

        // Act
        $refused = $this->giveBack($order, [
            'method' => 'cash', 'treasury_account_id' => $this->cash()->id, 'amount' => '200',
        ]);

        // Assert
        $refused->assertUnprocessable()->assertJsonValidationErrors(['cash_refund.amount']);
        $this->assertNothingSaved($order, $rows);

        $this->giveBack($order, [
            'method' => 'cash', 'treasury_account_id' => $this->cash()->id, 'amount' => '100',
        ])->assertCreated();
        $this->assertSame('0.00', $this->summaryOf($order)['refund_due']);
    }

    public function test_a_refused_refund_saves_no_return(): void
    {
        // Arrange
        $order = $this->received('1000');
        $rows = VendorPayment::query()->where('purchase_order_id', $order->id)->count();
        $closed = TreasuryAccount::factory()->inactive()->create(['kind' => AccountKind::Cash->value]);

        // Act
        $response = $this->giveBack($order, [
            'method' => 'cash', 'treasury_account_id' => $closed->id, 'amount' => '200',
        ]);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors(['cash_refund.treasury_account_id']);
        $this->assertNothingSaved($order, $rows);
    }

    public function test_the_same_client_token_makes_one_return_and_one_refund(): void
    {
        // Arrange
        $order = $this->received('1000');
        $cashRefund = ['method' => 'cash', 'treasury_account_id' => $this->cash()->id, 'amount' => '200'];

        // Act — a double tap
        $first = $this->giveBack($order, $cashRefund, ['client_token' => 'tap-1']);
        $second = $this->giveBack($order, $cashRefund, ['client_token' => 'tap-1']);

        // Assert
        $first->assertCreated();
        $second->assertCreated();
        $this->assertSame(1, PurchaseOrderReturn::query()->where('purchase_order_id', $order->id)->count());
        $this->assertSame(1, VendorPayment::query()->where('purchase_order_id', $order->id)->where('type', 'refund')->count());
    }

    public function test_cash_refund_without_the_payments_permission_is_forbidden(): void
    {
        // Arrange
        $order = $this->received('1000');
        $rows = VendorPayment::query()->where('purchase_order_id', $order->id)->count();
        $returnOnly = $this->headersFor([PermissionName::ReturnPurchaseOrders, PermissionName::ViewPurchaseOrders]);

        // Act
        $forbidden = $this->giveBack($order, [
            'method' => 'cash', 'treasury_account_id' => $this->cash()->id, 'amount' => '200',
        ], headers: $returnOnly);

        // Assert
        $forbidden->assertForbidden();
        $this->assertNothingSaved($order, $rows);
        $this->giveBack($order, headers: $returnOnly)->assertCreated();
    }

    public function test_on_a_partly_funded_order_only_the_company_line_takes_cash_back(): void
    {
        // Arrange — two shelves of 50 at 10, the second funded by a deal (the fund is one too), paid in full
        $this->fund($this->cash(), '5000');
        $own = StockItem::factory()->create();
        $funded = StockItem::factory()->create();
        $vendor = Vendor::factory()->create();
        $id = $this->postJson('/api/v1/purchase-orders', [
            'vendor_id' => $vendor->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'order_date' => now()->toDateString(),
            'items' => [
                ['stock_item_id' => $own->id, 'quantity_ordered' => 50, 'base_total_cost' => 500],
                ['stock_item_id' => $funded->id, 'quantity_ordered' => 50, 'base_total_cost' => 500],
            ],
        ], $this->headers)->assertCreated()->json('data.id');
        $supply = new InvestorDealSupply;
        $supply->investor_deal_id = InvestorDeal::factory()->open()->create()->getKey();
        $supply->source_type = AuditSubject::PurchaseOrder->value;
        $supply->source_id = $id;
        $supply->stock_item_id = $funded->id;
        $supply->save();
        $this->postJson("/api/v1/purchase-orders/{$id}/arrivals", [
            'items' => [['stock_item_id' => $own->id, 'quantity' => 50], ['stock_item_id' => $funded->id, 'quantity' => 50]],
        ], $this->headers)->assertCreated();
        $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'amount' => '1000', 'method' => 'cash', 'purchase_order_id' => $id,
        ], $this->headers)->assertCreated();
        $order = PurchaseOrder::query()->findOrFail($id);
        $lineOf = fn (StockItem $item): int => (int) $order->items()->where('stock_item_id', $item->id)->value('id');
        $cashRefund = ['method' => 'cash', 'treasury_account_id' => $this->cash()->id, 'amount' => '200'];
        $before = $this->balance($this->cash());

        // Act
        $fundedLine = $this->giveBack($order, $cashRefund, ['lines' => [['purchase_order_item_id' => $lineOf($funded), 'quantity' => '20']]]);
        $ownLine = $this->giveBack($order, $cashRefund, ['lines' => [['purchase_order_item_id' => $lineOf($own), 'quantity' => '20']]]);

        // Assert — the funded line is refused with nothing saved; the company's line brings 200 back
        $fundedLine->assertUnprocessable()->assertJsonValidationErrors(['lines']);
        $ownLine->assertCreated();
        $this->assertSame(1, PurchaseOrderReturn::query()->where('purchase_order_id', $id)->count());
        $this->assertSame(1, VendorPayment::query()->where('purchase_order_id', $id)->where('type', 'refund')->count());
        $this->assertSame(bcadd($before, '200', 2), $this->balance($this->cash()));
        $this->assertSame('0.00', $this->summaryOf($order)['refund_due']);
    }

    public function test_a_dollar_order_needs_a_dollar_account(): void
    {
        // Arrange
        $box = $this->dollarBox();
        $order = $this->received('1000', 'USD', $box);
        $rows = VendorPayment::query()->where('purchase_order_id', $order->id)->count();

        // Act
        $refused = $this->giveBack($order, [
            'method' => 'cash', 'treasury_account_id' => $this->cash()->id, 'amount' => '200',
        ]);

        // Assert
        $refused->assertUnprocessable()->assertJsonValidationErrors(['cash_refund.treasury_account_id']);
        $this->assertNothingSaved($order, $rows);
        $this->giveBack($order, [
            'method' => 'cash', 'treasury_account_id' => $box->id, 'amount' => '200',
        ])->assertCreated();
        $this->assertSame('0.00', $this->summaryOf($order)['refund_due']);
    }
}
