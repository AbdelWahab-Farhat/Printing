<?php

declare(strict_types=1);

namespace Tests\Feature\Investors;

use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductCategory;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Investor\Actions\DepositToFund;
use App\Domain\Investor\Actions\OpenInvestmentPeriod;
use App\Domain\Investor\Actions\RecordWalletEntry;
use App\Domain\Investor\DTOs\WalletEntryData;
use App\Domain\Investor\Enums\WalletEntryType;
use App\Domain\Investor\Models\InvestmentCashEntry;
use App\Domain\Investor\Models\Investor;
use App\Domain\Investor\Queries\FundValuation;
use App\Domain\Investor\Queries\UnitPrice;
use App\Domain\PurchaseOrder\Actions\CancelPurchaseOrder;
use App\Domain\PurchaseOrder\Actions\ReceivePurchaseOrder;
use App\Domain\PurchaseOrder\Actions\SendPurchaseOrder;
use App\Domain\PurchaseOrder\DTOs\ReceivePurchaseOrderData;
use App\Domain\PurchaseOrder\Enums\PurchaseOrderStatus;
use App\Domain\PurchaseOrder\Exceptions\PurchaseOrderNotReceivable;
use App\Domain\PurchaseOrder\Exceptions\PurchaseOrderTransitionNotAllowed;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderItem;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * An order the fund paid for is cancelled: nothing will arrive, so the fund gets back everything
 * it paid on it.
 *
 * The fund holds 20,000. The order is bags for 12,500 and rolls for 2,000.
 */
class CancelFundedPurchaseOrderTest extends TestCase
{
    use RefreshDatabase;

    /** @var array<string, string> */
    private array $headers;

