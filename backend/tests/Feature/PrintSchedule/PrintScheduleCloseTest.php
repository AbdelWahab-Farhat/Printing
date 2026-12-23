<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use App\Domain\PrintSchedule\Enums\PrintScheduleStatus;
use App\Domain\PrintSchedule\Events\PrintScheduleChanged;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

class PrintScheduleCloseTest extends TestCase
{
    use PrintScheduleTestHelpers, RefreshDatabase;

    private const URL = '/api/v1/print-schedules';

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

    /**
     * Schedule 024: five entries of 10 bags, the first four "Ready" and the last still printing.
     *
     * @return array{0: PrintSchedule, 1: list<PrintScheduleEntry>}
     */
    private function ownerSchedule(): array
    {
        $schedule = PrintSchedule::factory()->create(['number' => 24]);
        $entries = [];

        foreach ([OrderStatus::Ready, OrderStatus::Ready, OrderStatus::Ready, OrderStatus::Ready, OrderStatus::Printing] as $i => $status) {
            $entries[] = $this->entryFor($schedule, $this->orderWith($status, [['10']]), $i + 1);
        }

        return [$schedule, $entries];
    }

    private function rollOver(PrintSchedule $schedule, array $orderIds = [], ?int $version = null)
    {
        return $this->postJson(self::URL."/{$schedule->id}/roll-over", [
            'version' => $version ?? $schedule->fresh()->version,
            'order_ids' => $orderIds,
        ], $this->manager());
    }

    private function close(PrintSchedule $schedule, ?int $version = null)
    {
        return $this->postJson(self::URL."/{$schedule->id}/close", ['version' => $version ?? $schedule->fresh()->version], $this->manager());
    }

    public function test_owner_roll_over_example(): void
    {
        [$old, $entries] = $this->ownerSchedule();
        $new = collect(range(1, 5))->map(fn () => $this->ready());

        $response = $this->rollOver($old, $new->pluck('id')->all())->assertCreated()
            ->assertJsonPath('message', 'تم إنشاء جدول جديد وترحيل المتبقي')
            ->assertJsonPath('data.number', 25)
            ->assertJsonPath('data.status', 'active')
            ->assertJsonPath('data.figures.orders_total', 6)
            ->assertJsonPath('data.figures.orders_completed', 0);

        $ids = collect($response->json('data.entries'))->pluck('order_id')->all();
        $this->assertSame([$entries[4]->order_id, ...$new->pluck('id')->all()], $ids);
        $this->assertSame([1, 2, 3, 4, 5, 6], collect($response->json('data.entries'))->pluck('position')->all());
        $this->assertTrue($response->json('data.entries.0.carried_in'));
        $this->assertFalse($response->json('data.entries.1.carried_in'));

        $this->getJson(self::URL."/{$old->id}", $this->manager())->assertOk()
            ->assertJsonPath('data.status', 'closed')
            ->assertJsonPath('data.figures.orders_total', 5)
            ->assertJsonPath('data.figures.orders_completed', 4)
            ->assertJsonPath('data.figures.orders_percent', 80)
            ->assertJsonPath('data.figures.carried_over', 1)
            ->assertJsonPath('data.figures.bags_total', '50.000')
            ->assertJsonPath('data.figures.bags_printed', '40.000')
            ->assertJsonPath('data.entries.4.carried_over', true)
            ->assertJsonPath('data.entries.0.carried_over', false);

        $old->refresh();
        $this->assertSame(2, $old->version);
        $this->assertNotNull($old->closed_at);
        $this->assertNotNull($old->closed_by);
    }

    public function test_add_instead_gives_ten_and_forty_percent(): void
    {
        [$schedule] = $this->ownerSchedule();
        $new = collect(range(1, 5))->map(fn () => $this->ready());

        $this->postJson(self::URL."/{$schedule->id}/entries", [
            'version' => 1,
            'order_ids' => $new->pluck('id')->all(),
        ], $this->manager())->assertOk()
            ->assertJsonPath('data.figures.orders_total', 10)
            ->assertJsonPath('data.figures.orders_completed', 4)
            ->assertJsonPath('data.figures.orders_percent', 40);
    }

