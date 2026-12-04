<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\DesignSource;
use App\Domain\Order\Enums\OrderPaymentType;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\PaymentMethod;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderPayment;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * [Total Revenue (product + service)] − [Total COGS] = Gross Profit, over a period.
 *
 * Built through factories rather than the real order lifecycle: the report query — reading
 * already-cached columns — is what is under test here, not the write paths that produced them,
 * which have their own tests elsewhere (OrderWorkflowTest, ProductionCostTest).
 *
 * Arrange - Act - Assert throughout.
 */
class ProfitAndLossReportTest extends TestCase
{
    use RefreshDatabase;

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

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    private function viewer(): array
    {
        return $this->auth(PermissionName::ViewProfitAndLossReport);
    }

    public function test_reading_the_report_needs_its_own_permission(): void
    {
        // Arrange
        $headers = $this->auth(PermissionName::ViewOrders);

        // Act
        $response = $this->withHeaders($headers)
            ->getJson('/api/v1/reports/profit-loss?from=2026-01-01&to=2026-01-31');

        // Assert
        $response->assertForbidden();
    }

    public function test_the_period_is_required(): void
    {
        // Act
        $response = $this->withHeaders($this->viewer())->getJson('/api/v1/reports/profit-loss');

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors(['from', 'to']);
    }

