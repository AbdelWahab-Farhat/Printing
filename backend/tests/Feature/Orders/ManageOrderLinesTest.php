<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Carrier\Models\NawrisParcelOrder;
use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductCategory;
use App\Domain\Catalog\Models\ProductPriceTier;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Models\StockBatch;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Inventory\Models\WarehouseStock;
use App\Domain\Investor\DTOs\WalletEntryData;
use App\Domain\Investor\Enums\CashEntryType;
use App\Domain\Investor\Enums\WalletEntryType;
use App\Domain\Investor\InvestorService;
use App\Domain\Investor\Models\InvestmentCashEntry;
use App\Domain\Investor\Models\Investor;
use App\Domain\Investor\Models\InvestorDeal;
use App\Domain\Investor\Models\InvestorWalletEntry;
use App\Domain\Investor\Support\FundDeal;
use App\Domain\Order\Actions\RecalculateOrderPayments;
use App\Domain\Order\Actions\RecalculateOrderTotals;
use App\Domain\Order\Actions\ResolveOrderFlow;
use App\Domain\Order\Enums\ManufacturingCostType;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\OrderType;
use App\Domain\Order\Events\OrderShortagesRecorded;
use App\Domain\Order\Models\ManufacturingCostRate;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderLineEdit;
use App\Domain\Order\Models\OrderPayment;
use App\Domain\Order\Models\ProductionCostEntry;
use App\Domain\Order\Support\ManageLineFields;
use App\Domain\Order\Support\TransitionFields;
use App\Domain\PurchaseOrder\Enums\PurchaseOrderStatus;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderItem;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Illuminate\Testing\TestResponse;
use PHPUnit\Framework\Attributes\DataProvider;
use Spatie\Permission\Models\Permission;
use Tests\Support\GivesPrintableArtwork;
use Tests\Support\WalksPastIntake;
use Tests\TestCase;

/**
 * "Manage order lines": each line's quantity and stock quantity on any open order, described by the
 * server (`manage_lines`) and enforced by the same description.
 *
 * Every stock scenario here draws for real — through "Ready to print", the press and "Ready" —
 * and checks the shelf, the cost and the money the save leaves behind, not only the figures on
 * the line. See Docs/orders/ORDER-LINES-MANAGE.md.
 *
 * Arrange - Act - Assert throughout.
 */
class ManageOrderLinesTest extends TestCase
{
    use GivesPrintableArtwork;
    use RefreshDatabase;
    use WalksPastIntake;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    // ─────────────────────────── people ───────────────────────────

