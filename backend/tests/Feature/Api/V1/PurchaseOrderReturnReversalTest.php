<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Enums\MovementType;
use App\Domain\Inventory\Models\StockBatch;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\StockMovement;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\PurchaseOrder\Enums\VendorPaymentType;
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
 * Undoing a return to the vendor — PURCHASE-ORDER-RETURNS.md §8. The stock goes back on the same
 * layers, the vendor row is reversed, and a return a cash refund depends on cannot be undone.
 */
class PurchaseOrderReturnReversalTest extends TestCase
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
            PermissionName::ReverseVendorPayments,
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

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    private function cash(): TreasuryAccount
    {
        return TreasuryAccount::query()->where('kind', AccountKind::Cash->value)->where('is_default', true)->firstOrFail();
    }

    /**
     * A received order of 100 bags for 1,000, optionally paid in full, then 20 bags returned.
     *
     * @return array{order: PurchaseOrder, vendor: Vendor, return: PurchaseOrderReturn, item: StockItem}
     */
    private function returned(bool $paid): array
    {
        $bags = StockItem::factory()->create();
        $vendor = Vendor::factory()->create();

        $order = $this->postJson('/api/v1/purchase-orders', [
            'vendor_id' => $vendor->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'order_date' => now()->toDateString(),
            'items' => [['stock_item_id' => $bags->id, 'quantity_ordered' => 100, 'base_total_cost' => 1000]],
        ], $this->headers)->assertCreated()->json('data');

        $this->postJson("/api/v1/purchase-orders/{$order['id']}/arrivals", [
            'items' => [['stock_item_id' => $bags->id, 'quantity' => 100]],
        ], $this->headers)->assertCreated();

        $model = PurchaseOrder::query()->findOrFail($order['id']);

        if ($paid) {
            $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
                'amount' => '1000', 'method' => 'cash', 'purchase_order_id' => $model->id,
            ], $this->headers)->assertCreated();
        }

        $this->postJson("/api/v1/purchase-orders/{$model->id}/returns", [
            'warehouse_id' => $model->warehouse_id,
            'lines' => [['purchase_order_item_id' => $model->items()->value('id'), 'quantity' => '20']],
            'refund_mode' => 'item_price',
            'reason' => 'Wrong print colour',
            'returned_at' => now()->toDateString(),
        ], $this->headers)->assertCreated();

        return [
            'order' => $model,
            'vendor' => $vendor,
            'return' => PurchaseOrderReturn::query()->where('purchase_order_id', $model->id)->firstOrFail(),
            'item' => $bags,
        ];
    }

    private function reverse(PurchaseOrder $order, PurchaseOrderReturn $return, ?array $headers = null): TestResponse
    {
        return $this->postJson(
            "/api/v1/purchase-orders/{$order->id}/returns/{$return->id}/reversal",
            ['reason' => 'Returned by mistake'],
            $headers ?? $this->headers,
        );
    }

    /** @return array<string, mixed> */
    private function summaryOf(PurchaseOrder $order): array
    {
        return $this->getJson("/api/v1/purchase-orders/{$order->id}/payments", $this->headers)
            ->assertOk()->json('data.summary');
    }

    private function onShelf(StockItem $item): string
    {
        return bcadd((string) StockBatch::query()->where('stock_item_id', $item->id)->sum('quantity_remaining'), '0', 3);
    }

    public function test_reversing_puts_stock_back_on_the_same_layers_and_restores_the_debt(): void
    {
        // Arrange
        ['order' => $order, 'vendor' => $vendor, 'return' => $return, 'item' => $item] = $this->returned(paid: false);
        $this->assertSame('80.000', $this->onShelf($item));
        $this->assertSame('800.00', $this->summaryOf($order)['remaining']);

        // Act
        $response = $this->reverse($order, $return);

        // Assert
        $response->assertOk()
            ->assertJsonPath('message', 'تم إلغاء المرتجع')
            ->assertJsonPath('data.id', $order->id);
        $this->assertSame('100.000', $this->onShelf($item));
        $this->assertSame('1000.00', $this->summaryOf($order)['remaining']);

        $return->refresh();
        $this->assertTrue($return->isReversed());
        $this->assertSame('Returned by mistake', $return->reversal_reason);
        $this->assertNotNull($return->reversed_by);

        // Every layer is full again, and the vendor's payable is back where it was.
        foreach (StockBatch::query()->where('stock_item_id', $item->id)->get() as $layer) {
            $this->assertSame((string) $layer->quantity_received, (string) $layer->quantity_remaining);
        }
        $line = $return->items()->firstOrFail();
        $movement = StockMovement::query()->where('movement_type', MovementType::ReturnReversal->value)->firstOrFail();
        $this->assertSame((int) $line->stock_movement_id, (int) $movement->reverses_movement_id);
        $this->assertSame('20.000', bcadd((string) $movement->quantity, '0', 3));

        $payable = TreasuryAccount::query()->where('vendor_id', $vendor->id)->firstOrFail();
        // A payable is negative while the company owes the vendor.
        $this->assertSame('-1000.00', bcmul(app(TreasuryService::class)->balanceOf($payable), '1', 2));

        $row = VendorPayment::query()->where('purchase_order_return_id', $return->id)->firstOrFail();
        $this->assertSame(1, VendorPayment::query()
            ->where('type', VendorPaymentType::Reversal->value)
            ->where('reverses_payment_id', $row->id)
            ->count());
    }

    public function test_a_second_reversal_is_refused(): void
    {
        // Arrange
        ['order' => $order, 'return' => $return, 'item' => $item] = $this->returned(paid: false);
        $this->reverse($order, $return)->assertOk();

        // Act
        $second = $this->reverse($order, $return);

        // Assert
        $second->assertUnprocessable()->assertJsonValidationErrors(['return']);
        $this->assertSame('100.000', $this->onShelf($item));
        $this->assertSame(1, StockMovement::query()->where('movement_type', MovementType::ReturnReversal->value)->count());
    }

    public function test_refused_while_a_refund_depends_on_it(): void
    {
        // Arrange — paid in full, 200 returned, the vendor's 200 refunded
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'deposit', 'to_account_id' => $this->cash()->id, 'amount' => '5000',
        ], $this->headers)->assertCreated();
        ['order' => $order, 'vendor' => $vendor, 'return' => $return, 'item' => $item] = $this->returned(paid: true);
        $refund = $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'type' => 'refund', 'amount' => '200', 'method' => 'cash', 'purchase_order_id' => $order->id,
        ], $this->headers)->assertCreated()->json('data.id');

        // Act
        $refused = $this->reverse($order, $return);

        // Assert
        $refused->assertUnprocessable()->assertJsonValidationErrors(['return']);
        $this->assertFalse($return->refresh()->isReversed());
        $this->assertSame('80.000', $this->onShelf($item));

        // Taking the refund back first clears the way.
        $this->postJson("/api/v1/vendors/{$vendor->id}/payments/{$refund}/reverse", ['reason' => 'Entered twice'], $this->headers)
            ->assertCreated();
        $this->reverse($order, $return)->assertOk();
        $this->assertSame('100.000', $this->onShelf($item));
        $this->assertSame('0.00', $this->summaryOf($order)['remaining']);
    }

    public function test_reversing_is_allowed_after_a_later_payment(): void
    {
        // Arrange — unpaid order, 200 returned, the new remaining of 800 paid in full
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'deposit', 'to_account_id' => $this->cash()->id, 'amount' => '5000',
        ], $this->headers)->assertCreated();
        ['order' => $order, 'vendor' => $vendor, 'return' => $return, 'item' => $item] = $this->returned(paid: false);
        $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'amount' => '800', 'method' => 'cash', 'purchase_order_id' => $order->id,
        ], $this->headers)->assertCreated();
        $this->assertSame('0.00', $this->summaryOf($order)['remaining']);

        // Act
        $response = $this->reverse($order, $return);

        // Assert — what is owed rises back; only a refund could have blocked it
        $response->assertOk();
        $this->assertSame('200.00', $this->summaryOf($order)['remaining']);
        $this->assertSame('100.000', $this->onShelf($item));
    }

    private function returnTwentyMore(PurchaseOrder $order): void
    {
        $this->postJson("/api/v1/purchase-orders/{$order->id}/returns", [
            'warehouse_id' => $order->warehouse_id,
            'lines' => [['purchase_order_item_id' => $order->items()->value('id'), 'quantity' => '20']],
            'refund_mode' => 'item_price',
            'reason' => 'Second batch',
            'returned_at' => now()->toDateString(),
        ], $this->headers)->assertCreated();
    }

    public function test_one_of_two_returns_can_be_reversed_when_the_refund_still_stands(): void
    {
        // Arrange — paid 1000, returns A 200 and B 200 (remaining -400), refund 200 (remaining -200)
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'deposit', 'to_account_id' => $this->cash()->id, 'amount' => '5000',
        ], $this->headers)->assertCreated();
        ['order' => $order, 'vendor' => $vendor, 'return' => $a] = $this->returned(paid: true);
        $this->returnTwentyMore($order);
        $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'type' => 'refund', 'amount' => '200', 'method' => 'cash', 'purchase_order_id' => $order->id,
        ], $this->headers)->assertCreated();
        $this->assertSame('-200.00', $this->summaryOf($order)['remaining']);

        // Act — reversing A leaves remaining at 0, which the refund still covers
        $this->reverse($order, $a)->assertOk();

        // Assert
        $summary = $this->summaryOf($order);
        $this->assertSame('0.00', $summary['remaining']);
        $this->assertSame('0.00', $summary['refund_due']);
        $payable = TreasuryAccount::query()->where('vendor_id', $vendor->id)->firstOrFail();
        $this->assertSame('0.00', bcmul(app(TreasuryService::class)->balanceOf($payable), '1', 2));
    }

    public function test_a_partial_refund_does_not_block_reversing_a_return(): void
    {
        // Arrange — paid 1000, returns A 200 and B 200, refund 150 (remaining -250)
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'deposit', 'to_account_id' => $this->cash()->id, 'amount' => '5000',
        ], $this->headers)->assertCreated();
        ['order' => $order, 'vendor' => $vendor, 'return' => $a] = $this->returned(paid: true);
        $this->returnTwentyMore($order);
        $this->postJson("/api/v1/vendors/{$vendor->id}/payments", [
            'type' => 'refund', 'amount' => '150', 'method' => 'cash', 'purchase_order_id' => $order->id,
        ], $this->headers)->assertCreated();

        // Act — remaining after reversing A is -50
        $this->reverse($order, $a)->assertOk();

        // Assert
        $summary = $this->summaryOf($order);
        $this->assertSame('-50.00', $summary['remaining']);
        $this->assertSame('50.00', $summary['refund_due']);
    }

    public function test_a_return_worth_nothing_can_be_reversed(): void
    {
        // Arrange — an order whose goods cost nothing, so the return has no vendor row
        $bags = StockItem::factory()->create();
        $vendor = Vendor::factory()->create();
        $order = $this->postJson('/api/v1/purchase-orders', [
            'vendor_id' => $vendor->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'order_date' => now()->toDateString(),
            'items' => [['stock_item_id' => $bags->id, 'quantity_ordered' => 10, 'base_total_cost' => 0]],
        ], $this->headers);

        if ($order->status() !== 201) {
            $this->markTestSkipped('The API does not accept a zero-cost order line.');
        }

        $this->postJson("/api/v1/purchase-orders/{$order->json('data.id')}/arrivals", [
            'items' => [['stock_item_id' => $bags->id, 'quantity' => 10]],
        ], $this->headers)->assertCreated();
        $model = PurchaseOrder::query()->findOrFail($order->json('data.id'));
        $this->postJson("/api/v1/purchase-orders/{$model->id}/returns", [
            'warehouse_id' => $model->warehouse_id,
            'lines' => [['purchase_order_item_id' => $model->items()->value('id'), 'quantity' => '4']],
            'refund_mode' => 'item_price',
            'reason' => 'Wrong colour',
            'returned_at' => now()->toDateString(),
        ], $this->headers)->assertCreated();
        $return = PurchaseOrderReturn::query()->where('purchase_order_id', $model->id)->firstOrFail();
        $this->assertNull($return->vendorPayment()->first());
        $this->assertSame('6.000', $this->onShelf($bags));

        // Act
        $response = $this->reverse($model, $return);

        // Assert
        $response->assertOk();
        $this->assertSame('10.000', $this->onShelf($bags));
        $this->assertTrue($return->refresh()->isReversed());
    }

    public function test_a_return_of_another_order_is_not_found(): void
    {
        // Arrange
        ['return' => $return] = $this->returned(paid: false);
        $other = PurchaseOrder::factory()->create();

        // Act
        $response = $this->reverse($other, $return);

        // Assert
        $response->assertNotFound();
        $this->assertFalse($return->refresh()->isReversed());
    }

    public function test_without_the_permission_it_is_forbidden(): void
    {
        // Arrange
        ['order' => $order, 'return' => $return] = $this->returned(paid: false);
        $viewer = $this->headersFor([PermissionName::ViewPurchaseOrders]);

        // Act
        $response = $this->reverse($order, $return, $viewer);

        // Assert
        $response->assertForbidden();
        $this->assertFalse($return->refresh()->isReversed());
    }
}