    public function test_closed_figures_do_not_move_when_the_carried_order_finishes_later(): void
    {
        [$old, $entries] = $this->ownerSchedule();
        $new = $this->rollOver($old)->assertCreated();

        $carried = Order::query()->findOrFail($entries[4]->order_id);
        $carried->forceFill(['status' => OrderStatus::Ready])->save();

        $this->getJson(self::URL."/{$old->id}", $this->manager())->assertOk()
            ->assertJsonPath('data.figures.orders_percent', 80)
            ->assertJsonPath('data.entries.4.completed', false)
            ->assertJsonPath('data.entries.4.status', 'printing');

        $this->getJson(self::URL.'/active', $this->manager())->assertOk()
            ->assertJsonPath('data.id', $new->json('data.id'))
            ->assertJsonPath('data.entries.0.completed', true)
            ->assertJsonPath('data.figures.orders_percent', 100);
    }

    public function test_an_order_cancelled_after_printing_is_frozen_as_completed(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = $this->orderWith(OrderStatus::Cancelled, [['10']]);
        $order->forceFill(['ready_at' => now()])->save();
        $this->entryFor($schedule, $order, 1);

        $this->close($schedule)->assertOk()
            ->assertJsonPath('data.figures.orders_completed', 1)
            ->assertJsonPath('data.entries.0.completed', true)
            ->assertJsonPath('data.entries.0.status', 'cancelled');
    }

    public function test_a_closed_schedule_returns_its_frozen_values_not_the_live_ones(): void
    {
        [$schedule, $entries] = $this->ownerSchedule();
        $this->close($schedule)->assertOk();

        // The orders move on after the close: a printed one is walked back and a line grows.
        $entries[0]->order->forceFill(['status' => OrderStatus::Printing])->save();
        $entries[0]->order->items()->update(['quantity' => '99']);

        $response = $this->getJson(self::URL."/{$schedule->id}", $this->manager())->assertOk()
            ->assertJsonPath('data.figures.orders_completed', 4)
            ->assertJsonPath('data.figures.orders_percent', 80)
            ->assertJsonPath('data.figures.bags_total', '50.000')
            ->assertJsonPath('data.figures.bags_printed', '40.000');

        $first = $response->json('data.entries.0');
        $this->assertSame('ready', $first['status']);
        $this->assertTrue($first['completed']);
        $this->assertSame('10.000', $first['bags']);
    }

    public function test_roll_over_leaves_orders_that_left_the_press_road(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $stray = $this->orderWith(OrderStatus::Printing, [['10']]);
        $this->entryFor($schedule, $stray, 1);
        $stray->forceFill(['status' => OrderStatus::Designing])->save();

        $this->rollOver($schedule)->assertCreated()->assertJsonPath('data.figures.orders_total', 0);

        $this->getJson(self::URL."/{$schedule->id}", $this->manager())->assertOk()
            ->assertJsonPath('data.entries.0.status', 'designing')
            ->assertJsonPath('data.entries.0.completed', false)
            ->assertJsonPath('data.entries.0.carried_over', false)
            ->assertJsonPath('data.figures.carried_over', 0);
        $this->assertSame(OrderStatus::Designing, $stray->fresh()->status);
    }

    public function test_an_archived_order_is_not_carried(): void
    {
        $schedule = PrintSchedule::factory()->create();
        $order = $this->orderWith(OrderStatus::Printing, [['10']]);
        $this->entryFor($schedule, $order, 1);
        $order->delete();

        $this->rollOver($schedule)->assertCreated()->assertJsonPath('data.figures.orders_total', 0);
        $this->getJson(self::URL."/{$schedule->id}", $this->manager())->assertOk()
            ->assertJsonPath('data.entries.0.completed', false);
    }

