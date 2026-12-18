<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Application\Realtime\Events\PrintScheduleUpdated;
use App\Application\Realtime\Listeners\BroadcastScheduledOrderChange;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Events\OrderStatusChanged;
use App\Domain\Order\Events\OrderStatusUndone;
use App\Domain\Order\Models\Order;
use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Defer\DeferredCallbackCollection;
use Illuminate\Support\Facades\Event;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * The print schedule is live: every schedule write, and every change to an order inside the
 * active schedule, becomes one signal on `print-schedule`.
 *
 * Signals are sent after the response (`defer`). HTTP tests get them at the end of the request;
 * the order-side tests that never make a request run the deferred work by hand with `settle()`.
 * Arranging orders and lines queues signals too, so each test settles before it starts listening.
 */
class PrintScheduleRealtimeTest extends TestCase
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

    /** Runs the work deferred to the end of the request, as the framework would after a response. */
    private function settle(): void
    {
        app(DeferredCallbackCollection::class)->invoke();
    }

    /** An active schedule holding two entries; returns it with the first entry. */
    private function scheduleOfTwo(): array
    {
        $schedule = PrintSchedule::factory()->create();
        $first = $this->entryFor($schedule, $this->ready(), 1);
        $this->entryFor($schedule, $this->ready(), 2);

        return [$schedule, $first];
    }

    /** @return array<string, array{0: string, 1: PrintScheduleChange}> */
    public static function writes(): array
    {
        return [
            'create' => ['create', PrintScheduleChange::Created],
            'add' => ['add', PrintScheduleChange::OrdersAdded],
            'remove' => ['remove', PrintScheduleChange::OrderRemoved],
            'reorder' => ['reorder', PrintScheduleChange::Reordered],
            'close' => ['close', PrintScheduleChange::Closed],
            'roll over' => ['rollOver', PrintScheduleChange::RolledOver],
        ];
    }

    #[DataProvider('writes')]
    public function test_each_schedule_write_broadcasts_once(string $write, PrintScheduleChange $change): void
    {
        // Arrange
        $headers = $this->manager();
        [$schedule, $first] = $write === 'create' ? [null, null] : $this->scheduleOfTwo();
        $extra = $this->ready();
        $this->settle();
        Event::fake([PrintScheduleUpdated::class]);

        // Act
        $response = match ($write) {
            'create' => $this->postJson(self::URL, ['order_ids' => [$extra->id]], $headers),
            'add' => $this->postJson(self::URL."/{$schedule->id}/entries", ['version' => 1, 'order_ids' => [$extra->id]], $headers),
            'remove' => $this->deleteJson(self::URL."/{$schedule->id}/entries/{$first->id}?version=1", [], $headers),
            'reorder' => $this->putJson(self::URL."/{$schedule->id}/sequence", [
                'version' => 1,
                'entry_ids' => $schedule->entries()->orderByDesc('position')->pluck('id')->all(),
            ], $headers),
            'close' => $this->postJson(self::URL."/{$schedule->id}/close", ['version' => 1], $headers),
            'rollOver' => $this->postJson(self::URL."/{$schedule->id}/roll-over", ['version' => 1, 'order_ids' => []], $headers),
        };

        // Assert
        $response->assertSuccessful();
        Event::assertDispatchedTimes(PrintScheduleUpdated::class, 1);
        Event::assertDispatched(
            PrintScheduleUpdated::class,
            fn (PrintScheduleUpdated $e) => $e->change === $change
                && $e->scheduleId === (int) ($write === 'create' || $write === 'rollOver'
                    ? $response->json('data.id')
                    : $schedule->id),
        );
    }

    public function test_a_scheduled_order_changing_status_broadcasts(): void
    {
        // Arrange
        [$schedule, $entry] = $this->scheduleOfTwo();
        $this->settle();
        Event::fake([PrintScheduleUpdated::class]);

        // Act
        OrderStatusChanged::dispatch($entry->order_id, OrderStatus::ReadyToPrint, OrderStatus::Printing, null, false);
        $this->settle();

        // Assert
        Event::assertDispatchedTimes(PrintScheduleUpdated::class, 1);
        Event::assertDispatched(
            PrintScheduleUpdated::class,
            fn (PrintScheduleUpdated $e) => $e->scheduleId === $schedule->id && $e->change === PrintScheduleChange::OrderChanged,
        );
    }

    public function test_undo_archive_and_restore_of_a_scheduled_order_broadcast(): void
    {
        // Arrange
        [, $entry] = $this->scheduleOfTwo();
        $order = $entry->order;
        $this->settle();
        Event::fake([PrintScheduleUpdated::class]);

        // Act
        OrderStatusUndone::dispatch($order->id, OrderStatus::Ready, OrderStatus::Printing, null, 'test');
        $this->settle();
        $order->delete();
        $this->settle();
        $order->restore();
        $this->settle();

        // Assert
        Event::assertDispatchedTimes(PrintScheduleUpdated::class, 3);
    }

    public function test_an_unscheduled_order_changing_status_is_silent(): void
    {
        // Arrange
        $this->scheduleOfTwo();
        $outsider = $this->ready();
        $this->settle();
        Event::fake([PrintScheduleUpdated::class]);

        // Act
        OrderStatusChanged::dispatch($outsider->id, OrderStatus::ReadyToPrint, OrderStatus::Printing, null, false);
        $outsider->delete();
        $this->settle();

        // Assert
        Event::assertNotDispatched(PrintScheduleUpdated::class);
    }

    public function test_an_order_in_a_closed_or_removed_entry_is_silent(): void
    {
        // Arrange
        $closed = PrintSchedule::factory()->closed()->create();
        $inClosed = $this->entryFor($closed, $this->ready(), 1);
        [, $removed] = $this->scheduleOfTwo();
        $removed->delete();
        $this->settle();
        Event::fake([PrintScheduleUpdated::class]);

        // Act
        OrderStatusChanged::dispatch($inClosed->order_id, OrderStatus::ReadyToPrint, OrderStatus::Printing, null, false);
        OrderStatusChanged::dispatch($removed->order_id, OrderStatus::ReadyToPrint, OrderStatus::Printing, null, false);
        $this->settle();

        // Assert
        Event::assertNotDispatched(PrintScheduleUpdated::class);
    }

    public function test_editing_three_lines_of_a_scheduled_order_broadcasts_once(): void
    {
        // Arrange
        [, $entry] = $this->scheduleOfTwo();
        $order = $entry->order;
        $lines = [
            $this->lineOn($order, '1'),
            $this->lineOn($order, '2'),
            $this->lineOn($order, '3'),
        ];
        $this->settle();
        Event::fake([PrintScheduleUpdated::class]);

        // Act
        foreach ($lines as $line) {
            $line->update(['quantity' => '9']);
        }
        $lines[0]->delete();
        $this->settle();

        // Assert
        Event::assertDispatchedTimes(PrintScheduleUpdated::class, 1);
    }

    public function test_one_signal_covers_many_scheduled_orders(): void
    {
        // Arrange
        [, $entry] = $this->scheduleOfTwo();
        $other = PrintScheduleEntry::query()->where('position', 2)->firstOrFail();
        $this->settle();
        Event::fake([PrintScheduleUpdated::class]);

        // Act
        OrderStatusChanged::dispatch($entry->order_id, OrderStatus::ReadyToPrint, OrderStatus::Printing, null, true);
        OrderStatusChanged::dispatch($other->order_id, OrderStatus::ReadyToPrint, OrderStatus::Printing, null, true);
        $this->settle();

        // Assert
        Event::assertDispatchedTimes(PrintScheduleUpdated::class, 1);
    }

    public function test_signals_survive_a_request_whose_deferred_callbacks_were_dropped(): void
    {
        // Arrange
        [$schedule, $entry] = $this->scheduleOfTwo();
        $this->settle();
        app(BroadcastScheduledOrderChange::class)->queue($entry->order_id);

        // Act: a failed request drops its callbacks and its scoped instances are reset.
        $this->swap(DeferredCallbackCollection::class, new DeferredCallbackCollection);
        app()->forgetScopedInstances();
        Event::fake([PrintScheduleUpdated::class]);
        app(BroadcastScheduledOrderChange::class)->queue($entry->order_id);
        $this->settle();

        // Assert
        Event::assertDispatchedTimes(PrintScheduleUpdated::class, 1);
        Event::assertDispatched(PrintScheduleUpdated::class, fn ($e) => $e->scheduleId === $schedule->id);
    }

    public function test_the_payload_is_only_an_id_and_a_reason(): void
    {
        // Arrange
        $event = new PrintScheduleUpdated(7, PrintScheduleChange::Reordered);

        // Act
        $payload = $event->broadcastWith();

        // Assert
        $this->assertSame(['schedule_id' => 7, 'change' => 'reordered'], $payload);
        $this->assertSame('print_schedule.changed', $event->broadcastAs());
        $this->assertSame(['private-print-schedule'], array_map(fn ($c) => $c->name, $event->broadcastOn()));
    }
}
