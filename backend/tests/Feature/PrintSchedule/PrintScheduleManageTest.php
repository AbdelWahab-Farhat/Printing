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
use Illuminate\Support\Facades\Event;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\Support\GivesPrintableArtwork;
use Tests\TestCase;

class PrintScheduleManageTest extends TestCase
{
    use GivesPrintableArtwork, PrintScheduleTestHelpers, RefreshDatabase;

    private const URL = '/api/v1/print-schedules';

    private const COMPLETED = 'مكتملة الطباعة — لا تُزال ولا يتغيّر ترتيبها';

    private const MISMATCH = 'الترتيب المرسل لا يطابق طلبيات الجدول — حدّث الجدول وأعد المحاولة';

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

    /**
     * A schedule with one entry per status, in position order.
     *
     * @param  list<OrderStatus>  $statuses
     * @return array{0: PrintSchedule, 1: list<PrintScheduleEntry>}
     */
    private function scheduleOf(array $statuses, bool $closed = false): array
    {
        $schedule = $closed ? PrintSchedule::factory()->closed()->create() : PrintSchedule::factory()->create();
        $entries = [];

        foreach ($statuses as $i => $status) {
            $entries[] = $this->entryFor($schedule, $this->orderWith($status, [['10']]), $i + 1);
        }

        return [$schedule, $entries];
    }

    /** @return list<int> */
    private function positions(PrintSchedule $schedule): array
    {
        return $schedule->entries()->orderBy('position')->pluck('position')->all();
    }

    private function remove(PrintSchedule $schedule, PrintScheduleEntry $entry, ?int $version = null, ?array $headers = null)
    {
        $version ??= $schedule->fresh()->version;

        return $this->deleteJson(self::URL."/{$schedule->id}/entries/{$entry->id}?version={$version}", [], $headers ?? $this->manager());
    }

    private function reorder(PrintSchedule $schedule, array $ids, ?int $version = null)
    {
        $version ??= $schedule->fresh()->version;

        return $this->putJson(self::URL."/{$schedule->id}/sequence", ['version' => $version, 'entry_ids' => $ids], $this->manager());
    }

    public function test_remove_closes_up_positions_and_keeps_the_order_status(): void
    {
        Event::fake([PrintScheduleChanged::class]);
        [$schedule, $entries] = $this->scheduleOf(array_fill(0, 4, OrderStatus::ReadyToPrint));
        $order = $entries[1]->order;
        $before = $order->fresh();

        $response = $this->remove($schedule, $entries[1])
            ->assertOk()
            ->assertJsonPath('message', 'تمت إزالة الطلبية من الجدول');

        $this->assertSame([1, 2, 3], $response->json('data.entries.*.position'));
        $this->assertSame([1, 2, 3], $this->positions($schedule));
        $this->assertSame([$entries[0]->id, $entries[2]->id, $entries[3]->id], $response->json('data.entries.*.id'));
        $this->assertSame(2, $schedule->fresh()->version);

        $after = $order->fresh();
        $this->assertSame($before->status, $after->status);
        $this->assertTrue($before->updated_at->equalTo($after->updated_at));

        Event::assertDispatched(PrintScheduleChanged::class, fn ($e) => $e->change === PrintScheduleChange::OrderRemoved);
        Event::assertDispatchedTimes(PrintScheduleChanged::class, 1);
    }

    public function test_a_completed_entry_cannot_be_removed(): void
    {
        Event::fake([PrintScheduleChanged::class]);
        [$schedule, $entries] = $this->scheduleOf([OrderStatus::Ready, OrderStatus::ReadyToPrint]);

        $this->remove($schedule, $entries[0])
            ->assertStatus(422)
            ->assertJsonPath('message', "الطلبية {$entries[0]->order->code} ".self::COMPLETED);

        $this->assertSame(2, $schedule->entries()->count());
        $this->assertSame(1, $schedule->fresh()->version);
        Event::assertNotDispatched(PrintScheduleChanged::class);
    }

    public function test_an_order_cancelled_after_printing_cannot_be_removed(): void
    {
        [$schedule, $entries] = $this->scheduleOf([OrderStatus::Cancelled, OrderStatus::ReadyToPrint]);
        $entries[0]->order->forceFill(['ready_at' => now()])->save();

        $this->remove($schedule, $entries[0])
            ->assertStatus(422)
            ->assertJsonPath('message', "الطلبية {$entries[0]->order->code} ".self::COMPLETED);

        $this->assertSame(2, $schedule->entries()->count());
    }

    public function test_an_archived_entry_can_be_removed(): void
    {
        [$schedule, $entries] = $this->scheduleOf([OrderStatus::ReadyToPrint, OrderStatus::ReadyToPrint, OrderStatus::ReadyToPrint]);
        $entries[1]->order->delete();

        $response = $this->remove($schedule, $entries[1])->assertOk();

        $this->assertSame([1, 2], $response->json('data.entries.*.position'));
    }