    public function test_roll_over_with_no_new_orders_and_with_everything_completed(): void
    {
        $schedule = PrintSchedule::factory()->create();
        foreach ([1, 2, 3] as $i) {
            $this->entryFor($schedule, $this->orderWith(OrderStatus::Ready, [['10']]), $i);
        }

        $this->postJson(self::URL."/{$schedule->id}/roll-over", ['version' => 1], $this->manager())->assertCreated()
            ->assertJsonPath('data.status', 'active')
            ->assertJsonPath('data.entries', []);

        $this->getJson(self::URL."/{$schedule->id}", $this->manager())->assertOk()
            ->assertJsonPath('data.figures.orders_percent', 100)
            ->assertJsonPath('data.figures.carried_over', 0);
    }

    public function test_a_new_id_that_is_being_carried_is_refused_and_nothing_changes(): void
    {
        [$schedule, $entries] = $this->ownerSchedule();

        $this->rollOver($schedule, [$entries[4]->order_id])->assertStatus(422);

        $this->assertTrue($schedule->fresh()->isActive());
        $this->assertSame(1, PrintSchedule::query()->count());
    }

    public function test_close_unschedules_the_rest_and_freezes(): void
    {
        [$schedule, $entries] = $this->ownerSchedule();
        $stillPrinting = $entries[4]->order;

        $this->close($schedule)->assertOk()
            ->assertJsonPath('message', 'تم إغلاق الجدول')
            ->assertJsonPath('data.status', 'closed')
            ->assertJsonPath('data.figures.orders_percent', 80)
            ->assertJsonPath('data.figures.carried_over', 0)
            ->assertJsonPath('data.entries.4.carried_over', false);

        $this->assertSame(0, PrintSchedule::query()->active()->count());

        $codes = collect($this->getJson(self::URL.'/candidates', $this->manager())->assertOk()->json('data'))->pluck('id')->all();
        $this->assertContains($stillPrinting->id, $codes);
    }

    /** @return array<string, array{0: string}> */
    public static function writes(): array
    {
        return ['add' => ['add'], 'remove' => ['remove'], 'reorder' => ['reorder'], 'close' => ['close'], 'roll over' => ['rollover']];
    }

    #[DataProvider('writes')]
    public function test_a_closed_schedule_refuses_every_write(string $write): void
    {
        [$schedule, $entries] = $this->ownerSchedule();
        $this->close($schedule)->assertOk();
        $version = $schedule->fresh()->version;
        $headers = $this->manager();
        $id = $schedule->id;
        $entry = $entries[4]->id;

        $response = match ($write) {
            'add' => $this->postJson(self::URL."/{$id}/entries", ['version' => $version, 'order_ids' => [$this->ready()->id]], $headers),
            'remove' => $this->deleteJson(self::URL."/{$id}/entries/{$entry}?version={$version}", [], $headers),
            'reorder' => $this->putJson(self::URL."/{$id}/sequence", ['version' => $version, 'entry_ids' => collect($entries)->pluck('id')->all()], $headers),
            'close' => $this->postJson(self::URL."/{$id}/close", ['version' => $version], $headers),
            'rollover' => $this->postJson(self::URL."/{$id}/roll-over", ['version' => $version], $headers),
        };

        $response->assertStatus(422);
        $this->assertSame(1, PrintSchedule::query()->count());
    }

    public function test_roll_over_failing_halfway_changes_nothing(): void
    {
        Event::fake([PrintScheduleChanged::class]);
        [$old] = $this->ownerSchedule();
        $bad = $this->orderWith(OrderStatus::Designing, [['10']]);

        $this->rollOver($old, [$this->ready()->id, $bad->id])->assertStatus(422);

        $old->refresh();
        $this->assertSame(PrintScheduleStatus::Active, $old->status);
        $this->assertSame(1, $old->version);
        $this->assertNull($old->closed_at);
        $this->assertSame(1, PrintSchedule::withTrashed()->count());
        $this->assertSame(5, PrintScheduleEntry::withTrashed()->count());
        $this->assertSame(0, PrintScheduleEntry::query()->whereNotNull('status_at_close')->count());
        Event::assertNotDispatched(PrintScheduleChanged::class);
    }

