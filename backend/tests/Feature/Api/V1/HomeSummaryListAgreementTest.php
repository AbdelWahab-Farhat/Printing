<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Investor\Models\Investor;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\OrderType;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * Every number on the home screen against the list its tap opens (dashboard.md §10, QA43).
 *
 * The app opens each card with the same filter the server counted it with; this pins that the
 * two answers agree over a mixed shop, so a card can never read «5» over a list of four. Plus
 * the counting rules of §4 and §11 that a per-row query gets wrong: an order is one order however
 * many lines it has (QA23, QA45), and only goods count as a shortage (QA24). And what a reader
 * with fewer grants is not sent (QA38).
 *
 * Arrange - Act - Assert throughout.
 */
class HomeSummaryListAgreementTest extends TestCase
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
    private function as(PermissionName ...$grants): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $grant) => $grant->value, $grants));

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /**
     * @return array<string, string>
     */
    private function everyBoard(): array
    {
        return $this->as(
            PermissionName::ViewOrders,
            PermissionName::ConfirmReadyMessage,
            PermissionName::ViewInstantOrders,
        );
    }

    /** A mixed shop: every board has something to count and something to leave out. */
    private function aMixedShop(): void
    {
        foreach ([OrderStatus::New, OrderStatus::Designing, OrderStatus::Printing, OrderStatus::Settled] as $status) {
            Order::factory()->count(2)->status($status)->create();
        }

        // Dispatched and not yet told: the ready queue. One told already, one closed.
        Order::factory()->status(OrderStatus::OutForDelivery)->create(['dispatched_at' => now()]);
        Order::factory()->status(OrderStatus::OutForDelivery)
            ->create(['dispatched_at' => now(), 'ready_message_sent_at' => now()]);
        Order::factory()->status(OrderStatus::Delivered)->create(['dispatched_at' => now()]);

        // Both return paths in the return queue, and one already contacted.
        Order::factory()->status(OrderStatus::ReturnedCourier)->create();
        Order::factory()->status(OrderStatus::ReturnedCarrier)->create();
        Order::factory()->status(OrderStatus::ReturnedCarrier)->create(['return_message_sent_at' => now()]);

        // Goods missing: two lines on one order, and a closed order that keeps its numbers.
        $short = Order::factory()->status(OrderStatus::Shortage)->create();
        OrderItem::factory()->count(2)->for($short)->create(['quantity' => 10, 'shortage_quantity' => 3]);
        OrderItem::factory()->for(Order::factory()->status(OrderStatus::Cancelled)->create())
            ->create(['quantity' => 10, 'shortage_quantity' => 3]);

        // Instant orders, counted on their own board only.
        Order::factory()->count(3)->status(OrderStatus::New)->create(['order_type' => OrderType::Instant]);
        Order::factory()->status(OrderStatus::Settled)->create(['order_type' => OrderType::Instant]);

        // Archived: in no number and no list.
        Order::factory()->status(OrderStatus::New)->create()->delete();
    }

    /**
     * @param  array<string, string>  $headers
     */
    private function listTotal(array $headers, string $query): int
    {
        return (int) $this->withHeaders($headers)->getJson('/api/v1/orders?'.$query)
            ->assertOk()->json('meta.total');
    }

    public function test_every_card_counts_exactly_the_list_it_opens(): void
    {
        // Arrange
        $this->aMixedShop();
        $headers = $this->everyBoard();

        // Act
        $data = $this->withHeaders($headers)->getJson('/api/v1/home/summary')->assertOk()->json('data');

        // Assert — the four figures.
        $this->assertSame($data['total_orders'], $this->listTotal($headers, ''));
        $today = now()->toDateString();
        $this->assertSame($data['daily_orders'], $this->listTotal($headers, "from={$today}&to={$today}"));

        // Every status card, as the app opens it: that status, normal orders only.
        foreach ($data['statuses'] as $card) {
            $this->assertSame(
                $card['count'],
                $this->listTotal($headers, "status[]={$card['status']}&order_type=normal"),
                "status card {$card['status']}",
            );
        }

        // Every payment card, over every order type.
        foreach ($data['payments'] as $card) {
            $this->assertSame(
                $card['count'],
                $this->listTotal($headers, "payment_status[]={$card['status']}"),
                "payment card {$card['status']}",
            );
        }

        // The three «تحتاج إلى متابعة» rows.
        $this->assertSame(1, $data['ready_message']['count']);
        $this->assertSame($data['ready_message']['count'], $this->listTotal($headers, 'is_ready_message_sent=0'));
        $this->assertSame(2, $data['return_message']['count']);
        $this->assertSame($data['return_message']['count'], $this->listTotal($headers, 'is_return_message_sent=0'));
        $this->assertSame(1, $data['shortage']['count']);
        $this->assertSame($data['shortage']['count'], $this->listTotal($headers, 'has_shortage=1'));

        // The instant board's four statuses, instant orders only.
        foreach ($data['instant']['statuses'] as $card) {
            $this->assertSame(
                $card['count'],
                $this->listTotal($headers, "status[]={$card['status']}&order_type=instant"),
                "instant card {$card['status']}",
            );
        }
    }

    public function test_the_two_boards_split_the_orders_without_counting_one_twice(): void
    {
        // Arrange
        $this->aMixedShop();

        // Act
        $data = $this->withHeaders($this->everyBoard())->getJson('/api/v1/home/summary')->assertOk()->json('data');

        // Assert — normal cards plus instant cards add up to the live orders: 20 of them,
        // and the archived one in neither (QA45).
        $normal = array_sum(array_column($data['statuses'], 'count'));
        $instant = array_sum(array_column($data['instant']['statuses'], 'count'));
        $this->assertSame(16, $normal);
        $this->assertSame(4, $instant);
        $this->assertSame($normal + $instant, $data['total_orders']);
    }

    public function test_an_order_with_several_lines_is_still_one_order_everywhere(): void
    {
        // Arrange — three lines, two of them short (QA23, QA45).
        $order = Order::factory()->status(OrderStatus::Shortage)->create();
        OrderItem::factory()->count(2)->for($order)->create(['quantity' => 10, 'shortage_quantity' => 2]);
        OrderItem::factory()->for($order)->create(['quantity' => 5, 'shortage_quantity' => 0]);

        // Act
        $data = $this->withHeaders($this->everyBoard())->getJson('/api/v1/home/summary')->assertOk()->json('data');

        // Assert
        $this->assertSame(1, $data['total_orders']);
        $this->assertSame(1, collect($data['statuses'])->firstWhere('status', 'shortage')['count']);
        $this->assertSame(1, array_sum(array_column($data['payments'], 'count')));
        $this->assertSame(1, $data['shortage']['count']);
    }

    public function test_a_missing_phone_or_design_is_not_a_goods_shortage(): void
    {
        // Arrange — no recipient phone, artwork still to come, every line in stock (QA24).
        $order = Order::factory()->status(OrderStatus::Designing)->create(['recipient_phone' => null]);
        OrderItem::factory()->for($order)->create(['quantity' => 10, 'shortage_quantity' => 0]);

        // Act + Assert
        $this->withHeaders($this->everyBoard())->getJson('/api/v1/home/summary')
            ->assertOk()->assertJsonPath('data.shortage.count', 0);
    }

    public function test_a_reader_with_one_status_grant_is_sent_no_queue_and_no_instant_board(): void
    {
        // Arrange — a designer, who opens home on every launch (QA38).
        $this->aMixedShop();

        // Act
        $response = $this->withHeaders($this->as(PermissionName::MoveOrderToDesigning))
            ->getJson('/api/v1/home/summary');

        // Assert
        $response->assertOk()
            ->assertJsonMissingPath('data.ready_message')
            ->assertJsonMissingPath('data.return_message')
            ->assertJsonMissingPath('data.shortage')
            ->assertJsonMissingPath('data.instant');
    }

    public function test_an_investor_who_cannot_read_orders_is_sent_no_figure_at_all(): void
    {
        // Arrange (QA38)
        $this->aMixedShop();
        $user = User::factory()->create();
        Investor::factory()->create(['user_id' => $user->id]);
        $headers = ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];

        // Act
        $response = $this->withHeaders($headers)->getJson('/api/v1/home/summary');

        // Assert
        $response->assertOk()
            ->assertJsonMissingPath('data.total_orders')
            ->assertJsonMissingPath('data.statuses')
            ->assertJsonMissingPath('data.payments');
    }
}
