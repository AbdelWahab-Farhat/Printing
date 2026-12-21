<?php

declare(strict_types=1);

namespace Tests\Feature\Treasury;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Queries\VendorPaymentSummary;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Enums\Currency;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * What a vendor is owed once goods go back: `return` rows lower it, `refund` rows bring cash
 * back. Return rows are inserted directly here — the return action itself is tested apart.
 */
class VendorReturnSummaryTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    /**
     * @return array<string, string>
     */
    private function buyer(): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, [
            PermissionName::ViewVendorPayments,
            PermissionName::RecordVendorPayments,
            PermissionName::ReverseVendorPayments,
            PermissionName::RecordTreasuryOperations,
        ]));

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    private function bank(): TreasuryAccount
    {
        return TreasuryAccount::query()->where('kind', AccountKind::Bank->value)->where('is_default', true)->firstOrFail();
    }

    private function order(Vendor $vendor, string $total): PurchaseOrder
    {
        return PurchaseOrder::factory()->create([
            'vendor_id' => $vendor->id,
            'total_amount' => $total,
            'predates_treasury' => false,
        ]);
    }

    /**
     * @param  array<string, string>  $headers
     */
    private function pay(array $headers, Vendor $vendor, PurchaseOrder $order, string $amount): void
    {
        $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'amount' => $amount, 'method' => 'bank_transfer', 'purchase_order_id' => $order->id,
        ], $headers)->assertCreated();
    }

    /** A `return` row with the minimal return document it must point at (FK and shape CHECK). */
    private function giveBack(Vendor $vendor, PurchaseOrder $order, string $amount): void
    {
        $returnId = DB::table('purchase_order_returns')->insertGetId([
            'purchase_order_id' => $order->id,
            'warehouse_id' => $order->warehouse_id,
            'currency' => 'LYD',
            'refund_mode' => 'item_price',
            'refund_amount' => $amount,
            'stock_value' => $amount,
            'lost_value' => '0.00',
            'reason' => 'damaged',
            'returned_at' => now(),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        DB::table('vendor_payments')->insert([
            'vendor_id' => $vendor->id,
            'purchase_order_id' => $order->id,
            'type' => 'return',
            'purchase_order_return_id' => $returnId,
            'amount' => $amount,
            'currency' => 'LYD',
            'paid_at' => now(),
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    private function refund(Vendor $vendor, PurchaseOrder $order, string $amount): void
    {
        DB::table('vendor_payments')->insert([
            'vendor_id' => $vendor->id,
            'purchase_order_id' => $order->id,
            'type' => 'refund',
            'method' => 'cash',
            'treasury_account_id' => $this->bank()->id,
            'amount' => $amount,
            'currency' => 'LYD',
            'paid_at' => now(),
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    /**
     * @param  array<string, string>  $headers
     */
    private function fundTheBank(array $headers, string $amount): void
    {
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'deposit', 'to_account_id' => $this->bank()->id, 'amount' => $amount,
        ], $headers)->assertCreated();
    }

    /**
     * @param  array<string, string>  $headers
     * @return array<string, mixed>
     */
    private function summaryOf(array $headers, PurchaseOrder $order): array
    {
        return $this->getJson("/api/v1/purchase-orders/{$order->id}/payments", $headers)
            ->assertOk()->json('data.summary');
    }

    public function test_a_return_on_an_unpaid_order_lowers_remaining(): void
    {
        $headers = $this->buyer();
        $this->fundTheBank($headers, '5000');
        $vendor = Vendor::factory()->create();
        $order = $this->order($vendor, '1300.00');
        $this->pay($headers, $vendor, $order, '500');

        $this->giveBack($vendor, $order, '200.00');

        $summary = $this->summaryOf($headers, $order);
        $this->assertSame('600.00', $summary['remaining']);
        $this->assertSame('200.00', $summary['returned']);
        $this->assertSame('0.00', $summary['refunded']);
        $this->assertSame('0.00', $summary['refund_due']);
    }

    public function test_a_return_on_a_paid_order_makes_a_refund_due(): void
    {
        $headers = $this->buyer();
        $this->fundTheBank($headers, '5000');
        $vendor = Vendor::factory()->create();
        $order = $this->order($vendor, '1300.00');
        $this->pay($headers, $vendor, $order, '1300');

        $this->giveBack($vendor, $order, '200.00');

        $summary = $this->summaryOf($headers, $order);
        $this->assertSame('-200.00', $summary['remaining']);
        $this->assertSame('200.00', $summary['refund_due']);
        $this->assertSame('0.00', $summary['payable_up_to']);
    }

    public function test_mixed_case(): void
    {
        $headers = $this->buyer();
        $this->fundTheBank($headers, '5000');
        $vendor = Vendor::factory()->create();
        $order = $this->order($vendor, '1300.00');
        $this->pay($headers, $vendor, $order, '1200');

        $this->giveBack($vendor, $order, '200.00');

        $summary = $this->summaryOf($headers, $order);
        $this->assertSame('-100.00', $summary['remaining']);
        $this->assertSame('100.00', $summary['refund_due']);
    }

    public function test_a_refund_brings_the_order_back_to_zero(): void
    {
        $headers = $this->buyer();
        $this->fundTheBank($headers, '5000');
        $vendor = Vendor::factory()->create();
        $order = $this->order($vendor, '1300.00');
        $this->pay($headers, $vendor, $order, '1300');
        $this->giveBack($vendor, $order, '200.00');

        $this->refund($vendor, $order, '200.00');

        $summary = $this->summaryOf($headers, $order);
        $this->assertSame('0.00', $summary['remaining']);
        $this->assertSame('200.00', $summary['refunded']);
        $this->assertSame('0.00', $summary['refund_due']);
        $this->assertSame([], app(VendorPaymentSummary::class)->refundsDue((int) $vendor->id, Currency::Lyd));
    }

    public function test_the_vendor_summary_counts_returns_and_lists_refunds_due(): void
    {
        $headers = $this->buyer();
        $this->fundTheBank($headers, '5000');
        $vendor = Vendor::factory()->create();
        $a = $this->order($vendor, '1000.00');
        $this->order($vendor, '500.00');
        $this->pay($headers, $vendor, $a, '1000');
        $this->giveBack($vendor, $a, '200.00');

        $response = $this->getJson("/api/v1/vendors/{$vendor->id}/payments", $headers)->assertOk();

        $response->assertJsonPath('data.summary.returned', '200.00')
            ->assertJsonPath('data.summary.refunded', '0.00')
            ->assertJsonPath('data.summary.owed', '300.00')
            ->assertJsonPath('data.refunds_due.0.purchase_order_id', $a->id)
            ->assertJsonPath('data.refunds_due.0.amount', '200.00');
    }

    public function test_paying_another_order_is_capped_with_the_refund_due_message(): void
    {
        // Spec section 6: A fully paid with 200 returned, B owes 500 — the vendor-wide owed is 300.
        $headers = $this->buyer();
        $this->fundTheBank($headers, '5000');
        $vendor = Vendor::factory()->create();
        $a = $this->order($vendor, '1000.00');
        $b = $this->order($vendor, '500.00');
        $this->pay($headers, $vendor, $a, '1000');
        $this->giveBack($vendor, $a, '200.00');

        $refused = $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'amount' => '500', 'method' => 'bank_transfer', 'purchase_order_id' => $b->id,
        ], $headers);

        $refused->assertUnprocessable()->assertJsonValidationErrors('amount');
        $message = $refused->json('errors.amount.0') ?? $refused->json('message');
        $this->assertStringContainsString('سجّل الاسترداد أولاً', $message);
        $this->assertStringContainsString("#{$a->id}", $message);
        $this->assertStringContainsString('لنا عند المورد', $message);

        $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'amount' => '300', 'method' => 'bank_transfer', 'purchase_order_id' => $b->id,
        ], $headers)->assertCreated();
    }

    public function test_paying_a_returned_order_is_refused(): void
    {
        $headers = $this->buyer();
        $this->fundTheBank($headers, '5000');
        $vendor = Vendor::factory()->create();
        $a = $this->order($vendor, '1000.00');
        $this->order($vendor, '500.00');
        $this->pay($headers, $vendor, $a, '1000');
        $this->giveBack($vendor, $a, '200.00');

        $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'amount' => '10', 'method' => 'bank_transfer', 'purchase_order_id' => $a->id,
        ], $headers)->assertUnprocessable();
    }
}
