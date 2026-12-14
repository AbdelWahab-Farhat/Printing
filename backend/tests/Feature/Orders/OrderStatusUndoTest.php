<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Inventory\Models\WarehouseStock;
use App\Domain\Notification\Enums\NotificationType;
use App\Domain\Notification\Models\Notification;
use App\Domain\Order\Enums\ManufacturingCostType;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\PaymentMethod;
use App\Domain\Order\Enums\UndeliveredDisposition;
use App\Domain\Order\Exceptions\OrderStatusUndoRefused;
use App\Domain\Order\Models\ManufacturingCostRate;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderPayment;
use App\Domain\Order\Models\OrderStatusTransition;
use App\Domain\Order\Models\ProductionCostEntry;
use App\Domain\Shortage\Models\Shortage;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\Support\GivesPrintableArtwork;
use Tests\Support\WalksPastIntake;
use Tests\TestCase;

/**
 * «تراجع عن الحالة» — Docs/orders/ORDER-STATUS-UNDO.md.
 *
 * > **One step back from wherever the order stands, reversing what that step did — stock to its
 * > layers, money out of the ledger, costs off the books — and asking, never assuming, whatever
 * > only the person at the counter knows.**
 *
 * Arrange - Act - Assert throughout.
 */
class OrderStatusUndoTest extends TestCase
{
    use GivesPrintableArtwork;
    use RefreshDatabase;
    use WalksPastIntake;

    private User $foreman;

