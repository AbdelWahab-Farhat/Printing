<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class PrintScheduleFiguresTest extends TestCase
{
    use PrintScheduleTestHelpers, RefreshDatabase;

    private const URL = '/api/v1/print-schedules/active';

    protected function setUp(): void
    {
        parent::setUp();

        $this->seedPermissions();
    }

    /** @return array<string, mixed> */
    private function figures(?array $headers = null): array
    {
        $headers ??= $this->as([PermissionName::ViewPrintSchedule]);

        return $this->getJson(self::URL, $headers)->assertOk()->json('data.figures');
    }

    public function test_owner_example_orders_80_bags_40(): void
    {
        $schedule = PrintSchedule::factory()->create();
        foreach (range(1, 4) as $i) {
            $this->entryFor($schedule, $this->orderWith(OrderStatus::Ready, [['200']]), $i);
        }
        $this->entryFor($schedule, $this->orderWith(OrderStatus::Printing, [['1200']]), 5);

        $figures = $this->figures();

        $this->assertSame(5, $figures['orders_total']);
        $this->assertSame(4, $figures['orders_completed']);
        $this->assertSame(1, $figures['orders_remaining']);
        $this->assertSame(80, $figures['orders_percent']);
        $this->assertSame('2000.000', $figures['bags_total']);
        $this->assertSame('800.000', $figures['bags_printed']);
        $this->assertSame('1200.000', $figures['bags_remaining']);
        $this->assertSame(40, $figures['bags_percent']);
    }

    public function test_empty_schedule_is_zero_percent(): void
    {
        PrintSchedule::factory()->create();

        $figures = $this->figures();

        $this->assertSame(0, $figures['orders_percent']);
        $this->assertSame(0, $figures['bags_percent']);
        $this->assertSame('0.000', $figures['bags_total']);
    }

    public function test_kilos_are_separate_from_bags(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $this->entryFor($schedule, $this->orderWith(OrderStatus::Ready, [['300'], ['15', 'kilogram']]), 1);

        $figures = $this->figures();

        $this->assertSame('300.000', $figures['bags_total']);
        $this->assertSame('300.000', $figures['bags_printed']);
        $this->assertSame('15.000', $figures['kilos_total']);
        $this->assertSame('15.000', $figures['kilos_printed']);
    }

    public function test_plain_lines_are_not_counted(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $this->entryFor($schedule, $this->orderWith(OrderStatus::Printing, [['100'], ['1000', 'piece', false]]), 1);

        $this->assertSame('100.000', $this->figures()['bags_total']);
    }

    public function test_partial_delivery_does_not_lower_printed_bags(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = $this->orderWith(OrderStatus::Delivered);
        $this->lineOn($order, '500', 'piece', true, ['undelivered_quantity' => '100', 'undelivered_disposition' => 'written_off']);
        $this->entryFor($schedule, $order, 1);

        $this->assertSame('500.000', $this->figures()['bags_printed']);
    }

    public function test_an_archived_order_still_loads_and_is_not_completed(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = $this->orderWith(OrderStatus::Ready, [['200']]);
        $this->entryFor($schedule, $order, 1);
        $order->delete();

        $response = $this->getJson(self::URL, $this->as([PermissionName::ViewPrintSchedule]))->assertOk();

        $this->assertFalse($response->json('data.entries.0.completed'));
        $this->assertTrue($response->json('data.entries.0.archived'));
        $this->assertSame(0, $response->json('data.figures.orders_completed'));
    }

    public function test_an_order_cancelled_after_printing_stays_completed(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = $this->orderWith(OrderStatus::Cancelled, [['200']]);
        $order->forceFill(['ready_at' => now()])->save();
        $this->entryFor($schedule, $order, 1);

        $figures = $this->figures();

        $this->assertSame(1, $figures['orders_completed']);
        $this->assertSame('200.000', $figures['bags_printed']);
    }

    public function test_an_order_cancelled_before_printing_is_not_completed(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = $this->orderWith(OrderStatus::Cancelled, [['200']]);
        $order->forceFill(['ready_at' => null])->save();
        $this->entryFor($schedule, $order, 1);

        $this->assertSame(0, $this->figures()['orders_completed']);
    }

    public function test_percentages_carry_one_decimal(): void
    {
        $schedule = PrintSchedule::factory()->create();
        foreach (['1000', '1000', '500', '450'] as $i => $bags) {
            $this->entryFor($schedule, $this->orderWith(OrderStatus::Ready, [[$bags]]), $i + 1);
        }
        foreach (range(5, 14) as $position) {
            $this->entryFor($schedule, $this->orderWith(OrderStatus::Printing, [['145']]), $position);
        }

        $figures = $this->figures();

        $this->assertSame('4400.000', $figures['bags_total']);
        $this->assertSame('1450.000', $figures['bags_remaining']);
        $this->assertSame(28.6, $figures['orders_percent']);
        $this->assertEquals(67, $figures['bags_percent']);
    }

    public function test_unfinished_work_never_reads_as_100_percent(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $this->entryFor($schedule, $this->orderWith(OrderStatus::Ready, [['99999']]), 1);
        $this->entryFor($schedule, $this->orderWith(OrderStatus::Printing, [['1']]), 2);

        $this->assertSame(99.9, $this->figures()['bags_percent']);
    }

    public function test_undoing_ready_lowers_the_figures(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = $this->orderWith(OrderStatus::Ready, [['200']]);
        $this->entryFor($schedule, $order, 1);
        $headers = $this->as([PermissionName::ViewPrintSchedule]);

        $this->assertSame(1, $this->figures($headers)['orders_completed']);

        Order::query()->whereKey($order->id)->update(['status' => OrderStatus::Printing]);

        $this->assertSame(0, $this->figures($headers)['orders_completed']);
    }
}
