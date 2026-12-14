<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Order\Actions\ReinstateCancelledOrder;
use App\Domain\Order\Actions\UndoOrderDelivery;
use App\Domain\Order\Actions\UnsettleOrder;
use App\Domain\Order\Enums\ManufacturingCostType;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\ManufacturingCostRate;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderPayment;
use App\Domain\Order\Models\OrderStatusTransition;
use App\Domain\Order\Models\ProductionCostEntry;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Permission;
use Tests\Support\GivesPrintableArtwork;
use Tests\Support\SellsAtTheCounter;
use Tests\Support\WalksPastIntake;
use Tests\TestCase;

/**
 * The groundwork for «تراجع عن الحالة» — Docs/orders/ORDER-STATUS-UNDO.md §٣٫١ and §٧٫١.
 *
 * > **Every move writes what it did onto its timeline row, and every undo names the move it took
 * > back, so the history can be walked backwards one standing move at a time.**
 *
 * Arrange - Act - Assert throughout.
 */
class OrderStatusTransitionEffectsTest extends TestCase
{
    use GivesPrintableArtwork;
    use RefreshDatabase;
    use SellsAtTheCounter;
    use WalksPastIntake;

    /** @var array<string, string> */
    private array $headers;

    private User $foreman;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }

        $this->foreman = User::factory()->create();
        $this->foreman->givePermissionTo([
            PermissionName::ViewOrders->value,
            PermissionName::ManageOrders->value,
            PermissionName::MoveOrderToReadyToPrint->value,
            PermissionName::MoveOrderToPrinting->value,
            PermissionName::MoveOrderToReady->value,
            PermissionName::MoveOrderToDesigning->value,
            PermissionName::MoveOrderToPreparing->value,
            PermissionName::ManageInventory->value,
        ]);

        $this->headers = ['Authorization' => 'Bearer '.$this->foreman->createToken('test')->plainTextToken];
    }

    /**
     * An order of one 40-bag line, at «بانتظار التجهيز» and ready to draw off a stocked shelf.
     *
     * @return array{Order, OrderItem, Warehouse, Product}
     */
    private function preparedOrder(): array
    {
        $product = Product::factory()->create();
        $variant = ProductVariant::factory()->create(['product_id' => $product->id]);
        $warehouse = Warehouse::factory()->create();

        $this->withHeaders($this->headers)->postJson('/api/v1/stock-movements/arrivals', [
            'stock_item_id' => $variant->stock_item_id, 'to_warehouse_id' => $warehouse->id,
            'quantity' => 100, 'unit_cost' => 4,
        ])->assertCreated();

        $order = Order::factory()->create();
        $item = OrderItem::factory()->for($order)->create([
            'product_id' => $product->id, 'product_variant_id' => $variant->id, 'quantity' => '40',
        ]);

        $this->walkPastIntake($order, OrderStatus::ReadyToPrint);

        return [$order->refresh(), $item, $warehouse, $product];
    }

    /** @param  array<string, mixed>  $fields */
    private function move(Order $order, OrderStatus $to, array $fields = []): void
    {
        $this->withHeaders($this->headers)->postJson("/api/v1/orders/{$order->id}/status", array_filter([
            'status' => $to->value,
            'fields' => $fields,
        ]))->assertOk();
    }

    private function lastRowInto(Order $order, OrderStatus $to): OrderStatusTransition
    {
        return OrderStatusTransition::query()
            ->where('order_id', $order->id)
            ->where('to_status', $to->value)
            ->latest('id')
            ->firstOrFail();
    }

    // ─────────────────────────────── what a move did ──────────────────────────────────

    public function test_the_draw_at_ready_to_print_is_written_on_its_row(): void
    {
        // Arrange
        [$order, $item, $warehouse] = $this->preparedOrder();

        // Act
        $this->move($order, OrderStatus::ReadyToPrint, ['warehouse_id' => $warehouse->id]);

        // Assert
        $effects = $this->lastRowInto($order, OrderStatus::ReadyToPrint)->transitionEffects();
        $this->assertNotNull($effects);
        $this->assertTrue($effects->didDrawStock());
        $this->assertSame([(int) $item->id => null], $effects->warehouseQuantitiesBefore());

        $before = $effects->columnsBefore();
        $this->assertArrayHasKey('ready_to_print_at', $before);
        $this->assertNull($before['stock_deducted_at']);
        $this->assertNull($before['fulfillment_warehouse_id']);
    }

    public function test_a_second_visit_to_ready_to_print_draws_nothing_and_its_row_says_so(): void
    {
        // Arrange — drawn once, then sent back through design.
        [$order, , $warehouse] = $this->preparedOrder();
        $this->move($order, OrderStatus::ReadyToPrint, ['warehouse_id' => $warehouse->id]);
        $this->move($order, OrderStatus::Designing);
        $this->givePrintableArtwork($order);
        $this->move($order, OrderStatus::Preparing, ['approve_design' => true]);

        // Act
        $this->move($order, OrderStatus::ReadyToPrint);

        // Assert
        $rows = OrderStatusTransition::query()
            ->where('order_id', $order->id)
            ->where('to_status', OrderStatus::ReadyToPrint->value)
            ->orderBy('id')
            ->get();

        $this->assertCount(2, $rows);
        $this->assertTrue($rows[0]->transitionEffects()?->didDrawStock());
        $this->assertFalse($rows[1]->transitionEffects()?->didDrawStock());
    }

    public function test_the_move_into_preparing_names_the_design_it_approved(): void
    {
        // Arrange
        [$order, , $warehouse] = $this->preparedOrder();
        $this->move($order, OrderStatus::ReadyToPrint, ['warehouse_id' => $warehouse->id]);
        $this->move($order, OrderStatus::Designing);
        $this->givePrintableArtwork($order);
        $proposed = $order->unsetRelation('designs')->designForPress();

        // Act
        $this->move($order, OrderStatus::Preparing, ['approve_design' => true]);

        // Assert
        $this->assertSame(
            (int) $proposed?->id,
            $this->lastRowInto($order, OrderStatus::Preparing)->transitionEffects()?->approvedDesignId(),
        );
    }

    public function test_the_first_ready_names_the_production_costs_it_booked(): void
    {
        // Arrange
        [$order, , $warehouse, $product] = $this->preparedOrder();
        ManufacturingCostRate::factory()->create([
            'product_id' => $product->id,
            'cost_type' => ManufacturingCostType::Labor,
            'rate_per_unit' => '0.500',
        ]);
        $this->move($order, OrderStatus::ReadyToPrint, ['warehouse_id' => $warehouse->id]);
        $this->givePrintableArtwork($order);
        $this->move($order, OrderStatus::Printing);

        // Act
        $this->move($order, OrderStatus::Ready);

        // Assert
        $booked = ProductionCostEntry::query()->where('order_id', $order->id)->pluck('id')
            ->map(fn ($id): int => (int) $id)->all();

        $this->assertNotEmpty($booked);
        $this->assertSame(
            $booked,
            $this->lastRowInto($order, OrderStatus::Ready)->transitionEffects()?->productionCostEntryIds(),
        );
    }

    public function test_money_taken_with_the_move_is_named_on_its_row(): void
    {
        // Arrange — an instant sale is handed over with the cash in the same tap.
        $this->registerPermissions();
        $branch = $this->counterBranch();
        $this->branchAccounts($branch);
        [$product, $variant] = $this->plainProduct('10.000');
        $this->stockUp($branch->default_warehouse_id, $variant, '20');
        $employee = $this->branchEmployee($branch);
        $order = $this->takeInstantOrder($branch, $employee, $product, $variant, 15);

        // Act
        $this->withHeaders($this->headersFor($employee))->postJson("/api/v1/orders/{$order->id}/status", [
            'status' => OrderStatus::Delivered->value,
            'fields' => ['payment_amount' => 150, 'payment_method' => 'cash'],
        ])->assertOk();

        // Assert
        $payment = OrderPayment::query()->where('order_id', $order->id)->sole();
        $this->assertSame(
            (int) $payment->id,
            $this->lastRowInto($order, OrderStatus::Delivered)->transitionEffects()?->paymentId(),
        );
    }

    public function test_a_row_written_before_effects_existed_reads_as_unknown(): void
    {
        // Arrange
        $row = OrderStatusTransition::factory()->create();

        // Act + Assert
        $this->assertNull($row->refresh()->transitionEffects());
    }

    // ─────────────────────────── undos name what they took back ───────────────────────

    public function test_an_unsettlement_and_then_an_undone_delivery_each_name_their_move(): void
    {
        // Arrange — collected at the office, then settled.
        $order = Order::factory()->create(['status' => OrderStatus::Settled, 'settled_at' => now(), 'delivered_at' => now()]);
        OrderItem::factory()->create(['order_id' => $order->id]);
        $delivery = OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::OfficePickup, 'to_status' => OrderStatus::Delivered,
        ]);
        $settlement = OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::Delivered, 'to_status' => OrderStatus::Settled,
        ]);

        // Act
        app(UnsettleOrder::class)($order, 'سُوّيت خطأً', $this->foreman);
        app(UndoOrderDelivery::class)($order->refresh(), 'سُلّمت خطأً', $this->foreman);

        // Assert
        $order->refresh();
        $this->assertSame(OrderStatus::OfficePickup, $order->status);

        $undos = OrderStatusTransition::query()->where('order_id', $order->id)
            ->whereNotNull('undoes_transition_id')->orderBy('id')->get();

        $this->assertSame([(int) $settlement->id, (int) $delivery->id], $undos->pluck('undoes_transition_id')->map(fn ($id) => (int) $id)->all());
        $this->assertSame([], $order->liveTransitions());
    }

    public function test_a_reinstated_cancellation_names_the_cancellation(): void
    {
        // Arrange
        $order = Order::factory()->create(['status' => OrderStatus::Cancelled, 'cancelled_at' => now()]);
        $cancellation = OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::Printing, 'to_status' => OrderStatus::Cancelled,
        ]);

        // Act
        app(ReinstateCancelledOrder::class)($order, null, $this->foreman);

        // Assert
        $undo = OrderStatusTransition::query()->where('order_id', $order->id)->latest('id')->firstOrFail();
        $this->assertSame((int) $cancellation->id, (int) $undo->undoes_transition_id);
        $this->assertSame(OrderStatus::Printing, $order->refresh()->status);
    }

    // ──────────────────────────────── the walk itself ──────────────────────────────────

    public function test_the_live_history_drops_each_undo_with_the_move_it_took_back(): void
    {
        // Arrange — printing, ready, then the move to ready taken back.
        $order = Order::factory()->create(['status' => OrderStatus::Printing]);
        $toPrinting = OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::ReadyToPrint, 'to_status' => OrderStatus::Printing,
        ]);
        $toReady = OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::Printing, 'to_status' => OrderStatus::Ready,
        ]);
        OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::Ready, 'to_status' => OrderStatus::Printing,
            'undoes_transition_id' => $toReady->id,
        ]);

        // Act
        $live = $order->refresh()->liveTransitions();

        // Assert — the next undo would take back the move into «قيد الطباعة», not walk forward.
        $this->assertSame([(int) $toPrinting->id], array_map(fn ($row): int => (int) $row->id, $live));
        $this->assertSame(OrderStatus::ReadyToPrint, $order->liveMoveInto(OrderStatus::Printing)?->from_status);
    }

    public function test_the_migration_pairs_past_undos_with_the_moves_they_took_back(): void
    {
        // Arrange — rows written before the column existed: delivered, settled, unsettled,
        // delivery undone; and a cancellation reinstated on a second order.
        $order = Order::factory()->create(['status' => OrderStatus::OfficePickup]);
        $row = fn (OrderStatus $from, OrderStatus $to) => OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => $from, 'to_status' => $to,
        ]);
        $delivered = $row(OrderStatus::OfficePickup, OrderStatus::Delivered);
        $settled = $row(OrderStatus::Delivered, OrderStatus::Settled);
        $unsettled = $row(OrderStatus::Settled, OrderStatus::Delivered);
        $undelivered = $row(OrderStatus::Delivered, OrderStatus::OfficePickup);

        $other = Order::factory()->create(['status' => OrderStatus::Printing]);
        $cancelled = OrderStatusTransition::factory()->create([
            'order_id' => $other->id, 'from_status' => OrderStatus::Printing, 'to_status' => OrderStatus::Cancelled,
        ]);
        $reinstated = OrderStatusTransition::factory()->create([
            'order_id' => $other->id, 'from_status' => OrderStatus::Cancelled, 'to_status' => OrderStatus::Printing,
        ]);

        $migration = require database_path('migrations/2026_11_30_100000_add_undo_columns_to_order_status_transitions_table.php');

        // Act
        (fn () => $this->linkPastUndos())->call($migration);

        // Assert
        $this->assertSame((int) $settled->id, (int) $unsettled->refresh()->undoes_transition_id);
        $this->assertSame((int) $delivered->id, (int) $undelivered->refresh()->undoes_transition_id);
        $this->assertSame((int) $cancelled->id, (int) $reinstated->refresh()->undoes_transition_id);
        $this->assertNull($settled->refresh()->undoes_transition_id);
    }
}