    /** @var array<string, string> */
    private array $headers;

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
            PermissionName::MoveOrderToAwaitingDeposit->value,
            PermissionName::MoveOrderToDepositPaid->value,
            PermissionName::RecordOrderPayments->value,
            PermissionName::ReverseOrderPayments->value,
            PermissionName::ManageInventory->value,
            PermissionName::UndoOrderStatus->value,
        ]);

        $this->headers = ['Authorization' => 'Bearer '.$this->foreman->createToken('test')->plainTextToken];
    }

    /**
     * One 40-bag line on a shelf of 100, drawn at «جاهزة للطباعة».
     *
     * @return array{Order, OrderItem, Warehouse, ProductVariant, Product}
     */
    private function drawnOrder(): array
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
        $this->move($order, OrderStatus::ReadyToPrint, ['warehouse_id' => $warehouse->id]);

        return [$order->refresh(), $item->refresh(), $warehouse, $variant, $product];
    }

    /** @param  array<string, mixed>  $fields */
    private function move(Order $order, OrderStatus $to, array $fields = []): void
    {
        if ($to === OrderStatus::Printing) {
            $this->givePrintableArtwork($order);
        }

        $this->withHeaders($this->headers)->postJson("/api/v1/orders/{$order->id}/status", array_filter([
            'status' => $to->value,
            'fields' => $fields,
        ]))->assertOk();
    }

    /** @param  array<string, mixed>  $answers */
    private function undo(Order $order, array $answers = [], ?array $headers = null): TestResponse
    {
        return $this->withHeaders($headers ?? $this->headers)->postJson("/api/v1/orders/{$order->id}/undo-status", [
            'reason' => 'خطأ في الضغط',
            'from_status' => $order->refresh()->status->value,
            'answers' => $answers,
        ]);
    }

    private function preview(Order $order): TestResponse
    {
        return $this->withHeaders($this->headers)->getJson("/api/v1/orders/{$order->id}/undo-status");
    }

    private function shelf(Warehouse $warehouse, ProductVariant $variant): string
    {
        return (string) WarehouseStock::query()
            ->where('warehouse_id', $warehouse->id)
            ->where('stock_item_id', $variant->stock_item_id)
            ->value('quantity');
    }

    // ─────────────────────────── «جاهزة للطباعة»: the owner's example ──────────────────────

    public function test_undoing_ready_to_print_puts_the_draw_back_on_the_shelf(): void
    {
        // Arrange
        [$order, $item, $warehouse, $variant] = $this->drawnOrder();
        $this->assertSame('60.000', $this->shelf($warehouse, $variant));

        // Act
        $response = $this->undo($order);

        // Assert
        $response->assertOk()->assertJsonPath('data.status', OrderStatus::Preparing->value);

        $order->refresh();
        $this->assertSame('100.000', $this->shelf($warehouse, $variant));
        $this->assertNull($order->stock_deducted_at);
        $this->assertNull($order->fulfillment_warehouse_id);
        $this->assertNull($item->refresh()->fulfillment_stock_movement_id);
        $this->assertNull($item->warehouse_quantity);

        $undo = OrderStatusTransition::query()->where('order_id', $order->id)->latest('id')->firstOrFail();
        $this->assertSame(OrderStatus::ReadyToPrint, $undo->from_status);
        $this->assertNotNull($undo->undoes_transition_id);
    }

    public function test_after_an_undo_the_next_ready_to_print_draws_again(): void
    {
        // Arrange
        [$order, , $warehouse, $variant] = $this->drawnOrder();
        $this->undo($order)->assertOk();

        // Act
        $this->move($order, OrderStatus::ReadyToPrint, ['warehouse_id' => $warehouse->id]);

        // Assert
        $this->assertSame('60.000', $this->shelf($warehouse, $variant));
        $this->assertNotNull($order->refresh()->stock_deducted_at);
    }

    public function test_after_the_press_it_asks_how_many_were_printed_and_scraps_them(): void
    {
        // Arrange — printed, then the first undo takes it back to «جاهزة للطباعة».
        [$order, $item, $warehouse, $variant] = $this->drawnOrder();
        $this->move($order, OrderStatus::Printing);
        $this->undo($order)->assertOk();
        $this->assertSame(OrderStatus::ReadyToPrint, $order->refresh()->status);

        // Act — unanswered, then answered: 10 of the 40 were printed.
        $unanswered = $this->undo($order);
        $answered = $this->undo($order, ['printed' => [(string) $item->id => '10']]);

        // Assert
        $unanswered->assertStatus(422)->assertJsonValidationErrors("answers.printed.{$item->id}");
        $answered->assertOk()->assertJsonPath('data.status', OrderStatus::Preparing->value);

        $this->assertSame('90.000', $this->shelf($warehouse, $variant), 'the printed 10 stay off the shelf');
        $this->assertSame(1, ProductionCostEntry::query()
            ->where('order_id', $order->id)->where('cost_type', ManufacturingCostType::ScrapLoss->value)->count());
    }

    public function test_a_scrap_marked_as_a_mistake_comes_back_and_one_kept_stays_lost(): void
    {
        // Arrange — two scraps of 5 on a drawn order.
        [$order, $item, $warehouse, $variant] = $this->drawnOrder();

        foreach ([1, 2] as $_) {
            $this->withHeaders($this->headers)->postJson("/api/v1/orders/{$order->id}/items/{$item->id}/scrap", [
                'quantity' => '5', 'notes' => 'تلف',
            ])->assertCreated();
        }

        [$mistake, $real] = ProductionCostEntry::query()->where('order_id', $order->id)->orderBy('id')->get()->all();
        $this->assertSame('50.000', $this->shelf($warehouse, $variant));

        // Act
        $response = $this->undo($order, ['scrap' => [
            (string) $mistake->id => 'reverse',
            (string) $real->id => 'keep',
        ]]);

        // Assert — the draw (40) and the mistaken scrap (5) are back; the real one is not.
        $response->assertOk();
        $this->assertSame('95.000', $this->shelf($warehouse, $variant));
        $this->assertTrue($mistake->refresh()->isReversed());
        $this->assertFalse($real->refresh()->isReversed());
    }

    public function test_the_preview_says_what_will_happen_and_writes_nothing(): void
    {
        // Arrange
        [$order, , $warehouse, $variant] = $this->drawnOrder();

        // Act
        $response = $this->preview($order);

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.to', OrderStatus::Preparing->value)
            ->assertJsonPath('data.refusal', null)
            ->assertJsonPath('data.questions', []);
        $this->assertNotEmpty($response->json('data.effects'));
        $this->assertSame('60.000', $this->shelf($warehouse, $variant));
        $this->assertSame(OrderStatus::ReadyToPrint, $order->refresh()->status);
    }

    // ───────────────────────────────────── «جاهزة» ─────────────────────────────────────────

    public function test_undoing_ready_takes_the_production_costs_off_and_the_next_ready_books_them_again(): void
    {
        // Arrange
        [$order, , , , $product] = $this->drawnOrder();
        ManufacturingCostRate::factory()->create([
            'product_id' => $product->id, 'cost_type' => ManufacturingCostType::Labor, 'rate_per_unit' => '0.500',
        ]);
        $this->move($order, OrderStatus::Printing);
        $this->move($order, OrderStatus::Ready);
        $booked = ProductionCostEntry::query()->where('order_id', $order->id)->firstOrFail();

        // Act
        $this->undo($order)->assertOk()->assertJsonPath('data.status', OrderStatus::Printing->value);

        // Assert
        $this->assertTrue($booked->refresh()->isReversed());
        $this->assertNull($order->refresh()->ready_at);

        $this->move($order, OrderStatus::Ready);
        $this->assertSame(1, ProductionCostEntry::query()
            ->where('order_id', $order->id)->whereNull('reverses_entry_id')->whereDoesntHave('reversal')->count());
    }

    // ───────────────────────────────────── money ───────────────────────────────────────────

    public function test_undoing_deposit_paid_reverses_the_deposit_the_move_recorded(): void
    {
        // Arrange
        $order = Order::factory()->status(OrderStatus::New)->create(['grand_total' => '1000.00', 'stock_deducted_at' => now()]);
        $this->move($order, OrderStatus::AwaitingDeposit, ['deposit_amount' => '250', 'deposit_method' => PaymentMethod::Cash->value]);
        $this->move($order, OrderStatus::DepositPaid, ['payment_amount' => '250', 'payment_method' => PaymentMethod::Cash->value]);
        $deposit = OrderPayment::query()->where('order_id', $order->id)->sole();

        // Act
        $response = $this->undo($order);

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.status', OrderStatus::AwaitingDeposit->value)
            ->assertJsonPath('data.paid_amount', '0.00');
        $this->assertTrue($deposit->refresh()->isReversed());
        $this->assertNull($order->refresh()->deposit_payment_id);
        $this->assertNull($order->deposit_paid_at);
    }

    public function test_a_confirmed_deposit_is_refused_until_the_tick_is_removed(): void
    {
        // Arrange
        $order = Order::factory()->status(OrderStatus::New)->create(['grand_total' => '1000.00', 'stock_deducted_at' => now()]);
        $this->move($order, OrderStatus::AwaitingDeposit, ['deposit_amount' => '250', 'deposit_method' => PaymentMethod::Cash->value]);
        $this->move($order, OrderStatus::DepositPaid, ['payment_amount' => '250', 'payment_method' => PaymentMethod::Cash->value]);
        $order->forceFill(['is_deposit_received' => true])->save();

        // Act
        $response = $this->undo($order);

        // Assert
        $response->assertStatus(422)->assertJsonPath('message', 'أكّد موظفٌ استلام هذا العربون — أزل التأكيد أولاً.');
        $this->assertSame(OrderStatus::DepositPaid, $order->refresh()->status);
    }

    public function test_money_taken_at_delivery_must_be_kept_or_reversed_by_name(): void
    {
        // Arrange — delivered at the office with 100 taken in the same tap.
        $order = Order::factory()->create(['status' => OrderStatus::Delivered, 'delivered_at' => now()]);
        OrderItem::factory()->for($order)->create();
        $payment = OrderPayment::factory()->for($order)->create(['amount' => '100.00']);
        OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::OfficePickup, 'to_status' => OrderStatus::Delivered,
            'effects' => ['payment_id' => $payment->id, 'columns_before' => ['delivered_at' => null]],
        ]);

        // Act
        $unanswered = $this->undo($order);
        $kept = $this->undo($order, ['payment' => 'keep']);

        // Assert
        $unanswered->assertStatus(422)->assertJsonValidationErrors('answers.payment');
        $kept->assertOk()->assertJsonPath('data.status', OrderStatus::OfficePickup->value);
        $this->assertFalse($payment->refresh()->isReversed());
    }

    // ───────────────────────────────── partial delivery ────────────────────────────────────

    public function test_a_partial_delivery_comes_back_whole_only_if_the_printed_bags_are_still_here(): void
    {
        // Arrange — 500 printed bags, 300 taken, 200 written off.
        $order = Order::factory()->create(['status' => OrderStatus::Delivered, 'delivered_at' => now()]);
        $item = OrderItem::factory()->for($order)->create([
            'quantity' => '500', 'unit_price' => '2.000',
            'undelivered_quantity' => '200', 'undelivered_disposition' => UndeliveredDisposition::WrittenOff,
        ]);
        $item->forceFill(['line_total' => $item->deriveLineTotal()])->save();
        $loss = ProductionCostEntry::factory()->create([
            'order_id' => $order->id, 'order_item_id' => $item->id,
            'cost_type' => ManufacturingCostType::DeliveryLoss, 'quantity' => '200', 'amount' => '200.00', 'rate' => null,
        ]);
        OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::OfficePickup, 'to_status' => OrderStatus::Delivered,
            'effects' => ['partial_delivery' => true, 'columns_before' => ['delivered_at' => null]],
        ]);

        // Act
        $gone = $this->undo($order, ['still_has_printed' => false]);
        $here = $this->undo($order, ['still_has_printed' => true]);

        // Assert
        $gone->assertStatus(422);
        $here->assertOk()->assertJsonPath('data.status', OrderStatus::OfficePickup->value);

        $item->refresh();
        $this->assertNull($item->undelivered_quantity);
        $this->assertSame('1000.00', (string) $item->line_total);
        $this->assertTrue($loss->refresh()->isReversed());
    }

    // ──────────────────────────────── shortages (decision ٨) ───────────────────────────────

    public function test_undoing_the_move_out_of_shortage_brings_back_what_was_typed_as_arrived(): void
    {
        // Arrange — 200 of 500 short, then «200 arrived» typed on the way to «بانتظار التجهيز».
        $this->foreman->givePermissionTo([
            PermissionName::MoveOrderToShortage->value,
            PermissionName::MoveOrderToPreparing->value,
        ]);
        $order = Order::factory()->status(OrderStatus::New)->create();
        $item = OrderItem::factory()->for($order)->create(['quantity' => '500']);
        $this->walkPastIntake($order, OrderStatus::Shortage);
        $this->move($order, OrderStatus::Shortage, ["shortage_{$item->id}" => '200']);
        $this->move($order, OrderStatus::Preparing, ["received_{$item->id}" => '200']);
        $this->assertNull($item->refresh()->shortage_quantity);

        // Act
        $response = $this->undo($order);

        // Assert
        $response->assertOk()->assertJsonPath('data.status', OrderStatus::Shortage->value);
        $this->assertSame('200.000', (string) $item->refresh()->shortage_quantity);

        $shortage = Shortage::query()->where('order_item_id', $item->id)->sole();
        $this->assertSame('200.000', (string) $shortage->required_quantity);
        $this->assertSame('0.000', (string) $shortage->supplied_quantity, 'the typed arrival is withdrawn');
    }

    // ─────────────────────────── the other statuses, briefly ───────────────────────────────

    public function test_undoing_office_pickup_clears_the_ready_message_and_warns(): void
    {
        // Arrange
        $order = Order::factory()->create([
            'status' => OrderStatus::OfficePickup, 'dispatched_at' => now(),
            'ready_message_sent_at' => now(), 'ready_message_sent_by' => $this->foreman->id,
        ]);
        OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::Ready, 'to_status' => OrderStatus::OfficePickup,
            'effects' => ['columns_before' => ['dispatched_at' => null]],
        ]);

        // Act
        $preview = $this->preview($order);
        $response = $this->undo($order);

        // Assert
        $this->assertContains('أُبلغ الزبون أن طلبيته جاهزة — أخبره بالتغيير.', $preview->json('data.warnings'));
        $response->assertOk()->assertJsonPath('data.status', OrderStatus::Ready->value);
        $order->refresh();
        $this->assertNull($order->ready_message_sent_at);
        $this->assertNull($order->dispatched_at);
    }

    public function test_no_deposit_goes_back_to_new(): void
    {
        // Arrange
        $order = Order::factory()->status(OrderStatus::New)->create();
        $this->foreman->givePermissionTo(PermissionName::MoveOrderToNoDeposit->value);
        $this->move($order, OrderStatus::NoDeposit);

        // Act + Assert
        $this->undo($order)->assertOk()->assertJsonPath('data.status', OrderStatus::New->value);
    }

    public function test_a_cancellation_is_reinstated_through_the_same_button(): void
    {
        // Arrange
        $order = Order::factory()->create(['status' => OrderStatus::Cancelled, 'cancelled_at' => now(), 'cancellation_reason' => 'خطأ']);
        OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::Printing, 'to_status' => OrderStatus::Cancelled,
        ]);

        // Act + Assert
        $this->undo($order)->assertOk()->assertJsonPath('data.status', OrderStatus::Printing->value);
        $this->assertNull($order->refresh()->cancellation_reason);
    }

    public function test_a_settlement_is_unwound_through_the_same_button(): void
    {
        // Arrange
        $order = Order::factory()->create(['status' => OrderStatus::Settled, 'settled_at' => now(), 'delivered_at' => now()]);
        OrderItem::factory()->for($order)->create();
        OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::Delivered, 'to_status' => OrderStatus::Settled,
        ]);

        // Act + Assert
        $this->undo($order)->assertOk()->assertJsonPath('data.status', OrderStatus::Delivered->value);
        $this->assertNull($order->refresh()->settled_at);
    }

    public function test_an_older_move_with_nothing_safe_to_infer_is_refused_by_name(): void
    {
        // Arrange — «نواقص» entered before effects were kept: what was declared is unknown.
        $order = Order::factory()->create(['status' => OrderStatus::Shortage]);
        OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::NoDeposit, 'to_status' => OrderStatus::Shortage,
        ]);

        // Act
        $preview = $this->preview($order);

        // Assert
        $preview->assertOk()->assertJsonPath('data.refusal', OrderStatusUndoRefused::olderMove()->getMessage());
        $this->undo($order)->assertStatus(422);
    }

    // ─────────────────────────────────── the rules ─────────────────────────────────────────

    public function test_it_is_refused_when_the_order_moved_since_the_screen_was_drawn(): void
    {
        // Arrange
        [$order] = $this->drawnOrder();

        // Act
        $response = $this->withHeaders($this->headers)->postJson("/api/v1/orders/{$order->id}/undo-status", [
            'reason' => 'خطأ', 'from_status' => OrderStatus::Printing->value,
        ]);

        // Assert
        $response->assertStatus(422);
        $this->assertSame(OrderStatus::ReadyToPrint, $order->refresh()->status);
    }

    public function test_it_needs_its_own_grant_and_a_reason(): void
    {
        // Arrange
        [$order] = $this->drawnOrder();
        $clerk = User::factory()->create();
        $clerk->givePermissionTo([PermissionName::ViewOrders->value, PermissionName::MoveOrderToReadyToPrint->value]);
        $clerkHeaders = ['Authorization' => 'Bearer '.$clerk->createToken('test')->plainTextToken];

        // Act
        $forbidden = $this->undo($order, [], $clerkHeaders);
        $previewForbidden = $this->withHeaders($clerkHeaders)->getJson("/api/v1/orders/{$order->id}/undo-status");
        $noReason = $this->withHeaders($this->headers)->postJson("/api/v1/orders/{$order->id}/undo-status", [
            'from_status' => $order->status->value,
        ]);

        // Assert
        $forbidden->assertForbidden();
        $previewForbidden->assertForbidden();
        $noReason->assertStatus(422)->assertJsonValidationErrors('reason');
    }

    public function test_the_order_screen_names_where_the_button_goes_for_holders_of_the_grant(): void
    {
        // Arrange
        [$order] = $this->drawnOrder();

        // Act
        $response = $this->withHeaders($this->headers)->getJson("/api/v1/orders/{$order->id}");

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.undo_status_to', OrderStatus::Preparing->value)
            ->assertJsonPath('data.undo_status_to_label', OrderStatus::Preparing->label());
    }

    public function test_staff_are_told_and_the_person_who_did_it_is_not(): void
    {
        // Arrange
        [$order] = $this->drawnOrder();
        $colleague = User::factory()->create();
        $colleague->givePermissionTo(PermissionName::ViewOrders->value);
        Notification::query()->delete();

        // Act
        $this->undo($order)->assertOk();

        // Assert
        $notification = Notification::query()->where('type', NotificationType::OrderStatusUndone->value)->sole();
        $this->assertSame(OrderStatus::ReadyToPrint->value, $notification->payload['from_status']);
        $this->assertSame(OrderStatus::Preparing->value, $notification->payload['to_status']);
        $this->assertSame(0, Notification::query()->where('type', NotificationType::OrderStatusChanged->value)->count(), 'an undo reaches no status');
    }
}