    public function test_a_design_shortage_or_cancelled_entry_can_be_removed(): void
    {
        [$schedule, $entries] = $this->scheduleOf([OrderStatus::Designing, OrderStatus::Shortage, OrderStatus::Cancelled]);

        foreach ($entries as $entry) {
            $this->remove($schedule, $entry)->assertOk();
        }

        $this->assertSame(0, $schedule->entries()->count());
    }

    public function test_removed_order_can_be_added_again(): void
    {
        [$schedule, $entries] = $this->scheduleOf([OrderStatus::ReadyToPrint, OrderStatus::ReadyToPrint]);
        $order = $entries[0]->order;

        $this->remove($schedule, $entries[0])->assertOk();

        $this->postJson(self::URL."/{$schedule->id}/entries", ['version' => 2, 'order_ids' => [$order->id]], $this->manager())
            ->assertOk()
            ->assertJsonPath('data.entries.1.order_id', $order->id)
            ->assertJsonPath('data.entries.1.position', 2);
    }

    public function test_a_foreign_or_removed_entry_is_404(): void
    {
        [$schedule, $entries] = $this->scheduleOf([OrderStatus::ReadyToPrint, OrderStatus::ReadyToPrint]);
        [, $foreign] = $this->scheduleOf([OrderStatus::ReadyToPrint], closed: true);

        $this->remove($schedule, $foreign[0])->assertNotFound();

        $this->remove($schedule, $entries[0])->assertOk();
        $this->remove($schedule, $entries[0], 2)->assertNotFound();
    }

    public function test_remove_needs_a_version_and_the_manage_permission(): void
    {
        [$schedule, $entries] = $this->scheduleOf([OrderStatus::ReadyToPrint]);

        $this->deleteJson(self::URL."/{$schedule->id}/entries/{$entries[0]->id}", [], $this->manager())
            ->assertStatus(422)
            ->assertJsonValidationErrors('version');

        $this->remove($schedule, $entries[0], 1, $this->as([PermissionName::ViewPrintSchedule]))->assertForbidden();
    }

    public function test_reorder_moves_incomplete_entries_around_fixed_completed_ones(): void
    {
        Event::fake([PrintScheduleChanged::class]);
        [$schedule, [$a, $b, $c, $d, $e]] = $this->scheduleOf([
            OrderStatus::Ready, OrderStatus::ReadyToPrint, OrderStatus::Printing, OrderStatus::Delivered, OrderStatus::ReadyToPrint,
        ]);
        $orderStatuses = Order::query()->orderBy('id')->pluck('status')->all();

        $response = $this->reorder($schedule, [$a->id, $e->id, $c->id, $d->id, $b->id])
            ->assertOk()
            ->assertJsonPath('message', 'تم حفظ الترتيب');

        $this->assertSame([$a->id, $e->id, $c->id, $d->id, $b->id], $response->json('data.entries.*.id'));
        $this->assertSame([1, 2, 3, 4, 5], $response->json('data.entries.*.position'));
        $this->assertSame(2, $schedule->fresh()->version);
        $this->assertSame($orderStatuses, Order::query()->orderBy('id')->pluck('status')->all());

        Event::assertDispatchedTimes(PrintScheduleChanged::class, 1);
        Event::assertDispatched(PrintScheduleChanged::class, fn ($e) => $e->change === PrintScheduleChange::Reordered);
    }

    public function test_reorder_refuses_moving_a_completed_entry(): void
    {
        [$schedule, [$a, $b, $c]] = $this->scheduleOf([OrderStatus::Ready, OrderStatus::ReadyToPrint, OrderStatus::ReadyToPrint]);

        $this->reorder($schedule, [$b->id, $a->id, $c->id])
            ->assertStatus(422)
            ->assertJsonPath('message', "الطلبية {$a->order->code} ".self::COMPLETED);

        $this->assertSame([$a->id, $b->id, $c->id], $schedule->entries()->orderBy('position')->pluck('id')->all());
        $this->assertSame(1, $schedule->fresh()->version);
    }

    /** @return array<string, array{0: callable(list<int>, int): list<int>}> */
    public static function badSequences(): array
    {
        return [
            'missing id' => [fn (array $ids, int $foreign) => [$ids[1], $ids[0]]],
            'foreign id' => [fn (array $ids, int $foreign) => [$ids[0], $foreign, $ids[2]]],
            'extra id' => [fn (array $ids, int $foreign) => [...$ids, $foreign]],
            'duplicate id' => [fn (array $ids, int $foreign) => [$ids[0], $ids[0], $ids[1]]],
            'empty' => [fn (array $ids, int $foreign) => []],
        ];
    }

