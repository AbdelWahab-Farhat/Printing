<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Defer\DeferredCallbackCollection;
use Illuminate\Support\Facades\DB;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class PrintScheduleReadTest extends TestCase
{
    use PrintScheduleTestHelpers, RefreshDatabase;

    private const URL = '/api/v1/print-schedules';

    protected function setUp(): void
    {
        parent::setUp();

        $this->seedPermissions();
    }

    public function test_active_is_null_when_none(): void
    {
        $this->getJson(self::URL.'/active', $this->as([PermissionName::ViewPrintSchedule]))
            ->assertOk()
            ->assertJsonPath('data', null);
    }

    public function test_active_returns_entries_in_position_order_with_the_order_card(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $a = $this->orderWith(OrderStatus::ReadyToPrint, [['10']]);
        $b = $this->orderWith(OrderStatus::ReadyToPrint, [['10']]);
        $c = $this->orderWith(OrderStatus::ReadyToPrint, [['10']]);
        $this->entryFor($schedule, $a, 2);
        $this->entryFor($schedule, $b, 1);
        $this->entryFor($schedule, $c, 3);

        $response = $this->getJson(self::URL.'/active', $this->as([PermissionName::ViewPrintSchedule, PermissionName::ViewOrders]))->assertOk();

        $this->assertSame([$b->id, $a->id, $c->id], $response->json('data.entries.*.order_id'));
        $this->assertSame($b->code, $response->json('data.entries.0.order.code'));
        $this->assertSame($schedule->id, $response->json('data.id'));
        $this->assertSame('active', $response->json('data.status'));
    }

    public function test_the_order_card_needs_orders_view(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = $this->orderWith(OrderStatus::Printing, [['10']]);
        $this->entryFor($schedule, $order, 1);

        foreach ([[PermissionName::ViewPrintSchedule], [PermissionName::ManagePrintSchedule]] as $permissions) {
            $entry = $this->getJson(self::URL.'/active', $this->as($permissions))->assertOk()->json('data.entries.0');

            // The row itself is still drawn: code, customer code, status and figures.
            $this->assertArrayNotHasKey('order', $entry);
            $this->assertSame($order->code, $entry['order_code']);
            $this->assertSame('printing', $entry['status']);
            $this->assertSame('10.000', $entry['bags']);
        }

        $this->getJson(self::URL.'/'.$schedule->id, $this->as([PermissionName::ViewPrintSchedule, PermissionName::ViewOrders]))
            ->assertOk()
            ->assertJsonPath('data.entries.0.order.code', $order->code);
    }

    /** @return array<string, array{0: list<PermissionName>, 1: int}> */
    public static function readers(): array
    {
        return [
            'view' => [[PermissionName::ViewPrintSchedule], 200],
            'manage' => [[PermissionName::ManagePrintSchedule], 200],
            'none' => [[], 403],
        ];
    }

    /** @param  list<PermissionName>  $permissions */
    #[DataProvider('readers')]
    public function test_view_and_manage_can_read_and_others_cannot(array $permissions, int $status): void
    {
        PrintSchedule::factory()->create();

        $this->getJson(self::URL.'/active', $this->as($permissions))->assertStatus($status);
    }

    public function test_a_closed_schedule_needs_manage(): void
    {
        $schedule = PrintSchedule::factory()->closed()->create();
        $entry = $this->entryFor($schedule, $this->orderWith(OrderStatus::Ready, [['10']]), 1);
        $entry->forceFill([
            'status_at_close' => OrderStatus::Delivered->value,
            'completed_at_close' => true,
            'bags_at_close' => '10.000',
            'kilos_at_close' => '0.000',
        ])->save();

        $this->getJson(self::URL.'/'.$schedule->id, $this->as([PermissionName::ViewPrintSchedule]))->assertForbidden();

        $response = $this->getJson(self::URL.'/'.$schedule->id, $this->as([PermissionName::ManagePrintSchedule]))->assertOk();

        $this->assertArrayNotHasKey('order', $response->json('data.entries.0'));
        $this->assertSame('delivered', $response->json('data.entries.0.status'));
        $this->assertTrue($response->json('data.entries.0.completed'));
    }

    public function test_an_active_schedule_can_be_read_by_id_with_view(): void
    {
        $schedule = PrintSchedule::factory()->create();

        $this->getJson(self::URL.'/'.$schedule->id, $this->as([PermissionName::ViewPrintSchedule]))->assertOk();
    }

    public function test_reading_the_active_schedule_is_a_fixed_number_of_queries(): void
    {
        $this->freezeTime();
        // With `orders.view`, so the order cards and what they load are counted too.
        $headers = $this->as([PermissionName::ViewPrintSchedule, PermissionName::ViewOrders]);
        $schedule = PrintSchedule::factory()->create();
        $count = function () use ($headers): int {
            DB::flushQueryLog();
            DB::enableQueryLog();
            $this->getJson(self::URL.'/active', $headers)->assertOk();

            return count(DB::getQueryLog());
        };

        foreach (range(1, 2) as $i) {
            $this->entryFor($schedule, $this->orderWith(OrderStatus::Printing, [['10'], ['5', 'kilogram']]), $i);
        }
        $count(); // warms the permission cache
        $few = $count();

        foreach (range(3, 10) as $i) {
            $this->entryFor($schedule, $this->orderWith(OrderStatus::Printing, [['10'], ['5', 'kilogram']]), $i);
        }
        // Arranging lines queued a live-update flush; run it now so its query is not counted.
        app(DeferredCallbackCollection::class)->invoke();
        $many = $count();

        $this->assertSame($few, $many);
    }
}
