<?php

declare(strict_types=1);

namespace Tests\Feature\Treasury;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\VendorPayment;
use App\Domain\PurchaseOrder\Queries\VendorPaymentSummary;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Enums\Currency;
use App\Domain\Treasury\Enums\MovementDirection;
use App\Domain\Treasury\Enums\MovementKind;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Treasury\Models\TreasuryMovement;
use App\Domain\Treasury\TreasuryService;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * The vendor's cash coming back after a return — PURCHASE-ORDER-RETURNS.md §6. A `refund` row
 * brings money into a drawer and clears what the vendor owes the company; never more than is due.
 *
 * Returns are made through the real endpoint, so the vendor's payable moves as it does in use.
 */
class VendorRefundTest extends TestCase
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
            PermissionName::ViewPurchaseOrders,
            PermissionName::ManagePurchaseOrders,
            PermissionName::ViewInventory,
            PermissionName::ManageInventory,
            PermissionName::ViewVendorPayments,
            PermissionName::RecordVendorPayments,
            PermissionName::ReverseVendorPayments,
            PermissionName::ViewTreasury,
            PermissionName::RecordTreasuryOperations,
            PermissionName::ManageTreasury,
            PermissionName::ReturnPurchaseOrders,
        ]));

        $this->headers = ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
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

    private function dollarBox(string $dollars = '5000'): TreasuryAccount
    {
        $id = $this->postJson('/api/v1/treasury/accounts', [
            'name' => 'دولار', 'kind' => 'cash', 'currency' => 'USD',
        ], $this->headers)->assertCreated()->json('data.id');

        $box = TreasuryAccount::query()->findOrFail($id);
        $this->fund($box, $dollars);

        return $box;
    }

    /**
     * A received order of 100 bags for 1,000 with no extra costs, paid in full, then 20 bags
     * returned: the vendor owes 200 back. A bag costs 10, so 200 is what is due.
     *
     * @return array{order: PurchaseOrder, vendor: Vendor}
     */
    private function paidAndReturned(string $currency = 'LYD', ?TreasuryAccount $payFrom = null): array
    {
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

        $this->postJson("/api/v1/vendors/{$vendor->id}/payments", array_filter([
            'amount' => '1000', 'method' => 'cash', 'purchase_order_id' => $model->id,
            'treasury_account_id' => $payFrom?->id,
        ], fn ($value) => $value !== null), $this->headers)->assertCreated();

        $this->postJson("/api/v1/purchase-orders/{$model->id}/returns", [
            'warehouse_id' => $model->warehouse_id,
            'lines' => [['purchase_order_item_id' => $model->items()->value('id'), 'quantity' => '20']],
            'refund_mode' => 'item_price',
            'reason' => 'Wrong print colour',
            'returned_at' => now()->toDateString(),
        ], $this->headers)->assertCreated();

        return ['order' => $model, 'vendor' => $vendor];
    }

    /** @param  array<string, mixed>  $overrides */
    private function refund(Vendor $vendor, ?PurchaseOrder $order, string $amount, array $overrides = []): TestResponse
    {
        return $this->postJson("/api/v1/vendors/{$vendor->id}/payments", array_filter(array_merge([
            'type' => 'refund', 'amount' => $amount, 'method' => 'cash', 'purchase_order_id' => $order?->id,
        ], $overrides), fn ($value) => $value !== null), $this->headers);
    }

    /** @return array<string, mixed> */
    private function summaryOf(PurchaseOrder $order): array
    {
        return $this->getJson("/api/v1/purchase-orders/{$order->id}/payments", $this->headers)
            ->assertOk()->json('data.summary');
    }

    private function payableBalance(Vendor $vendor, Currency $currency = Currency::Lyd): string
    {
        $account = TreasuryAccount::query()->where('vendor_id', $vendor->id)->where('currency', $currency->value)->firstOrFail();

        return $this->balance($account);
    }

    public function test_a_refund_brings_cash_into_the_drawer_and_clears_the_due(): void
    {
        // Arrange
        $this->fund($this->cash(), '5000');
        ['order' => $order, 'vendor' => $vendor] = $this->paidAndReturned();
        $before = $this->balance($this->cash());
        $this->assertSame('200.00', $this->summaryOf($order)['refund_due']);

        // Act
        $response = $this->refund($vendor, $order, '200');

        // Assert
        $response->assertCreated()->assertJsonPath('data.type', 'refund');
        $this->assertSame(bcadd($before, '200', 2), $this->balance($this->cash()));
        $this->assertSame('0.00', $this->summaryOf($order)['refund_due']);
        $this->assertSame('0.00', $this->payableBalance($vendor));

        $row = VendorPayment::query()->where('type', 'refund')->firstOrFail();
        $drawerLeg = TreasuryMovement::query()->where('source_id', $row->id)->where('account_id', $this->cash()->id)->firstOrFail();
        $this->assertSame(MovementDirection::In, $drawerLeg->direction);
        $this->assertSame(MovementKind::VendorRefund, $drawerLeg->kind);
        $payableLeg = TreasuryMovement::query()->where('source_id', $row->id)->where('account_id', '<>', $this->cash()->id)->firstOrFail();
        $this->assertSame(MovementDirection::Out, $payableLeg->direction);
        $this->assertSame(MovementKind::VendorRefund, $payableLeg->kind);
    }

    public function test_a_refund_in_parts(): void
    {
        // Arrange
        $this->fund($this->cash(), '5000');
        ['order' => $order, 'vendor' => $vendor] = $this->paidAndReturned();

        // Act
        $this->refund($vendor, $order, '120')->assertCreated();

        // Assert — 80 still due, and the rest clears it
        $this->assertSame('80.00', $this->summaryOf($order)['refund_due']);
        $this->refund($vendor, $order, '80')->assertCreated();
        $this->assertSame('0.00', $this->summaryOf($order)['refund_due']);
        $this->refund($vendor, $order, '0.01')->assertUnprocessable()->assertJsonValidationErrors('amount');
    }

    public function test_a_refund_above_the_due_is_refused(): void
    {
        // Arrange
        $this->fund($this->cash(), '5000');
        ['order' => $order, 'vendor' => $vendor] = $this->paidAndReturned();
        $before = $this->balance($this->cash());

        // Act
        $response = $this->refund($vendor, $order, '200.01');

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('amount');
        $this->assertStringContainsString('لا يتجاوز 200.00', $response->json('errors.amount.0'));
        $this->assertSame($before, $this->balance($this->cash()));
        $this->assertSame(0, VendorPayment::query()->where('type', 'refund')->count());
    }

    public function test_a_refund_without_an_order_is_refused(): void
    {
        // Arrange
        $this->fund($this->cash(), '5000');
        $vendor = Vendor::factory()->create();

        // Act
        $response = $this->refund($vendor, null, '50');

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('purchase_order_id');
    }

    public function test_a_refund_on_an_order_with_nothing_due_is_refused(): void
    {
        // Arrange — paid in full, nothing returned
        $this->fund($this->cash(), '5000');
        $vendor = Vendor::factory()->create();
        $order = PurchaseOrder::factory()->create(['vendor_id' => $vendor->id, 'total_amount' => '300.00', 'predates_treasury' => false]);

        // Act
        $response = $this->refund($vendor, $order, '10');

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('amount');
    }

    public function test_a_dollar_refund_lands_in_a_dollar_drawer(): void
    {
        // Arrange
        $box = $this->dollarBox();
        ['order' => $order, 'vendor' => $vendor] = $this->paidAndReturned('USD', $box);
        $before = $this->balance($box);
        $this->assertSame('200.00', $this->summaryOf($order)['refund_due']);

        // Act
        $response = $this->refund($vendor, $order, '200', ['treasury_account_id' => $box->id]);

        // Assert
        $response->assertCreated()->assertJsonPath('data.currency', 'USD');
        $this->assertSame(bcadd($before, '200', 2), $this->balance($box));
        $this->assertSame('0.00', $this->summaryOf($order)['refund_due']);
        $this->assertSame('0.00', $this->payableBalance($vendor, Currency::Usd));

        // A dinar drawer cannot take a dollar refund.
        $this->refund($vendor, $order, '1', ['treasury_account_id' => $this->cash()->id])->assertUnprocessable();
    }

    public function test_reversing_a_refund_needs_the_money_in_the_drawer(): void
    {
        // Arrange — the refund went into the cash drawer, then the drawer was emptied to the bank
        $this->fund($this->cash(), '5000');
        ['order' => $order, 'vendor' => $vendor] = $this->paidAndReturned();
        $refund = $this->refund($vendor, $order, '200')->assertCreated()->json('data.id');
        $bank = TreasuryAccount::query()->where('kind', AccountKind::Bank->value)->where('is_default', true)->firstOrFail();
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'transfer',
            'from_account_id' => $this->cash()->id,
            'to_account_id' => $bank->id,
            'amount' => bcsub($this->balance($this->cash()), '100', 2),
        ], $this->headers)->assertCreated();

        // Act
        $refused = $this->postJson("/api/v1/vendors/{$vendor->id}/payments/{$refund}/reverse", ['reason' => 'Entered twice'], $this->headers);

        // Assert — refused, and nothing changed
        $refused->assertUnprocessable();
        $this->assertSame('0.00', $this->summaryOf($order)['refund_due']);

        // Once the money is back, the reversal goes through and the due returns.
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'transfer',
            'from_account_id' => $bank->id,
            'to_account_id' => $this->cash()->id,
            'amount' => '500',
        ], $this->headers)->assertCreated();

        $this->postJson("/api/v1/vendors/{$vendor->id}/payments/{$refund}/reverse", ['reason' => 'Entered twice'], $this->headers)
            ->assertCreated();
        $this->assertSame('200.00', $this->summaryOf($order)['refund_due']);
        $this->assertSame('200.00', bcmul($this->payableBalance($vendor), '1', 2));
    }

    public function test_the_same_client_token_records_one_refund(): void
    {
        // Arrange
        $this->fund($this->cash(), '5000');
        ['order' => $order, 'vendor' => $vendor] = $this->paidAndReturned();
        $token = '6f1c8f0e-5b8e-4c43-9a43-0f3b3a1c2d11';

        // Act
        $first = $this->refund($vendor, $order, '50', ['client_token' => $token]);
        $second = $this->refund($vendor, $order, '50', ['client_token' => $token]);

        // Assert
        $first->assertCreated();
        $second->assertOk();
        $this->assertSame($first->json('data.id'), $second->json('data.id'));
        $this->assertSame(1, VendorPayment::query()->where('type', 'refund')->count());
        $this->assertSame('150.00', $this->summaryOf($order)['refund_due']);
    }

    public function test_after_the_refund_the_other_order_can_be_paid_in_full(): void
    {
        // Arrange — spec section 6: A is paid and 200 returned, B owes 500
        $this->fund($this->cash(), '5000');
        ['order' => $a, 'vendor' => $vendor] = $this->paidAndReturned();
        $b = PurchaseOrder::factory()->create(['vendor_id' => $vendor->id, 'total_amount' => '500.00', 'predates_treasury' => false]);
        $pay = fn (string $amount) => $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'amount' => $amount, 'method' => 'cash', 'purchase_order_id' => $b->id,
        ], $this->headers);

        // Act / Assert — capped while the refund is due, in full after it
        $pay('500')->assertUnprocessable()->assertJsonValidationErrors('amount');
        $this->refund($vendor, $a, '200')->assertCreated();
        $pay('500')->assertCreated();
    }

    public function test_paying_the_order_with_a_refund_due_says_to_record_the_refund(): void
    {
        // Arrange
        $this->fund($this->cash(), '5000');
        ['order' => $order, 'vendor' => $vendor] = $this->paidAndReturned();

        // Act
        $response = $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'amount' => '10', 'method' => 'cash', 'purchase_order_id' => $order->id,
        ], $this->headers);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('amount');
        $this->assertStringContainsString('سجّل الاسترداد بدل الدفع', $response->json('errors.amount.0'));
        $this->assertStringContainsString("#{$order->id}", $response->json('errors.amount.0'));
        $this->assertStringContainsString('لنا عند المورد', $response->json('errors.amount.0'));
    }

    public function test_paying_past_the_owed_with_a_refund_due_elsewhere_says_refund_first(): void
    {
        // Arrange — A paid and 200 returned; B owes 500, so 300 is owed in all
        $this->fund($this->cash(), '5000');
        ['order' => $a, 'vendor' => $vendor] = $this->paidAndReturned();
        $b = PurchaseOrder::factory()->create(['vendor_id' => $vendor->id, 'total_amount' => '500.00', 'predates_treasury' => false]);

        // Act
        $within = $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'amount' => '500', 'method' => 'cash', 'purchase_order_id' => $b->id,
        ], $this->headers);
        $beyond = $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'amount' => '501', 'method' => 'cash',
        ], $this->headers);

        // Assert — 500 is inside owed + due (300 + 200): refund first; 501 is past it: plain refusal
        $within->assertUnprocessable();
        $this->assertStringContainsString('سجّل الاسترداد أولاً', $within->json('errors.amount.0'));
        $this->assertStringContainsString("#{$a->id}", $within->json('errors.amount.0'));
        $beyond->assertUnprocessable();
        $this->assertStringNotContainsString('سجّل الاسترداد', $beyond->json('errors.amount.0'));
    }

    public function test_the_vendor_list_shows_the_dollar_refunds_due(): void
    {
        // Arrange
        $box = $this->dollarBox();
        ['order' => $order, 'vendor' => $vendor] = $this->paidAndReturned('USD', $box);

        // Act
        $response = $this->getJson("/api/v1/vendors/{$vendor->id}/payments", $this->headers)->assertOk();

        // Assert
        $response->assertJsonPath('data.usd_refunds_due.0.purchase_order_id', $order->id)
            ->assertJsonPath('data.usd_refunds_due.0.amount', '200.00')
            ->assertJsonPath('data.refunds_due', []);
        $this->assertSame(
            [$order->id => '200.00'],
            app(VendorPaymentSummary::class)->refundsDue((int) $vendor->id, Currency::Usd),
        );
    }
}