    public function test_revenue_splits_product_from_service_and_nets_cogs_into_gross_profit(): void
    {
        // Arrange — one delivered order: 300 in lines, 50 of chargeable design fee, 120 of COGS
        $order = Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '300.00',
            'design_source' => DesignSource::InHouse,
            'design_fee' => '50.00',
            'total_cogs' => '120.00',
            'delivered_at' => '2026-03-15 10:00:00',
        ]);
        OrderItem::factory()->for($order)->create([
            'material_cost' => '80.00', 'labor_cost' => '30.00', 'overhead_cost' => '10.00', 'cogs' => '120.00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertOk();
        $data = $response->json('data');
        $this->assertSame('300.00', $data['revenue']['product']);
        $this->assertSame('50.00', $data['revenue']['service']);
        $this->assertSame('350.00', $data['revenue']['total']);
        $this->assertSame('80.00', $data['cost_of_goods_sold']['material']);
        $this->assertSame('30.00', $data['cost_of_goods_sold']['labor']);
        $this->assertSame('10.00', $data['cost_of_goods_sold']['overhead']);
        $this->assertSame('120.00', $data['cost_of_goods_sold']['total']);
        $this->assertSame('230.00', $data['gross_profit']); // 350 - 120
        $this->assertSame(1, $data['orders_recognized']);
    }

    public function test_the_discount_comes_off_revenue_and_the_additional_charge_counts_in_it(): void
    {
        // Arrange — 300 in lines, 50 of design, 20 of packaging, 70 off: the customer owes 300
        $order = Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '300.00',
            'design_source' => DesignSource::InHouse,
            'design_fee' => '50.00',
            'additional_cost' => '20.00',
            'discount' => '70.00',
            'grand_total' => '300.00',
            'total_cogs' => '120.00',
            'delivered_at' => '2026-03-15 10:00:00',
        ]);
        OrderItem::factory()->for($order)->create([
            'material_cost' => '80.00', 'labor_cost' => '30.00', 'overhead_cost' => '10.00', 'cogs' => '120.00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertOk();
        $revenue = $response->json('data.revenue');
        $this->assertSame('300.00', $revenue['product']);
        $this->assertSame('50.00', $revenue['service']);
        $this->assertSame('20.00', $revenue['additional']);
        $this->assertSame('370.00', $revenue['gross']);
        $this->assertSame('70.00', $revenue['discount']);
        $this->assertSame('300.00', $revenue['total']); // net: what the customer owes
        $this->assertSame('180.00', $response->json('data.gross_profit')); // 300 - 120
    }

    public function test_gross_profit_is_the_orders_own_profits_plus_the_internal_transfer_margin(): void
    {
        // Arrange — a discounted order, a surcharged order with delivery on us, and one line that
        // bought its plain bags from a deal at 90 when they cost the business 60.
        $discounted = Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '500.00',
            'discount' => '265.00',
            'grand_total' => '235.00',
            'total_cogs' => '300.00',
            'delivered_at' => '2026-03-10 10:00:00',
        ]);
        OrderItem::factory()->for($discounted)->create([
            'material_cost' => '90.00', 'material_cost_actual' => '60.00',
            'labor_cost' => '200.00', 'overhead_cost' => '10.00', 'cogs' => '300.00',
        ]);
        $surcharged = Order::factory()->status(OrderStatus::Settled)->create([
            'items_total' => '200.00',
            'additional_cost' => '15.00',
            'grand_total' => '215.00',
            'total_cogs' => '80.00',
            'delivery_cost' => '25.00',
            'settled_at' => '2026-03-20 10:00:00',
        ]);
        OrderItem::factory()->for($surcharged)->create([
            'material_cost' => '50.00', 'labor_cost' => '20.00', 'overhead_cost' => '10.00', 'cogs' => '80.00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert — (235 - 300) + (215 - 80 - 25) = 45 across the orders, plus the 30 that only
        // moved from the press to the deal and never left the business.
        $response->assertOk();
        $this->assertSame('-65.00', $discounted->fresh()->grossProfit());
        $this->assertSame('110.00', $surcharged->fresh()->grossProfit());
        $this->assertSame('75.00', $response->json('data.gross_profit'));
        $this->assertSame('265.00', $response->json('data.revenue.discount'));
        $this->assertSame('15.00', $response->json('data.revenue.additional'));
    }

    public function test_the_margins_and_the_discount_share_are_percentages_to_one_decimal(): void
    {
        // Arrange — gross sales 400, 50 off: net revenue 350, profit 230
        Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '400.00',
            'discount' => '50.00',
            'grand_total' => '350.00',
            'total_cogs' => '120.00',
            'delivered_at' => '2026-03-15 10:00:00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert — 230 / 350 = 65.71%, 50 / 400 = 12.5%; no expenses, so net = gross
        $response->assertOk();
        $this->assertSame('65.7', $response->json('data.ratios.gross_margin'));
        $this->assertSame('65.7', $response->json('data.ratios.net_margin'));
        $this->assertSame('12.5', $response->json('data.ratios.discount_share'));
    }

    public function test_a_period_with_no_revenue_has_no_margin_rather_than_a_division_by_zero(): void
    {
        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertOk();
        $this->assertNull($response->json('data.ratios.gross_margin'));
        $this->assertNull($response->json('data.ratios.net_margin'));
        $this->assertNull($response->json('data.ratios.discount_share'));
    }

    public function test_a_calendar_month_is_compared_with_the_month_before(): void
    {
        // Arrange — February: 200 revenue, 100 cost. March: 350 revenue, 120 cost.
        Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '200.00', 'grand_total' => '200.00', 'total_cogs' => '100.00',
            'delivered_at' => '2026-02-20 10:00:00',
        ]);
        Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '350.00', 'grand_total' => '350.00', 'total_cogs' => '120.00',
            'delivered_at' => '2026-03-15 10:00:00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertOk();
        $previous = $response->json('data.previous');
        $this->assertSame(['from' => '2026-02-01', 'to' => '2026-02-28'], $previous['period']);
        $this->assertSame('200.00', $previous['revenue_total']);
        $this->assertSame('100.00', $previous['cost_total']);
        $this->assertSame('100.00', $previous['gross_profit']);
        $this->assertSame('100.00', $previous['net_profit']);
        $this->assertSame(1, $previous['orders_recognized']);

        $changes = $response->json('data.changes');
        $this->assertSame('75.0', $changes['revenue']);       // 200 → 350
        $this->assertSame('20.0', $changes['cost']);          // 100 → 120
        $this->assertSame('130.0', $changes['gross_profit']); // 100 → 230
        $this->assertSame('130.0', $changes['net_profit']);
    }

    public function test_any_other_range_is_compared_with_the_same_number_of_days_before_it(): void
    {
        // Act — ten days, so the ten days before
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-10&to=2026-03-19');

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.previous.period.from', '2026-02-28')
            ->assertJsonPath('data.previous.period.to', '2026-03-09');
    }

    public function test_a_change_from_nothing_is_null_not_infinite(): void
    {
        // Arrange — nothing in February
        Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '350.00', 'grand_total' => '350.00', 'total_cogs' => '120.00',
            'delivered_at' => '2026-03-15 10:00:00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertOk();
        $this->assertNull($response->json('data.changes.revenue'));
        $this->assertNull($response->json('data.changes.gross_profit'));
    }

    public function test_a_falling_profit_is_a_negative_change_measured_against_the_size_of_the_old_one(): void
    {
        // Arrange — February lost 50; March made 25. Up by 75, which is 150% of 50.
        Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '50.00', 'grand_total' => '50.00', 'total_cogs' => '100.00',
            'delivered_at' => '2026-02-20 10:00:00',
        ]);
        Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '125.00', 'grand_total' => '125.00', 'total_cogs' => '100.00',
            'delivered_at' => '2026-03-15 10:00:00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertOk()->assertJsonPath('data.changes.gross_profit', '150.0');
    }

    public function test_a_design_fee_only_counts_when_it_was_actually_chargeable(): void
    {
        // Arrange — the column carries a stray value, but design_source says we did not charge
        // for it; RecalculateOrderTotals never folded it into grand_total, and the report must
        // agree.
        Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '100.00',
            'design_source' => DesignSource::Customer,
            'design_fee' => '999.00',
            'total_cogs' => '10.00',
            'delivered_at' => '2026-03-10 10:00:00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertOk()->assertJsonPath('data.revenue.service', '0.00');
    }

    public function test_settled_orders_are_recognised_by_their_own_date_when_delivered_at_is_absent(): void
    {
        // Arrange — a return that settled without ever being marked delivered in this factory
        // state; COALESCE falls back to settled_at.
        Order::factory()->status(OrderStatus::Settled)->create([
            'items_total' => '75.00',
            'total_cogs' => '25.00',
            'delivered_at' => null,
            'settled_at' => '2026-03-20 10:00:00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertOk()->assertJsonPath('data.revenue.product', '75.00');
    }

    public function test_orders_outside_the_period_are_excluded(): void
    {
        // Arrange
        Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '500.00', 'total_cogs' => '100.00', 'delivered_at' => '2026-02-15 10:00:00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert
        $response->assertOk();
        $this->assertSame('0.00', $response->json('data.revenue.product'));
        $this->assertSame(0, $response->json('data.orders_recognized'));
    }

    public function test_orders_not_yet_delivered_or_settled_are_excluded(): void
    {
        // Arrange — printed, on the shelf, but not out the door yet
        Order::factory()->status(OrderStatus::Ready)->create([
            'items_total' => '400.00', 'total_cogs' => '90.00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-01-01&to=2026-12-31');

        // Assert
        $response->assertOk()->assertJsonPath('data.orders_recognized', 0);
    }

    public function test_cash_collected_is_independent_of_which_orders_are_recognised(): void
    {
        // Arrange — a deposit taken this month against an order that has not been delivered yet
        $order = Order::factory()->status(OrderStatus::Printing)->create();
        OrderPayment::factory()->forOrder($order)->amount('150.00')->method(PaymentMethod::Cash)->create([
            'type' => OrderPaymentType::Payment, 'paid_at' => '2026-03-05 10:00:00',
        ]);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert — recognised revenue is still zero, but the cash figure sees it
        $response->assertOk();
        $this->assertSame(0, $response->json('data.orders_recognized'));
        $this->assertSame('150.00', $response->json('data.cash_collected'));
    }

    public function test_a_reversal_does_not_count_as_cash_collected(): void
    {
        // Arrange
        $order = Order::factory()->create();
        $payment = OrderPayment::factory()->forOrder($order)->amount('200.00')->create([
            'type' => OrderPaymentType::Payment, 'paid_at' => '2026-03-05 10:00:00',
        ]);
        OrderPayment::factory()->reversing($payment)->create(['paid_at' => '2026-03-06 10:00:00']);

        // Act
        $response = $this->withHeaders($this->viewer())
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');

        // Assert — only the genuine payment counts; the reversal has its own type
        $response->assertOk()->assertJsonPath('data.cash_collected', '200.00');
    }
}