    private User $user;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }

        $this->user = User::factory()->create();
        $this->user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, [
            PermissionName::ViewInvestors,
            PermissionName::ManageInvestors,
            PermissionName::RecordInvestorMoney,
            PermissionName::ViewPurchaseOrders,
            PermissionName::ManagePurchaseOrders,
        ]));

        $this->headers = ['Authorization' => 'Bearer '.$this->user->createToken('test')->plainTextToken];

        app(OpenInvestmentPeriod::class)(actorId: null);
        $investor = Investor::factory()->create();
        app(RecordWalletEntry::class)(
            new WalletEntryData(investorId: (int) $investor->id, type: WalletEntryType::Deposit, amount: '20000.00', method: 'cash'),
            null,
        );
        app(DepositToFund::class)(investorId: (int) $investor->id, amount: '20000.00', actorId: null);
    }

    /** @return array{0: PurchaseOrder, 1: StockItem, 2: StockItem} */
    private function purchaseOrder(): array
    {
        $order = PurchaseOrder::factory()->create([
            'vendor_id' => Vendor::factory()->create(['name' => 'مصنع الشرق للأكياس'])->id,
            'warehouse_id' => Warehouse::factory()->create()->id,
            'status' => PurchaseOrderStatus::New,
        ]);

        $shelves = [];

        foreach ([['كيس 25×35', '500.000', '12500.00', '25.000'], ['رول نايلون', '100.000', '2000.00', '20.000']] as [$name, $quantity, $total, $unit]) {
            $shelf = StockItem::factory()->named($name)->unit(PricingUnit::Kilogram)->create();
            $product = Product::factory()->create([
                'pricing_unit' => PricingUnit::Kilogram,
                'product_category_id' => ProductCategory::factory()->investable()->create()->getKey(),
                'is_active' => true,
            ]);
            ProductVariant::factory()->for($product)->create(['stock_item_id' => $shelf->getKey()]);

            PurchaseOrderItem::factory()->forOrder($order)->create([
                'stock_item_id' => $shelf->id,
                'quantity_ordered' => $quantity,
                'base_total_cost' => $total,
                'base_unit_cost' => $unit,
                'final_unit_cost' => $unit,
                'final_total_cost' => $total,
                'unit' => PricingUnit::Kilogram,
            ]);

            $shelves[] = $shelf;
        }

        return [$order->refresh(), ...$shelves];
    }

    private function fundBuys(PurchaseOrder $order, StockItem $shelf): void
    {
        $this->withHeaders($this->headers)->postJson(
            "/api/v1/purchase-orders/{$order->id}/fund-purchase",
            ['stock_item_ids' => [$shelf->id]],
        )->assertOk();
    }

    private function moveTo(PurchaseOrder $order, PurchaseOrderStatus $status): TestResponse
    {
        return $this->withHeaders($this->headers)
            ->patchJson("/api/v1/purchase-orders/{$order->id}/status", ['status' => $status->value]);
    }

    private function assertFundIsWhole(): void
    {
        $value = app(FundValuation::class)();

        $this->assertSame('20000.00', $value['cash']);
        $this->assertSame('20000.00', $value['total']);
        $this->assertSame('1.000000', app(UnitPrice::class)());
    }

    public function test_cancelling_gives_the_fund_back_what_it_paid(): void
    {
        // Arrange
        [$order, $bags] = $this->purchaseOrder();
        $this->fundBuys($order, $bags);

        // Act
        $this->moveTo($order, PurchaseOrderStatus::Cancelled)->assertOk();

        // Assert — and the row says who did it and why.
        $this->assertFundIsWhole();
        $reversal = InvestmentCashEntry::query()->where('type', 'reversal')->sole();
        $this->assertSame("إلغاء أمر الشراء {$order->id}", $reversal->notes);
        $this->assertSame($this->user->id, (int) $reversal->recorded_by);
    }

    public function test_an_order_already_sent_to_the_vendor_does_the_same(): void
    {
        // Arrange
        [$order, $bags] = $this->purchaseOrder();
        $this->fundBuys($order, $bags);
        $this->moveTo($order, PurchaseOrderStatus::Arrived)->assertOk();

        // Act
        $this->moveTo($order, PurchaseOrderStatus::Cancelled)->assertOk();

        // Assert
        $this->assertFundIsWhole();
    }

    public function test_two_purchases_on_one_order_both_come_back(): void
    {
        // Arrange
        [$order, $bags, $rolls] = $this->purchaseOrder();
        $this->fundBuys($order, $bags);
        $this->fundBuys($order, $rolls);

        // Act
        $this->moveTo($order, PurchaseOrderStatus::Cancelled)->assertOk();

        // Assert
        $this->assertFundIsWhole();
    }

    public function test_cancelling_a_company_order_writes_nothing_to_the_fund(): void
    {
        // Arrange
        [$order] = $this->purchaseOrder();
        $before = InvestmentCashEntry::query()->count();

        // Act
        $this->moveTo($order, PurchaseOrderStatus::Cancelled)->assertOk();

        // Assert
        $this->assertSame($before, InvestmentCashEntry::query()->count());
    }

    public function test_a_stale_copy_of_a_cancelled_order_is_not_cancelled_again(): void
    {
        // Arrange — two people hold the same order open.
        [$order, $bags] = $this->purchaseOrder();
        $this->fundBuys($order, $bags);
        $stale = PurchaseOrder::query()->findOrFail($order->id);
        app(CancelPurchaseOrder::class)($order->refresh());

        // Act and assert — the second sees the status as it is, not as it was loaded.
        try {
            app(CancelPurchaseOrder::class)($stale);
            $this->fail('A cancelled order was cancelled again.');
        } catch (PurchaseOrderTransitionNotAllowed) {
            $this->assertFundIsWhole();
        }
    }

    public function test_a_stale_copy_of_a_cancelled_order_is_not_received(): void
    {
        // Arrange — the receiving screen was open while somebody else cancelled.
        [$order, $bags] = $this->purchaseOrder();
        $this->fundBuys($order, $bags);
        $stale = PurchaseOrder::query()->findOrFail($order->id);
        app(CancelPurchaseOrder::class)($order->refresh());

        // Act and assert — the fund has its money back, so the goods must not open as its own.
        try {
            app(ReceivePurchaseOrder::class)($stale, ReceivePurchaseOrderData::fromArray(
                ['items' => [['stock_item_id' => $bags->id, 'quantity' => 500]]],
                (int) User::factory()->create()->id,
            ));
            $this->fail('A cancelled order was received.');
        } catch (PurchaseOrderNotReceivable) {
            $this->assertFundIsWhole();
            $this->assertSame(PurchaseOrderStatus::Cancelled, $order->refresh()->status);
        }
    }

    public function test_a_stale_copy_of_a_cancelled_order_is_not_sent(): void
    {
        // Arrange
        [$order, $bags] = $this->purchaseOrder();
        $this->fundBuys($order, $bags);
        $stale = PurchaseOrder::query()->findOrFail($order->id);
        app(CancelPurchaseOrder::class)($order->refresh());

        // Act and assert — sending would bring it back to life, with its money already returned.
        try {
            app(SendPurchaseOrder::class)($stale);
            $this->fail('A cancelled order was sent.');
        } catch (PurchaseOrderTransitionNotAllowed) {
            $this->assertFundIsWhole();
            $this->assertSame(PurchaseOrderStatus::Cancelled, $order->refresh()->status);
        }
    }

    public function test_the_command_only_lists_without_apply(): void
    {
        // Arrange — cancelled before cancelling paid the fund back.
        $order = $this->cancelledTheOldWay();

        // Act
        Artisan::call('investment:return-cancelled-purchases');

        // Assert
        $this->assertStringContainsString((string) $order->id, Artisan::output());
        $this->assertSame('7500.00', app(FundValuation::class)()['cash']);
    }

    public function test_the_command_with_apply_repairs_an_old_cancelled_order_once(): void
    {
        // Arrange — and an order still on its way, which is not touched.
        $this->cancelledTheOldWay();
        [$alive, , $rolls] = $this->purchaseOrder();
        $this->fundBuys($alive, $rolls);

        // Act
        $this->artisan('investment:return-cancelled-purchases', ['--apply' => true])->assertSuccessful();
        $this->artisan('investment:return-cancelled-purchases', ['--apply' => true])->assertSuccessful();

        // Assert — 12,500 came back once; the 2,000 on its way stayed out.
        $value = app(FundValuation::class)();
        $this->assertSame('18000.00', $value['cash']);
        $this->assertSame('20000.00', $value['total']);
    }

    private function cancelledTheOldWay(): PurchaseOrder
    {
        [$order, $bags] = $this->purchaseOrder();
        $this->fundBuys($order, $bags);
        PurchaseOrder::query()->whereKey($order->id)->update(['status' => PurchaseOrderStatus::Cancelled->value]);

        return $order;
    }
}
