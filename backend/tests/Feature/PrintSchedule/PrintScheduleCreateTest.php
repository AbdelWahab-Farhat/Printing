<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use App\Domain\PrintSchedule\Events\PrintScheduleChanged;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Event;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class PrintScheduleCreateTest extends TestCase
{
    use PrintScheduleTestHelpers, RefreshDatabase;

    private const URL = '/api/v1/print-schedules';

    private const ACTIVE_REFUSAL = 'يوجد جدول طباعة نشط بالفعل — أضف إليه أو أنشئ جدولاً جديداً مع ترحيل المتبقي';

    protected function setUp(): void
    {
        parent::setUp();

        $this->seedPermissions();
    }

    /** @return array<string, string> */
    private function manager(): array
    {
        return $this->as([PermissionName::ManagePrintSchedule]);
    }

    private function ready(): Order
    {
        return $this->orderWith(OrderStatus::ReadyToPrint, [['10']]);
    }

    public function test_create_numbers_and_orders_entries_as_selected(): void
    {
        [$a, $b, $c] = [$this->ready(), $this->ready(), $this->ready()];
        $headers = $this->manager();

        $response = $this->postJson(self::URL, ['order_ids' => [$c->id, $a->id, $b->id]], $headers)
            ->assertCreated()
            ->assertJsonPath('message', 'تم إنشاء جدول الطباعة')
            ->assertJsonPath('data.number', 1);

        $this->assertSame([$c->id, $a->id, $b->id], $response->json('data.entries.*.order_id'));
        $this->assertSame([1, 2, 3], $response->json('data.entries.*.position'));

        $schedule = PrintSchedule::query()->firstOrFail();
        $this->assertNotNull($schedule->opened_by);
        $this->assertSame(3, $schedule->entries()->count());

        $schedule->forceFill(['status' => 'closed'])->save();
        $d = $this->ready();

        $this->postJson(self::URL, ['order_ids' => [$d->id]], $headers)
            ->assertCreated()
            ->assertJsonPath('data.number', 2);
    }

    public function test_a_number_is_never_reused_after_a_schedule_is_deleted(): void
    {
        PrintSchedule::factory()->closed()->create(['number' => 7])->delete();

        $this->postJson(self::URL, ['order_ids' => [$this->ready()->id]], $this->manager())
            ->assertCreated()
            ->assertJsonPath('data.number', 8);
    }

    public function test_create_refuses_when_one_is_active(): void
    {
        PrintSchedule::factory()->create();

        $this->postJson(self::URL, ['order_ids' => [$this->ready()->id]], $this->manager())
            ->assertStatus(422)
            ->assertJsonPath('message', self::ACTIVE_REFUSAL);
    }

    public function test_a_unique_violation_on_create_reads_as_already_active(): void
    {
        $order = $this->ready();
        $headers = $this->manager();
        $rival = $this->ready();

        // The rival lands between the action's own check and its insert, so only the index can
        // stop the second schedule.
        $fired = false;
        PrintSchedule::creating(function () use (&$fired): void {
            if ($fired) {
                return;
            }
            $fired = true;
            DB::table('print_schedules')->insert([
                'number' => 1,
                'status' => 'active',
                'version' => 1,
                'opened_at' => now(),
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        });

        $this->postJson(self::URL, ['order_ids' => [$order->id]], $headers)
            ->assertStatus(422)
            ->assertJsonPath('message', self::ACTIVE_REFUSAL);

        $this->assertSame(0, PrintScheduleEntry::query()->count());
        $this->assertNotNull($rival->id);
    }

    /** @return array<string, array{0: string}> */
    public static function ineligible(): array
    {
        return [
            'designing' => ['designing'],
            'ready' => ['ready'],
            'shortage' => ['shortage'],
            'archived' => ['archived'],
        ];
    }

    #[DataProvider('ineligible')]
    public function test_ineligible_orders_are_refused_by_name(string $kind): void
    {
        $good = $this->ready();
        $bad = $kind === 'archived'
            ? tap($this->ready(), fn (Order $o) => $o->delete())
            : $this->orderWith(OrderStatus::from($kind), [['10']]);

        $message = $this->postJson(self::URL, ['order_ids' => [$good->id, $bad->id]], $this->manager())
            ->assertStatus(422)
            ->json('message');

        $this->assertStringContainsString($bad->code, $message);
        $this->assertSame(0, PrintSchedule::withTrashed()->count());
        $this->assertSame(0, PrintScheduleEntry::withTrashed()->count());
    }

    public function test_a_missing_order_is_a_404_and_nothing_is_created(): void
    {
        $this->postJson(self::URL, ['order_ids' => [$this->ready()->id, 999999]], $this->manager())
            ->assertNotFound();

        $this->assertSame(0, PrintSchedule::query()->count());
    }

    public function test_order_ids_are_validated(): void
    {
        $headers = $this->manager();
        $id = $this->ready()->id;

        $this->postJson(self::URL, ['order_ids' => []], $headers)->assertStatus(422);
        $this->postJson(self::URL, ['order_ids' => [$id, $id]], $headers)->assertStatus(422);
        $this->postJson(self::URL, ['order_ids' => ['x']], $headers)->assertStatus(422);
        $this->postJson(self::URL, ['order_ids' => range(1, 101)], $headers)->assertStatus(422);
    }

    public function test_add_appends_to_the_end_and_bumps_the_version(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $first = $this->ready();
        $this->entryFor($schedule, $first, 1);
        [$b, $c] = [$this->ready(), $this->orderWith(OrderStatus::Printing, [['5']])];

        $response = $this->postJson(self::URL."/{$schedule->id}/entries", [
            'version' => 1,
            'order_ids' => [$c->id, $b->id],
        ], $this->manager())
            ->assertOk()
            ->assertJsonPath('message', 'تمت إضافة الطلبيات إلى الجدول')
            ->assertJsonPath('data.version', 2);

        $this->assertSame([$first->id, $c->id, $b->id], $response->json('data.entries.*.order_id'));
        $this->assertSame([1, 2, 3], $response->json('data.entries.*.position'));
        $this->assertSame(2, $schedule->fresh()->version);
    }

    public function test_add_refuses_an_order_already_in_the_schedule(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $this->entryFor($schedule, $this->ready(), 1);
        $inside = $this->ready();
        $this->entryFor($schedule, $inside, 2);

        $this->postJson(self::URL."/{$schedule->id}/entries", ['version' => 1, 'order_ids' => [$inside->id]], $this->manager())
            ->assertStatus(422)
            ->assertJsonPath('message', "الطلبية {$inside->code} في الجدول بالفعل (#2)");

        $this->assertSame(1, $schedule->fresh()->version);
    }

    public function test_a_trashed_entry_does_not_count_as_already_in_the_schedule(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = $this->ready();
        $this->entryFor($schedule, $order, 1)->delete();

        $this->postJson(self::URL."/{$schedule->id}/entries", ['version' => 1, 'order_ids' => [$order->id]], $this->manager())
            ->assertOk();
    }

    public function test_add_with_a_stale_version_is_409(): void
    {
        $schedule = PrintSchedule::factory()->create(['version' => 3]);

        $this->postJson(self::URL."/{$schedule->id}/entries", ['version' => 2, 'order_ids' => [$this->ready()->id]], $this->manager())
            ->assertStatus(409)
            ->assertJsonPath('message', 'تغيّر الجدول من جلسة أخرى — حدّث الجدول وأعد المحاولة');
    }

    public function test_add_to_a_closed_schedule_is_refused(): void
    {
        $schedule = PrintSchedule::factory()->closed()->create();

        $this->postJson(self::URL."/{$schedule->id}/entries", ['version' => 1, 'order_ids' => [$this->ready()->id]], $this->manager())
            ->assertStatus(422)
            ->assertJsonPath('message', 'هذا الجدول مغلق ولا يمكن تعديله');
    }

    public function test_an_order_in_a_closed_schedule_can_be_scheduled_again(): void
    {
        $closed = PrintSchedule::factory()->closed()->create();
        $order = $this->ready();
        $this->entryFor($closed, $order, 1);

        $this->postJson(self::URL, ['order_ids' => [$order->id]], $this->manager())->assertCreated();
    }

    /** @return array<string, array{0: string}> */
    public static function writes(): array
    {
        return ['create' => ['create'], 'add' => ['add']];
    }

    #[DataProvider('writes')]
    public function test_writes_need_manage(string $write): void
    {
        $schedule = PrintSchedule::factory()->create();
        $headers = $this->as([PermissionName::ViewPrintSchedule]);
        $ids = [$this->ready()->id];

        $response = $write === 'create'
            ? $this->postJson(self::URL, ['order_ids' => $ids], $headers)
            : $this->postJson(self::URL."/{$schedule->id}/entries", ['version' => 1, 'order_ids' => $ids], $headers);

        $response->assertForbidden();
    }

    public function test_create_dispatches_one_change_after_commit(): void
    {
        Event::fake([PrintScheduleChanged::class]);

        $this->postJson(self::URL, ['order_ids' => [$this->ready()->id]], $this->manager())->assertCreated();

        $scheduleId = PrintSchedule::query()->firstOrFail()->id;
        Event::assertDispatchedTimes(PrintScheduleChanged::class, 1);
        Event::assertDispatched(
            PrintScheduleChanged::class,
            fn (PrintScheduleChanged $e) => $e->scheduleId === $scheduleId && $e->change === PrintScheduleChange::Created,
        );
    }

    public function test_add_dispatches_one_change_and_a_failed_write_dispatches_none(): void
    {
        Event::fake([PrintScheduleChanged::class]);
        $schedule = PrintSchedule::factory()->create();
        $headers = $this->manager();

        $this->postJson(self::URL."/{$schedule->id}/entries", [
            'version' => 1,
            'order_ids' => [$this->ready()->id, $this->orderWith(OrderStatus::Designing)->id],
        ], $headers)->assertStatus(422);
        $this->postJson(self::URL, ['order_ids' => [$this->ready()->id]], $headers)->assertStatus(422);

        Event::assertNotDispatched(PrintScheduleChanged::class);

        $this->postJson(self::URL."/{$schedule->id}/entries", ['version' => 1, 'order_ids' => [$this->ready()->id]], $headers)->assertOk();

        Event::assertDispatchedTimes(PrintScheduleChanged::class, 1);
        Event::assertDispatched(PrintScheduleChanged::class, fn (PrintScheduleChanged $e) => $e->change === PrintScheduleChange::OrdersAdded);
    }
}