    public function test_a_stale_version_is_a_conflict_and_nothing_closes(): void
    {
        [$schedule] = $this->ownerSchedule();

        $this->close($schedule, 7)->assertStatus(409);
        $this->rollOver($schedule, [], 7)->assertStatus(409);

        $this->assertTrue($schedule->fresh()->isActive());
    }

    public function test_close_and_roll_over_dispatch_one_change_each(): void
    {
        Event::fake([PrintScheduleChanged::class]);
        [$old] = $this->ownerSchedule();

        $new = $this->rollOver($old)->assertCreated()->json('data.id');
        Event::assertDispatchedTimes(PrintScheduleChanged::class, 1);
        Event::assertDispatched(PrintScheduleChanged::class, fn (PrintScheduleChanged $e) => $e->scheduleId === $new && $e->change === PrintScheduleChange::RolledOver);

        $this->close(PrintSchedule::query()->findOrFail($new))->assertOk();
        Event::assertDispatched(PrintScheduleChanged::class, fn (PrintScheduleChanged $e) => $e->scheduleId === $new && $e->change === PrintScheduleChange::Closed);
    }

    public function test_the_next_number_is_one_past_every_number_ever_used(): void
    {
        $gone = PrintSchedule::factory()->closed()->create(['number' => 40]);
        $gone->delete();
        $schedule = PrintSchedule::factory()->create(['number' => 24]);

        $this->rollOver($schedule)->assertCreated()->assertJsonPath('data.number', 41);
    }

    public function test_completing_everything_does_not_close(): void
    {
        $schedule = PrintSchedule::factory()->create();
        foreach ([1, 2] as $i) {
            $this->entryFor($schedule, $this->orderWith(OrderStatus::Ready, [['10']]), $i);
        }

        $this->getJson(self::URL.'/active', $this->manager())->assertOk()
            ->assertJsonPath('data.status', 'active')
            ->assertJsonPath('data.figures.orders_percent', 100);
        $this->assertTrue($schedule->fresh()->isActive());
    }

    public function test_past_list_needs_manage_and_is_newest_first(): void
    {
        $oldest = PrintSchedule::factory()->closed()->create(['closed_at' => now()->subDays(3)]);
        $tieA = PrintSchedule::factory()->closed()->create(['closed_at' => now()->subDay()]);
        $tieB = PrintSchedule::factory()->closed()->create(['closed_at' => $tieA->closed_at]);
        PrintSchedule::factory()->create();
        $this->entryFor($oldest, $this->orderWith(OrderStatus::Ready, [['10']]), 1);

        $this->getJson(self::URL, $this->as([PermissionName::ViewPrintSchedule]))->assertForbidden();

        $response = $this->getJson(self::URL, $this->manager())->assertOk();
        $this->assertSame([$tieB->id, $tieA->id, $oldest->id], collect($response->json('data'))->pluck('id')->all());
        $this->assertArrayNotHasKey('entries', $response->json('data.0'));
        $this->assertArrayHasKey('figures', $response->json('data.0'));
        $this->assertSame(['closed'], collect($response->json('data'))->pluck('status')->unique()->all());
    }

    public function test_past_list_clamps_per_page(): void
    {
        PrintSchedule::factory()->closed()->count(2)->create();

        $this->getJson(self::URL.'?per_page=500', $this->manager())->assertOk()->assertJsonPath('meta.per_page', 50);
        $this->getJson(self::URL.'?per_page=0', $this->manager())->assertOk()->assertJsonPath('meta.per_page', 1);
    }
}