    /**
     * @param  list<PermissionName>  $permissions
     * @return array<string, string>
     */
    private function staff(array $permissions): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p): string => $p->value, [
            PermissionName::ViewOrders,
            ...$permissions,
        ]));

        $this->app['auth']->forgetGuards();

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /** @return array<string, string> */
    private function manager(): array
    {
        return $this->staff([PermissionName::EditOrdersFully, PermissionName::ViewActivityLogs]);
    }

    /** @return array<string, string> */
    private function foreman(): array
    {
        return $this->staff([
            PermissionName::ManageOrders,
            PermissionName::MoveOrderToReadyToPrint,
            PermissionName::MoveOrderToPrinting,
            PermissionName::MoveOrderToReady,
            PermissionName::ViewInventory,
            PermissionName::ManageInventory,
        ]);
    }

    // ─────────────────────────── goods ───────────────────────────

    private function bagSize(
        string $label = '25*35',
        ?ProductCategory $category = null,
        PricingUnit $sold = PricingUnit::Piece,
        PricingUnit $stocked = PricingUnit::Piece,
        string $price = '1.100',
    ): ProductVariant {
        $product = Product::factory()->create([
            'pricing_unit' => $sold,
            'product_category_id' => $category?->getKey(),
            'is_active' => true,
            'min_order_quantity' => '1',
        ]);

        $variant = ProductVariant::factory()->for($product)->create([
            'label' => $label,
            'stock_item_id' => StockItem::factory()->unit($stocked)->create()->getKey(),
        ]);

        ProductPriceTier::factory()->create([
            'product_variant_id' => $variant->getKey(),
            'min_quantity' => '1',
            'unit_price' => $price,
        ]);

        return $variant;
    }

    private function plain(): ProductCategory
    {
        return ProductCategory::factory()->skipsProduction()->create();
    }

    private function shelve(Warehouse $warehouse, ProductVariant $size, string $quantity, ?int $dealId = null): void
    {
        $shelf = StockItem::query()->findOrFail($size->stock_item_id);

        WarehouseStock::factory()->quantity($quantity)->unit($shelf->unit)->create([
            'warehouse_id' => $warehouse->getKey(),
            'stock_item_id' => $shelf->getKey(),
        ]);

        // The factory lays the balance down as one batch; it is given a cost here (2.000 each),
        // and an owner when the fund financed it, so a draw has something to cost.
        StockBatch::query()
            ->where('warehouse_id', $warehouse->getKey())
            ->where('stock_item_id', $shelf->getKey())
            ->sole()
            ->forceFill(['unit_cost' => '2.000', 'investor_deal_id' => $dealId])
            ->save();
    }

    /**
     * @param  list<array{0: ProductVariant, 1: string}>  $lines
     * @param  array<string, mixed>  $attributes
     */
    private function order(array $lines, OrderStatus $status = OrderStatus::New, array $attributes = []): Order
    {
        $order = Order::factory()->status($status)->create(['delivery_price' => '0.00', ...$attributes]);

        foreach ($lines as $position => [$size, $quantity]) {
            $price = (string) $size->priceTiers()->orderBy('min_quantity')->value('unit_price');

            OrderItem::factory()->for($order)->create([
                'product_id' => $size->product_id,
                'product_variant_id' => $size->getKey(),
                'product_name' => $size->product->name,
                'variant_label' => $size->label,
                'pricing_unit' => $size->product->pricing_unit,
                'quantity' => $quantity,
                'unit_price' => $price,
                'line_total' => bcmul($quantity, $price, 2),
                'sort_order' => $position,
            ]);
        }

        app(RecalculateOrderTotals::class)($order->refresh());
        app(ResolveOrderFlow::class)($order->refresh());

        return $order->refresh();
    }

    /**
     * @param  array<string, mixed>  $fields
     */
    private function move(Order $order, OrderStatus $to, array $fields = []): TestResponse
    {
        $this->walkPastIntake($order, $to);

        return $this->withHeaders($this->foreman())->postJson(
            "/api/v1/orders/{$order->id}/status",
            array_filter(['status' => $to->value, 'fields' => $fields ?: null]),
        );
    }

    /**
     * Drawn at "Ready to print" (or "Ready" on the plain road).
     *
     * @param  array<string, mixed>  $fields
     */
    private function drawn(Order $order, Warehouse $warehouse, array $fields = [], OrderStatus $at = OrderStatus::ReadyToPrint): Order
    {
        $this->move($order, $at, ['warehouse_id' => $warehouse->getKey(), ...$fields])->assertOk();

        return $order->refresh();
    }

    /** On through the press: the artwork the press asks for, then "Printing". */
    private function pressed(Order $order): Order
    {
        $this->givePrintableArtwork($order);
        $this->move($order, OrderStatus::Printing)->assertOk();

        return $order->refresh();
    }

    /**
     * On to "Ready", where labour is costed — confirming each weighed line's figure as the press
     * is asked to.
     *
     * @param  array<string, mixed>  $fields
     */
    private function ready(Order $order, array $fields = []): Order
    {
        $this->move($order, OrderStatus::Ready, $fields)->assertOk();

        return $order->refresh();
    }

    /**
     * A save, sent with the `manage_lines.version` the order describes right now — what the
     * screen does when it was drawn from the order as it stands. Pass [$version] to send another.
     *
     * @param  array<int|string, array<string, string>>  $lines  line id => the boxes that changed
     * @param  array<string, string>|null  $headers
     */
    private function manage(Order $order, array $lines, ?array $headers = null, ?string $version = null): TestResponse
    {
        $version ??= (string) ($this->described($order)['version'] ?? '');

        return $this->withHeaders($headers ?? $this->manager())
            ->putJson("/api/v1/orders/{$order->id}/lines", ['lines' => $lines, 'version' => $version]);
    }

    /**
     * @param  array<string, string>|null  $headers
     * @return array<string, mixed>
     */
    private function described(Order $order, ?array $headers = null): array
    {
        return (array) $this->withHeaders($headers ?? $this->manager())
            ->getJson("/api/v1/orders/{$order->id}")
            ->assertOk()
            ->json('data.manage_lines');
    }

    /**
     * @param  array<string, mixed>  $described
     * @return array<string, mixed>
     */
    private function fieldOf(array $described, string $key): array
    {
        foreach ($described['lines'] as $line) {
            foreach ($line['fields'] as $field) {
                if ($field['key'] === $key) {
                    return $field;
                }
            }
        }

        $this->fail("No field {$key} was described.");
    }

    private function balanceOf(Warehouse $warehouse, ProductVariant $size): string
    {
        return (string) (WarehouseStock::query()
            ->where('warehouse_id', $warehouse->getKey())
            ->where('stock_item_id', $size->stock_item_id)
            ->first()?->quantity ?? '0.000');
    }

    private function cogsAddUp(Order $order): void
    {
        $order->refresh();
        $sum = '0.00';

        foreach ($order->items()->get() as $item) {
            $sum = bcadd($sum, (string) ($item->cogs ?? '0'), 2);
        }

        $this->assertSame($sum, (string) $order->total_cogs);
    }

    // ─────────────────────────── the description ───────────────────────────

    public function test_a_printed_line_and_a_plain_kilo_line_are_described_in_their_own_units(): void
    {
        // Arrange — printed bags sold by the piece and weighed by the kilo, beside plain bags
        // sold and stocked by the kilo. Nothing drawn yet.
        $printed = $this->bagSize('مطبوع', null, PricingUnit::Piece, PricingUnit::Kilogram);
        $plain = $this->bagSize('سادة', $this->plain(), PricingUnit::Kilogram, PricingUnit::Kilogram, '9.000');
        $order = $this->order([[$printed, '1000'], [$plain, '12.5']]);
        [$printedLine, $plainLine] = $order->items()->get()->all();

        // Act
        $described = $this->described($order);

        // Assert — the screen opens, says the price follows, and draws each box as sent.
        $this->assertTrue($described['available']);
        $this->assertNull($described['reason']);
        $this->assertContains('notice_price', array_column($described['notices'], 'key'));

        $quantity = $this->fieldOf($described, ManageLineFields::quantityKey($printedLine));
        $this->assertSame('الكمية', $quantity['label']);
        $this->assertSame('قطعة', $quantity['unit']);
        $this->assertTrue($quantity['whole']);
        $this->assertFalse($quantity['locked']);
        $this->assertSame('1000', $quantity['value']);

        // Weighed at the handover, so read-only and empty until then.
        $weight = $this->fieldOf($described, ManageLineFields::stockQuantityKey($printedLine));
        $this->assertSame('الكمية من المخزن (كجم)', $weight['label']);
        $this->assertTrue($weight['locked']);
        $this->assertNull($weight['value']);
        $this->assertSame('يُوزن عند «جاهزة للطباعة»', $weight['hint']);

        $kilos = $this->fieldOf($described, ManageLineFields::quantityKey($plainLine));
        $this->assertSame('الكمية (كجم)', $kilos['label']);
        $this->assertFalse($kilos['whole']);

        // The units agree, so what leaves the shelf follows the quantity, read-only.
        $mirror = $this->fieldOf($described, ManageLineFields::stockQuantityKey($plainLine));
        $this->assertSame('الكمية من المخزن (كجم)', $mirror['label']);
        $this->assertTrue($mirror['locked']);
        $this->assertSame(ManageLineFields::quantityKey($plainLine), $mirror['follows']);
        $this->assertSame('12.5', $mirror['value']);
    }

    public function test_the_screen_is_not_described_to_somebody_without_the_grant(): void
    {
        // Arrange
        $order = $this->order([[$this->bagSize(), '300']]);

        // Act
        $response = $this->withHeaders($this->staff([PermissionName::ManageOrders]))
            ->getJson("/api/v1/orders/{$order->id}");

        // Assert
        $response->assertOk()->assertJsonMissingPath('data.manage_lines');
    }

    // ─────────────────────────── before anything is drawn ───────────────────────────

    public function test_a_quantity_is_priced_again_at_its_tier_and_the_total_follows(): void
    {
        // Arrange — 0.900 from 1,000 up.
        $size = $this->bagSize();
        ProductPriceTier::factory()->create([
            'product_variant_id' => $size->getKey(),
            'min_quantity' => '1000',
            'unit_price' => '0.900',
        ]);
        $order = $this->order([[$size, '300']]);
        $line = $order->items()->sole();

        // Act
        $response = $this->manage($order, [$line->id => ['quantity' => '1000']]);

        // Assert
        $response->assertOk()->assertJsonPath('data.grand_total', '900.00');
        $line->refresh();
        $this->assertSame('1000.000', (string) $line->quantity);
        $this->assertSame('0.900', (string) $line->unit_price);
        $this->assertSame('900.00', (string) $line->line_total);

        $edit = OrderLineEdit::query()->sole();
        $this->assertSame('300.000', (string) $edit->old_quantity);
        $this->assertSame('1000.000', (string) $edit->new_quantity);
        $this->assertSame('1.100', (string) $edit->old_unit_price);
        $this->assertSame('0.900', (string) $edit->new_unit_price);
        $this->assertSame('330.00', (string) $edit->old_grand_total);
        $this->assertSame('900.00', (string) $edit->new_grand_total);
        $this->assertSame(OrderStatus::New, $edit->order_status);
        $this->assertNull($edit->old_stock_quantity);
    }

    public function test_the_preview_shows_the_new_total_and_writes_nothing(): void
    {
        // Arrange
        $size = $this->bagSize();
        $order = $this->order([[$size, '300']]);
        $line = $order->items()->sole();

        // Act
        $response = $this->withHeaders($this->manager())
            ->postJson("/api/v1/orders/{$order->id}/lines/preview", [
                'lines' => [$line->id => ['quantity' => '200']],
                'version' => $this->described($order)['version'],
            ]);

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.grand_total_before', '330.00')
            ->assertJsonPath('data.grand_total_after', '220.00')
            ->assertJsonPath('data.lines.0.id', $line->id)
            ->assertJsonPath('data.lines.0.line_total_after', '220.00');
        $this->assertSame('300.000', (string) $line->refresh()->quantity);
        $this->assertSame(0, OrderLineEdit::query()->count());
    }

    // ─────────────────────────── drawn, before the press ───────────────────────────

    public function test_before_the_press_a_drawn_line_is_drawn_again_at_its_new_quantity(): void
    {
        // Arrange — 300 drawn at "Ready to print" off a shelf of 1,000 costing 2.000 each.
        $size = $this->bagSize();
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '1000');
        $order = $this->drawn($this->order([[$size, '300']]), $warehouse);
        $line = $order->items()->sole();
        $this->assertSame('700.000', $this->balanceOf($warehouse, $size));

        // Act — the customer wants 250.
        $response = $this->manage($order, [$line->id => ['quantity' => '250']]);

        // Assert — 50 bags back on the plain shelf: they were never printed.
        $response->assertOk();
        $this->assertSame('750.000', $this->balanceOf($warehouse, $size));
        $line->refresh();
        $this->assertSame('250.000', (string) $line->quantity);
        $this->assertSame('250.000', (string) $line->warehouse_quantity);
        $this->assertSame('500.00', (string) $line->material_cost);
        $this->assertSame('275.00', (string) $order->refresh()->grand_total);

        $edit = OrderLineEdit::query()->sole();
        $this->assertSame('300.000', (string) $edit->old_stock_quantity);
        $this->assertSame('250.000', (string) $edit->new_stock_quantity);
    }

    public function test_a_weighed_line_before_the_press_needs_its_new_weight_with_a_new_quantity(): void
    {
        // Arrange — sold by the piece, stocked by the kilo: 50 kg weighed out for 1,000 bags.
        $size = $this->bagSize('25*35', null, PricingUnit::Piece, PricingUnit::Kilogram);
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '200');
        $order = $this->order([[$size, '1000']]);
        $line = $order->items()->sole();
        $order = $this->drawn($order, $warehouse, [TransitionFields::stockQuantityKey($line) => '50']);
        $this->assertSame('150.000', $this->balanceOf($warehouse, $size));

        // Act — the quantity alone.
        $refused = $this->manage($order, [$line->id => ['quantity' => '800']]);

        // Assert — asked for under that line's own weight box, and nothing moved.
        $refused->assertStatus(422)->assertJsonValidationErrors(ManageLineFields::stockQuantityKey($line));
        $this->assertSame('150.000', $this->balanceOf($warehouse, $size));

        // Act — with the new weight.
        $this->manage($order, [$line->id => ['quantity' => '800', 'stock_quantity' => '40']])->assertOk();

        // Assert
        $this->assertSame('160.000', $this->balanceOf($warehouse, $size));
        $line->refresh();
        $this->assertSame('800.000', (string) $line->quantity);
        $this->assertSame('40.000', (string) $line->warehouse_quantity);
        $this->assertSame('80.00', (string) $line->material_cost);
    }

    public function test_a_drawn_line_bought_from_a_deal_is_bought_again_not_given_back(): void
    {
        // Arrange — 500 kg financed by a deal, sold to the press at 32.000.
        $partner = $this->staff([
            PermissionName::ViewInvestors, PermissionName::ManageInvestors,
            PermissionName::RecordInvestorMoney, PermissionName::ViewInventory,
            PermissionName::ManageInventory, PermissionName::ViewPurchaseOrders,
            PermissionName::ManagePurchaseOrders,
        ]);
        $warehouse = Warehouse::factory()->create();
        $category = ProductCategory::factory()->investable()->create();
        $funded = $this->bagSize('25*35', $category, PricingUnit::Kilogram, PricingUnit::Kilogram);
        $deal = $this->fundedArrival($partner, $funded, $warehouse, '500.000', '25.000', '32.000');

        $order = $this->drawn($this->order([[$funded, '300']]), $warehouse);
        $line = $order->items()->sole();
        $this->assertNotNull($line->stock_purchased_at);
        $paidBefore = $this->paidTo($deal);

        // Act — 300 kg down to 200 kg, before the press.
        $this->manage($order, [$line->id => ['quantity' => '200']])->assertOk();

        // Assert — the line still bought its material off the deal, for the new figure, and the
        // deal's profit is re-posted for 200 kg rather than left at 300 or erased.
        $this->assertSame('300.000', $this->balanceOf($warehouse, $funded));
        $this->assertNotNull($line->refresh()->stock_purchased_at);
        $paidAfter = $this->paidTo($deal);
        $this->assertNotSame('0', $paidAfter);
        $this->assertSame(0, bccomp(bcmul($paidBefore, '200', 6), bcmul($paidAfter, '300', 6), 1));
    }

    // ─────────────────────────── after the press ───────────────────────────

    public function test_after_the_press_a_printed_quantity_is_locked_with_its_reason(): void
    {
        // Arrange
        $size = $this->bagSize();
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '1000');
        $order = $this->pressed($this->drawn($this->order([[$size, '300']]), $warehouse));
        $line = $order->items()->sole();

        // Act
        $described = $this->described($order);
        $refused = $this->manage($order, [$line->id => ['quantity' => '250']]);

        // Assert — drawn locked, and refused under the same key with the same sentence.
        $quantity = $this->fieldOf($described, ManageLineFields::quantityKey($line));
        $this->assertTrue($quantity['locked']);
        $this->assertSame(ManageLineFields::PRINTED_QUANTITY_LOCKED, $quantity['lock_reason']);
        $refused->assertStatus(422);
        $this->assertSame(
            [ManageLineFields::PRINTED_QUANTITY_LOCKED],
            $refused->json('errors')[ManageLineFields::quantityKey($line)] ?? null,
        );
        $this->assertSame('700.000', $this->balanceOf($warehouse, $size));
        $this->assertSame('300.000', (string) $line->refresh()->quantity);
    }

    public function test_after_the_press_the_weight_alone_is_corrected_and_the_total_stays(): void
    {
        // Arrange — 50 kg weighed out, the press running.
        $size = $this->bagSize('25*35', null, PricingUnit::Piece, PricingUnit::Kilogram);
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '200');
        $order = $this->order([[$size, '1000']]);
        $line = $order->items()->sole();
        $order = $this->pressed($this->drawn($order, $warehouse, [TransitionFields::stockQuantityKey($line) => '50']));
        $total = (string) $order->grand_total;

        // Act — the scale was misread: 48 kg left, not 50.
        $response = $this->manage($order, [$line->id => ['stock_quantity' => '48']]);

        // Assert
        $response->assertOk();
        $this->assertSame('152.000', $this->balanceOf($warehouse, $size));
        $line->refresh();
        $this->assertSame('1000.000', (string) $line->quantity);
        $this->assertSame('48.000', (string) $line->warehouse_quantity);
        $this->assertSame('96.00', (string) $line->material_cost);
        $this->assertSame($total, (string) $order->refresh()->grand_total);

        $edit = OrderLineEdit::query()->sole();
        $this->assertSame('50.000', (string) $edit->old_stock_quantity);
        $this->assertSame('48.000', (string) $edit->new_stock_quantity);
        $this->assertSame((string) $edit->old_line_total, (string) $edit->new_line_total);
    }

    public function test_at_ready_a_weight_correction_restates_labour_and_the_order_cogs(): void
    {
        // Arrange — labour at 3.000 a kilo, costed at "Ready" on 50 kg.
        $size = $this->bagSize('25*35', null, PricingUnit::Piece, PricingUnit::Kilogram);
        ManufacturingCostRate::factory()->forProduct($size->product)->type(ManufacturingCostType::Labor)->rate('3.000')->create();
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '200');
        $order = $this->order([[$size, '1000']]);
        $line = $order->items()->sole();
        $weight = [TransitionFields::stockQuantityKey($line) => '50'];
        $order = $this->ready($this->pressed($this->drawn($order, $warehouse, $weight)), $weight);
        $this->assertSame('150.00', (string) $line->refresh()->labor_cost);

        // Act
        $this->manage($order, [$line->id => ['stock_quantity' => '40']])->assertOk();

        // Assert — the old labour entry voided by a reversal and written again at the same rate.
        $line->refresh();
        $this->assertSame('160.000', $this->balanceOf($warehouse, $size));
        $this->assertSame('80.00', (string) $line->material_cost);
        $this->assertSame('120.00', (string) $line->labor_cost);
        $this->assertSame('200.00', (string) $line->cogs);
        $this->assertSame(1, ProductionCostEntry::query()->where('order_item_id', $line->id)->whereNotNull('reverses_entry_id')->count());
        $this->cogsAddUp($order);
    }

    public function test_a_plain_line_after_ready_goes_back_on_the_shelf_and_is_costed_again(): void
    {
        // Arrange — the plain road: drawn and costed together at "Ready".
        $size = $this->bagSize('سادة', $this->plain());
        ManufacturingCostRate::factory()->forProduct($size->product)->type(ManufacturingCostType::Labor)->rate('0.100')->create();
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '1000');
        $order = $this->drawn($this->order([[$size, '300']]), $warehouse, at: OrderStatus::Ready);
        $line = $order->items()->sole();
        $this->assertSame('700.000', $this->balanceOf($warehouse, $size));
        $this->assertSame('30.00', (string) $line->labor_cost);

        // Act
        $this->manage($order, [$line->id => ['quantity' => '200']])->assertOk();

        // Assert — plain bags, never printed, back where they came from; every cost restated.
        $line->refresh();
        $this->assertSame('800.000', $this->balanceOf($warehouse, $size));
        $this->assertSame('400.00', (string) $line->material_cost);
        $this->assertSame('20.00', (string) $line->labor_cost);
        $this->assertSame('420.00', (string) $line->cogs);
        $this->assertSame('220.00', (string) $order->refresh()->grand_total);
        $this->cogsAddUp($order);
    }

    public function test_an_outsourced_line_is_priced_and_costed_again_and_has_no_stock_box(): void
    {
        // Arrange — an outsourced line costed at "Ready" at 0.500 a piece.
        $size = $this->bagSize('وسيط', ProductCategory::factory()->outsourced()->create());
        $order = $this->order([[$size, '300']], OrderStatus::Ready, ['ready_at' => now()]);
        $line = $order->items()->sole();
        $line->forceFill(['unit_cost' => '0.500', 'outsourcing_cost' => '150.00', 'cogs' => '150.00'])->save();
        $order->forceFill(['total_cogs' => '150.00'])->save();

        // Act
        $described = $this->described($order);
        $this->manage($order, [$line->id => ['quantity' => '400']])->assertOk();

        // Assert
        $this->assertSame([ManageLineFields::quantityKey($line)], array_column($described['lines'][0]['fields'], 'key'));
        $line->refresh();
        $this->assertSame('200.00', (string) $line->outsourcing_cost);
        $this->assertSame('200.00', (string) $line->cogs);
        $this->assertSame('440.00', (string) $order->refresh()->grand_total);
        $this->cogsAddUp($order);
    }

    // ─────────────────────────── money ───────────────────────────

    public function test_a_paid_order_re_posts_the_fund_s_cash_when_its_total_moves(): void
    {
        // Arrange — 300 bags off the fund's shelf, paid in full.
        $fund = app(FundDeal::class)();
        $size = $this->bagSize();
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '1000', (int) $fund->getKey());
        $order = $this->drawn($this->order([[$size, '300']]), $warehouse);
        OrderPayment::factory()->create(['order_id' => $order->getKey(), 'amount' => '330.00']);
        app(RecalculateOrderPayments::class)($order->refresh());
        $before = $this->standing($order, CashEntryType::SaleProceeds);
        $this->assertNotSame('0.00', $before);

        // Act — 300 down to 200: the same 330 now covers more than the whole.
        $this->manage($order, [$order->items()->sole()->id => ['quantity' => '200']])->assertOk();

        // Assert — the fund's cash is worked out again from the new total.
        $this->assertSame('220.00', (string) $order->refresh()->grand_total);
        $this->assertNotSame($before, $this->standing($order, CashEntryType::SaleProceeds));
    }

    public function test_a_compensation_order_keeps_owing_nothing(): void
    {
        // Arrange
        $order = $this->order([[$this->bagSize(), '300']], OrderStatus::New, ['is_compensation' => true]);
        app(RecalculateOrderTotals::class)($order);
        $line = $order->items()->sole();

        // Act
        $this->manage($order, [$line->id => ['quantity' => '200']])->assertOk();

        // Assert — the goods are worth less, and the customer still owes nothing.
        $order->refresh();
        $this->assertSame('220.00', (string) $order->items_total);
        $this->assertSame('0.00', (string) $order->grand_total);
    }

    // ─────────────────────────── couriers ───────────────────────────

    public function test_an_open_nawris_parcel_locks_every_quantity_but_not_a_weight(): void
    {
        // Arrange — weighed and costed, then handed to Nawris.
        $size = $this->bagSize('25*35', null, PricingUnit::Piece, PricingUnit::Kilogram);
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '200');
        $order = $this->order([[$size, '1000']]);
        $line = $order->items()->sole();
        $weight = [TransitionFields::stockQuantityKey($line) => '50'];
        $order = $this->ready($this->pressed($this->drawn($order, $warehouse, $weight)), $weight);
        NawrisParcelOrder::factory()->create(['order_id' => $order->getKey()]);

        // Act
        $described = $this->described($order);
        $refused = $this->manage($order, [$line->id => ['quantity' => '900']]);
        $corrected = $this->manage($order, [$line->id => ['stock_quantity' => '49']]);

        // Assert
        $quantity = $this->fieldOf($described, ManageLineFields::quantityKey($line));
        $this->assertSame(ManageLineFields::AT_THE_CARRIER, $quantity['lock_reason']);
        $this->assertContains('notice_total_locked', array_column($described['notices'], 'key'));
        $refused->assertStatus(422)->assertJsonValidationErrors(ManageLineFields::quantityKey($line));
        $corrected->assertOk();
        $this->assertSame('49.000', (string) $line->refresh()->warehouse_quantity);
        $this->assertSame('1000.000', (string) $line->quantity);
    }

    public function test_out_for_delivery_locks_the_total_with_any_courier(): void
    {
        // Arrange
        $order = $this->order([[$this->bagSize(), '300']], OrderStatus::OutForDelivery);
        $line = $order->items()->sole();

        // Act
        $described = $this->described($order);
        $refused = $this->manage($order, [$line->id => ['quantity' => '200']]);

        // Assert
        $this->assertSame(
            ManageLineFields::WITH_THE_COURIER,
            $this->fieldOf($described, ManageLineFields::quantityKey($line))['lock_reason'],
        );
        $refused->assertStatus(422)->assertJsonValidationErrors(ManageLineFields::quantityKey($line));
    }

    // ─────────────────────────── refused ───────────────────────────

    /**
     * @return array<string, array{0: OrderStatus}>
     */
    public static function shutStatuses(): array
    {
        return [
            'under review' => [OrderStatus::Requested],
            'delivered' => [OrderStatus::Delivered],
            'settled' => [OrderStatus::Settled],
            'cancelled' => [OrderStatus::Cancelled],
            'rejected' => [OrderStatus::RequestRejected],
        ];
    }

    #[DataProvider('shutStatuses')]
    public function test_the_screen_is_shut_where_the_order_is_not_open(OrderStatus $status): void
    {
        // Arrange
        $order = $this->order([[$this->bagSize(), '300']], $status);
        $line = $order->items()->sole();

        // Act
        $described = $this->described($order);
        $response = $this->manage($order, [$line->id => ['quantity' => '200']]);

        // Assert
        $this->assertFalse($described['available']);
        $this->assertNotNull($described['reason']);
        $response->assertStatus(422)->assertJsonValidationErrors('lines');
        $this->assertSame('300.000', (string) $line->refresh()->quantity);
    }

    public function test_an_instant_order_is_refused(): void
    {
        // Arrange
        $order = $this->order([[$this->bagSize(), '3']], OrderStatus::New, ['order_type' => OrderType::Instant]);
        $line = $order->items()->sole();

        // Act
        $response = $this->manage($order, [$line->id => ['quantity' => '2']]);

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('lines');
    }

    public function test_it_needs_the_grant(): void
    {
        // Arrange
        $order = $this->order([[$this->bagSize(), '300']]);
        $line = $order->items()->sole();

        // Act
        $response = $this->manage($order, [$line->id => ['quantity' => '200']], $this->staff([PermissionName::ManageOrders]));

        // Assert
        $response->assertForbidden();
        $this->assertSame('300.000', (string) $line->refresh()->quantity);
    }

    public function test_a_price_is_refused_rather_than_dropped(): void
    {
        // Arrange
        $order = $this->order([[$this->bagSize(), '300']]);
        $line = $order->items()->sole();

        // Act
        $response = $this->manage($order, [$line->id => ['quantity' => '200', 'unit_price' => '0.500']]);

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('lines');
        $this->assertSame('1.100', (string) $line->refresh()->unit_price);
    }

    public function test_errors_come_back_under_each_line_s_own_id(): void
    {
        // Arrange — three lines drawn; the middle one is weighed by the kilo, the last has 50
        // recorded missing.
        $first = $this->bagSize('أ');
        $weighed = $this->bagSize('ب', null, PricingUnit::Piece, PricingUnit::Kilogram);
        $third = $this->bagSize('ج');
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $first, '1000');
        $this->shelve($warehouse, $weighed, '200');
        $this->shelve($warehouse, $third, '1000');
        $order = $this->order([[$first, '100'], [$weighed, '1000'], [$third, '300']]);
        [$a, $b, $c] = $order->items()->get()->all();
        $order = $this->drawn($order, $warehouse, [TransitionFields::stockQuantityKey($b) => '50']);
        $c->forceFill(['shortage_quantity' => '50.000'])->save();

        // Act — the weighed line without its weight, the last below what it is missing.
        $response = $this->manage($order, [
            $b->id => ['quantity' => '900'],
            $c->id => ['quantity' => '40'],
        ]);

        // Assert — each under its own line, nothing under the first, and nothing moved.
        $response->assertStatus(422)->assertJsonValidationErrors([
            ManageLineFields::stockQuantityKey($b),
            ManageLineFields::quantityKey($c),
        ]);
        $this->assertArrayNotHasKey(ManageLineFields::quantityKey($a), (array) $response->json('errors'));
        $this->assertSame('1000.000', (string) $b->refresh()->quantity);
        $this->assertSame('300.000', (string) $c->refresh()->quantity);
    }

    public function test_a_restored_order_s_draw_cannot_move_and_says_why(): void
    {
        // Arrange
        $size = $this->bagSize();
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '1000');
        $order = $this->drawn($this->order([[$size, '300']]), $warehouse);
        $order->forceFill(['stock_redrawn_at' => now()])->save();
        $line = $order->items()->sole();

        // Act
        $quantity = $this->fieldOf($this->described($order), ManageLineFields::quantityKey($line));

        // Assert
        $this->assertTrue($quantity['locked']);
        $this->assertStringContainsString('أُعيدت إليه', (string) $quantity['lock_reason']);
    }

    // ─────────────────────────── the record ───────────────────────────

    public function test_one_record_per_changed_line_reaches_the_order_s_history(): void
    {
        // Arrange
        $first = $this->bagSize('أ');
        $second = $this->bagSize('ب');
        $third = $this->bagSize('ج');
        $order = $this->order([[$first, '100'], [$second, '200'], [$third, '300']]);
        [$a, $b] = $order->items()->get()->all();

        // Act
        $saved = $this->manage($order, [$a->id => ['quantity' => '150'], $b->id => ['quantity' => '250']]);
        $logs = $this->withHeaders($this->manager())->getJson("/api/v1/orders/{$order->id}/logs");

        // Assert — two rows, on the order and in its history, and none for the untouched line.
        $saved->assertOk()->assertJsonCount(2, 'data.line_edits');
        $this->assertSame(2, OrderLineEdit::query()->where('order_id', $order->id)->count());
        $logs->assertOk();
        $subjects = array_column((array) $logs->json('data'), 'subject_type');
        $this->assertSame(2, count(array_keys($subjects, 'order_line_edit', true)));
    }

    public function test_a_record_is_never_rewritten(): void
    {
        // Arrange
        $edit = OrderLineEdit::factory()->create();

        // Act / Assert
        $this->expectException(\LogicException::class);
        $edit->forceFill(['new_quantity' => '1.000'])->save();
    }

    public function test_an_order_on_a_shortage_is_told_its_line_moved(): void
    {
        // Arrange
        Event::fake([OrderShortagesRecorded::class]);
        $order = $this->order([[$this->bagSize(), '300']], OrderStatus::Shortage);
        $line = $order->items()->sole();

        // Act
        $this->manage($order, [$line->id => ['quantity' => '400']])->assertOk();

        // Assert
        Event::assertDispatched(OrderShortagesRecorded::class);
    }

    // ─────────────────────────── review fixes ───────────────────────────

    public function test_a_weighed_line_cut_before_the_press_takes_a_new_weight_not_the_old_one(): void
    {
        // Arrange — 1,000 bags weighed out at 50 kg at the handover.
        $size = $this->bagSize('25*35', null, PricingUnit::Piece, PricingUnit::Kilogram);
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '200');
        $order = $this->order([[$size, '1000']]);
        $line = $order->items()->sole();
        $order = $this->drawn($order, $warehouse, [TransitionFields::stockQuantityKey($line) => '50']);

        // Act — cut to 500 with the old weight sent back, as a pre-filled box would send it.
        $described = $this->described($order);
        $refused = $this->manage($order, [$line->id => ['quantity' => '500', 'stock_quantity' => '50']]);

        // Assert — the box says it empties with the quantity, and the old figure is refused.
        $weight = $this->fieldOf($described, ManageLineFields::stockQuantityKey($line));
        $this->assertSame(ManageLineFields::quantityKey($line), $weight['reset_with']);
        $refused->assertStatus(422)->assertJsonValidationErrors(ManageLineFields::stockQuantityKey($line));
        $this->assertSame('150.000', $this->balanceOf($warehouse, $size));

        // Act — with the weight of 500 bags.
        $this->manage($order, [$line->id => ['quantity' => '500', 'stock_quantity' => '25']])->assertOk();

        // Assert — 25 kg back on the plain shelf, and the line costed on 25.
        $line->refresh();
        $this->assertSame('175.000', $this->balanceOf($warehouse, $size));
        $this->assertSame('25.000', (string) $line->warehouse_quantity);
        $this->assertSame('50.00', (string) $line->material_cost);
        $this->assertSame('500.000', (string) $line->quantity);
    }

    public function test_a_save_built_on_a_stale_screen_is_refused(): void
    {
        // Arrange — the screen opens, then somebody else corrects the weight.
        $size = $this->bagSize('25*35', null, PricingUnit::Piece, PricingUnit::Kilogram);
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '200');
        $order = $this->order([[$size, '1000']]);
        $line = $order->items()->sole();
        $order = $this->drawn($order, $warehouse, [TransitionFields::stockQuantityKey($line) => '50']);
        $opened = (string) $this->described($order)['version'];
        $this->manage($order, [$line->id => ['stock_quantity' => '48']])->assertOk();

        // Act — the first screen saves what it was drawn with.
        $response = $this->manage($order, [$line->id => ['stock_quantity' => '50']], version: $opened);

        // Assert — refused, and the other person's correction stands.
        $response->assertStatus(422)->assertJsonValidationErrors('version');
        $this->assertSame('48.000', (string) $line->refresh()->warehouse_quantity);
    }

    public function test_an_outsourced_line_s_default_rate_costs_follow_its_quantity(): void
    {
        // Arrange — an outsourced line costed at "Ready": 0.500 a piece from the vendor, and a default
        // overhead of 0.100 a piece applied to every line.
        $size = $this->bagSize('وسيط', ProductCategory::factory()->outsourced()->create());
        $order = $this->order([[$size, '300']], OrderStatus::Ready, ['ready_at' => now()]);
        $line = $order->items()->sole();
        ProductionCostEntry::factory()->forItem($line)->create([
            'cost_type' => ManufacturingCostType::Overhead,
            'quantity' => '300.000',
            'rate' => '0.100',
            'amount' => '30.00',
        ]);
        $line->forceFill([
            'unit_cost' => '0.500',
            'outsourcing_cost' => '150.00',
            'overhead_cost' => '30.00',
            'cogs' => '180.00',
        ])->save();
        $order->forceFill(['total_cogs' => '180.00'])->save();

        // Act
        $this->manage($order, [$line->id => ['quantity' => '600']])->assertOk();

        // Assert
        $line->refresh();
        $this->assertSame('300.00', (string) $line->outsourcing_cost);
        $this->assertSame('60.00', (string) $line->overhead_cost);
        $this->assertSame('360.00', (string) $line->cogs);
        $this->cogsAddUp($order);
    }

    /**
     * @return array<string, array{0: string}>
     */
    public static function figuresNoColumnCanTake(): array
    {
        return [
            'an exponent' => ['2e1'],
            'too large' => ['99999999999'],
            'four decimals' => ['20.12345'],
            'a sign' => ['-5'],
        ];
    }

    #[DataProvider('figuresNoColumnCanTake')]
    public function test_a_figure_no_column_can_take_is_refused_under_its_box(string $figure): void
    {
        // Arrange — plain bags sold by the kilo.
        $size = $this->bagSize('سادة', $this->plain(), PricingUnit::Kilogram, PricingUnit::Kilogram, '9.000');
        $order = $this->order([[$size, '12.5']]);
        $line = $order->items()->sole();

        // Act
        $response = $this->manage($order, [$line->id => ['quantity' => $figure]]);

        // Assert — a 422 under the box, never a 500, and nothing written.
        $response->assertStatus(422)->assertJsonValidationErrors(ManageLineFields::quantityKey($line));
        $this->assertSame('12.500', (string) $line->refresh()->quantity);
    }

    public function test_a_line_id_written_another_way_is_refused(): void
    {
        // Arrange
        $order = $this->order([[$this->bagSize(), '300']]);
        $line = $order->items()->sole();

        // Act
        $response = $this->manage($order, ['0'.$line->id => ['quantity' => '200']]);

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('lines');
        $this->assertSame('300.000', (string) $line->refresh()->quantity);
    }

    public function test_an_archived_product_locks_its_quantity_but_not_its_weight(): void
    {
        // Arrange — printed bags weighed out at 50 kg, then the product archived.
        $size = $this->bagSize('25*35', null, PricingUnit::Piece, PricingUnit::Kilogram);
        $warehouse = Warehouse::factory()->create();
        $this->shelve($warehouse, $size, '200');
        $order = $this->order([[$size, '1000']]);
        $line = $order->items()->sole();
        $order = $this->drawn($order, $warehouse, [TransitionFields::stockQuantityKey($line) => '50']);
        $size->product->delete();

        // Act
        $described = $this->described($order);
        $refused = $this->manage($order, [$line->id => ['quantity' => '900']]);
        $corrected = $this->manage($order, [$line->id => ['stock_quantity' => '49']]);

        // Assert
        $quantity = $this->fieldOf($described, ManageLineFields::quantityKey($line));
        $this->assertTrue($quantity['locked']);
        $this->assertSame(ManageLineFields::PRODUCT_ARCHIVED, $quantity['lock_reason']);
        $refused->assertStatus(422)->assertJsonValidationErrors(ManageLineFields::quantityKey($line));
        $corrected->assertOk();
        $this->assertSame('151.000', $this->balanceOf($warehouse, $size));
    }

    public function test_an_archived_plain_product_is_still_read_as_plain(): void
    {
        // Arrange — plain bags on an order past the press, their product archived since.
        $size = $this->bagSize('سادة', $this->plain());
        $order = $this->order([[$size, '300']], OrderStatus::Printing);
        $line = $order->items()->sole();
        $size->product->delete();

        // Act
        $quantity = $this->fieldOf($this->described($order), ManageLineFields::quantityKey($line));

        // Assert — locked for the archive, not mistaken for printed bags.
        $this->assertSame(ManageLineFields::PRODUCT_ARCHIVED, $quantity['lock_reason']);
    }

    /**
     * @return array<string, array{0: OrderStatus, 1: string|null}>
     */
    public static function whereTheParcelIs(): array
    {
        return [
            'returned, with the courier' => [OrderStatus::ReturnedCourier, ManageLineFields::WITH_THE_COURIER],
            'returned, with the carrier' => [OrderStatus::ReturnedCarrier, ManageLineFields::AT_THE_CARRIER],
            'back at the office' => [OrderStatus::ReturnedOffice, null],
            'going out again' => [OrderStatus::Resend, null],
        ];
    }

    #[DataProvider('whereTheParcelIs')]
    public function test_the_total_is_locked_while_a_courier_holds_the_parcel(OrderStatus $status, ?string $lock): void
    {
        // Arrange — plain bags, so the press says nothing about their quantity.
        $order = $this->order([[$this->bagSize('سادة', $this->plain()), '300']], $status);
        $line = $order->items()->sole();

        // Act
        $quantity = $this->fieldOf($this->described($order), ManageLineFields::quantityKey($line));

        // Assert
        $this->assertSame($lock, $quantity['lock_reason']);
        $this->assertSame($lock !== null, $quantity['locked']);
    }

    public function test_resend_with_a_nawris_parcel_still_open_is_locked(): void
    {
        // Arrange
        $order = $this->order([[$this->bagSize('سادة', $this->plain()), '300']], OrderStatus::Resend);
        $line = $order->items()->sole();
        NawrisParcelOrder::factory()->create(['order_id' => $order->getKey()]);

        // Act
        $quantity = $this->fieldOf($this->described($order), ManageLineFields::quantityKey($line));

        // Assert
        $this->assertSame(ManageLineFields::AT_THE_CARRIER, $quantity['lock_reason']);
    }

    // ─────────────────────────── helpers: deals and the fund ───────────────────────────

    /** What stands for this order in the fund's treasury, of one type. */
    private function standing(Order $order, CashEntryType $type): string
    {
        $sum = InvestmentCashEntry::query()
            ->where('source_type', 'order')
            ->where('source_id', $order->id)
            ->where('type', $type)
            ->whereDoesntHave('reversedBy')
            ->sum('amount');

        return number_format((float) $sum, 2, '.', '');
    }

    /**
     * @param  array<string, string>  $headers
     */
    private function fundedArrival(
        array $headers,
        ProductVariant $size,
        Warehouse $warehouse,
        string $kilos,
        string $unitCost,
        string $printingSalePrice,
    ): InvestorDeal {
        $purchase = PurchaseOrder::factory()->create([
            'warehouse_id' => $warehouse->getKey(),
            'status' => PurchaseOrderStatus::New,
        ]);

        PurchaseOrderItem::factory()->forOrder($purchase)->create([
            'stock_item_id' => $size->stock_item_id,
            'quantity_ordered' => $kilos,
            'base_total_cost' => bcmul($kilos, $unitCost, 2),
            'base_unit_cost' => $unitCost,
            'allocated_additional_cost' => '0.00',
            'final_unit_cost' => $unitCost,
            'final_total_cost' => bcmul($kilos, $unitCost, 2),
        ]);

        $this->withHeaders($headers)->postJson("/api/v1/purchase-orders/{$purchase->id}/investor-funding", [
            'investor_profit_share_percent' => 50,
            'printing_sale_price' => $printingSalePrice,
            'investors' => [
                ['investor_id' => $this->investorHolding('5000.00')->getKey(), 'amount' => '1000.00'],
                ['investor_id' => $this->investorHolding('5000.00')->getKey(), 'amount' => '1000.00'],
            ],
        ])->assertCreated();

        $this->withHeaders($headers)->postJson(
            "/api/v1/purchase-orders/{$purchase->id}/arrivals",
            ['items' => [['stock_item_id' => $size->stock_item_id, 'quantity' => $kilos]]],
        )->assertCreated();

        return InvestorDeal::query()->where('purchase_order_id', $purchase->id)->firstOrFail();
    }

    private function investorHolding(string $amount): Investor
    {
        $investor = Investor::factory()->create();

        app(InvestorService::class)->recordWalletEntry(
            new WalletEntryData(
                investorId: (int) $investor->getKey(),
                type: WalletEntryType::Deposit,
                amount: $amount,
                method: 'cash',
            ),
            null,
        );

        return $investor;
    }

    private function paidTo(InvestorDeal $deal): string
    {
        return (string) InvestorWalletEntry::query()
            ->where('investor_deal_id', $deal->getKey())
            ->where('type', WalletEntryType::Profit->value)
            ->whereDoesntHave('reversedBy')
            ->sum('amount');
    }
}
