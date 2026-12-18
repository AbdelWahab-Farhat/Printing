<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class PrintScheduleTagTest extends TestCase
{
    use PrintScheduleTestHelpers, RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seedPermissions();
    }

    public function test_the_orders_list_tags_scheduled_orders(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $scheduled = $this->orderWith(OrderStatus::ReadyToPrint);
        $other = $this->orderWith(OrderStatus::ReadyToPrint);
        $this->entryFor($schedule, $scheduled, 2);

        $response = $this->getJson('/api/v1/orders?status=ready_to_print', $this->as([PermissionName::ViewOrders]))
            ->assertOk();

        $rows = collect($response->json('data'))->keyBy('id');
        $this->assertSame(
            ['id' => $schedule->id, 'number' => $schedule->number, 'position' => 2],
            $rows[$scheduled->id]['print_schedule'],
        );
        $this->assertArrayHasKey('print_schedule', $rows[$other->id]);
        $this->assertNull($rows[$other->id]['print_schedule']);
    }

    public function test_the_order_screen_tags_it_too(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = $this->orderWith(OrderStatus::ReadyToPrint);
        $this->entryFor($schedule, $order, 1);

        $this->getJson('/api/v1/orders/'.$order->id, $this->as([PermissionName::ViewOrders]))
            ->assertOk()
            ->assertJsonPath('data.print_schedule.number', $schedule->number)
            ->assertJsonPath('data.print_schedule.position', 1);
    }

    public function test_a_closed_schedule_tags_nothing(): void
    {
        $schedule = PrintSchedule::factory()->closed()->create();
        $order = $this->orderWith(OrderStatus::ReadyToPrint);
        $this->entryFor($schedule, $order, 1);

        $response = $this->getJson('/api/v1/orders/'.$order->id, $this->as([PermissionName::ViewOrders]))
            ->assertOk();

        $this->assertArrayHasKey('print_schedule', $response->json('data'));
        $this->assertNull($response->json('data.print_schedule'));
    }

    public function test_the_list_gains_one_query_not_one_per_row(): void
    {
        $this->freezeTime();
        $headers = $this->as([PermissionName::ViewOrders]);
        $schedule = PrintSchedule::factory()->create();
        $position = 0;
        $add = function (int $n) use ($schedule, &$position): void {
            foreach (range(1, $n) as $_) {
                $this->entryFor($schedule, $this->orderWith(OrderStatus::ReadyToPrint), ++$position);
            }
        };
        $count = function () use ($headers): int {
            DB::flushQueryLog();
            DB::enableQueryLog();
            $this->getJson('/api/v1/orders?status=ready_to_print', $headers)->assertOk();

            return count(DB::getQueryLog());
        };

        $add(2);
        $count(); // warms the permission cache
        $few = $count();
        $add(8);
        $many = $count();

        $this->assertSame($few, $many);
    }
}