    public function test_reorder_refuses_entry_ids_that_are_not_a_list(): void
    {
        [$schedule, $entries] = $this->scheduleOf(array_fill(0, 3, OrderStatus::ReadyToPrint));

        // A JSON object, with string keys and with keys that do not start at zero.
        $this->reorder($schedule, ['a' => $entries[0]->id])->assertStatus(422)->assertJsonValidationErrors('entry_ids');
        $this->reorder($schedule, [1 => $entries[0]->id, 2 => $entries[1]->id, 3 => $entries[2]->id])
            ->assertStatus(422)
            ->assertJsonValidationErrors('entry_ids');

        $this->assertSame(1, $schedule->fresh()->version);
    }

    #[DataProvider('badSequences')]
    public function test_reorder_refuses_a_missing_foreign_or_duplicate_id(callable $build): void
    {
        [$schedule, $entries] = $this->scheduleOf(array_fill(0, 3, OrderStatus::ReadyToPrint));
        [, $foreign] = $this->scheduleOf([OrderStatus::ReadyToPrint], closed: true);
        $ids = array_map(fn ($e) => $e->id, $entries);

        $this->reorder($schedule, $build($ids, $foreign[0]->id))->assertStatus(422);

        $this->assertSame($ids, $schedule->entries()->orderBy('position')->pluck('id')->all());
        $this->assertSame(1, $schedule->fresh()->version);
    }

    public function test_a_foreign_id_reads_as_a_sequence_mismatch(): void
    {
        [$schedule, $entries] = $this->scheduleOf([OrderStatus::ReadyToPrint, OrderStatus::ReadyToPrint]);
        [, $foreign] = $this->scheduleOf([OrderStatus::ReadyToPrint], closed: true);

        $this->reorder($schedule, [$entries[0]->id, $foreign[0]->id])
            ->assertStatus(422)
            ->assertJsonPath('message', self::MISMATCH);
    }

    public function test_a_removed_entry_id_is_a_sequence_mismatch(): void
    {
        [$schedule, $entries] = $this->scheduleOf(array_fill(0, 3, OrderStatus::ReadyToPrint));
        $this->remove($schedule, $entries[2])->assertOk();

        $this->reorder($schedule, [$entries[1]->id, $entries[0]->id, $entries[2]->id], 2)
            ->assertStatus(422)
            ->assertJsonPath('message', self::MISMATCH);
    }

    public function test_status_changes_never_reorder(): void
    {
        [$schedule, [$a, $b, $c]] = $this->scheduleOf(array_fill(0, 3, OrderStatus::Printing));
        $this->givePrintableArtwork($b->order);
        // Stock was already taken when the order reached the press, so the move asks for no warehouse.
        $b->order->forceFill(['stock_deducted_at' => now()])->save();
        $headers = $this->as([PermissionName::ViewOrders, PermissionName::ManageOrders, PermissionName::MoveOrderToReady]);

        // The real status endpoint, so the domain's status-change side effects run too.
        $this->postJson("/api/v1/orders/{$b->order_id}/status", ['status' => OrderStatus::Ready->value], $headers)
            ->assertOk();

        $this->assertSame(OrderStatus::Ready, $b->order->fresh()->status);
        $this->assertSame([1, 2, 3], $this->positions($schedule));
        $this->assertSame([$a->id, $b->id, $c->id], $schedule->entries()->orderBy('position')->pluck('id')->all());
        $this->assertSame(1, $schedule->fresh()->version);
    }

    public function test_stale_version_on_remove_and_reorder_is_409(): void
    {
        Event::fake([PrintScheduleChanged::class]);
        [$schedule, $entries] = $this->scheduleOf([OrderStatus::ReadyToPrint, OrderStatus::ReadyToPrint]);
        $schedule->forceFill(['version' => 3])->save();

        $message = 'تغيّر الجدول من جلسة أخرى — حدّث الجدول وأعد المحاولة';

        $this->remove($schedule, $entries[0], 2)->assertStatus(409)->assertJsonPath('message', $message);
        $this->reorder($schedule, [$entries[1]->id, $entries[0]->id], 2)->assertStatus(409)->assertJsonPath('message', $message);

        $this->assertSame(2, $schedule->entries()->count());
        Event::assertNotDispatched(PrintScheduleChanged::class);
    }

    public function test_a_closed_schedule_takes_no_remove_or_reorder(): void
    {
        $schedule = PrintSchedule::factory()->closed()->create();
        $entry = $this->entryFor($schedule, $this->orderWith(OrderStatus::ReadyToPrint), 1);

        $this->remove($schedule, $entry, 1)->assertStatus(422);
        $this->reorder($schedule, [$entry->id], 1)->assertStatus(422);
    }
}
