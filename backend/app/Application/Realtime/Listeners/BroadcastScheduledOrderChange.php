<?php

declare(strict_types=1);

namespace App\Application\Realtime\Listeners;

use App\Application\Realtime\Events\PrintScheduleUpdated;
use App\Domain\Order\Events\OrderStatusChanged;
use App\Domain\Order\Events\OrderStatusUndone;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;

use function Illuminate\Support\defer;

/**
 * Tells the schedule screens when an order inside the active schedule changed, since the figures
 * and each entry's completed state are read live from the orders.
 *
 * Scoped (one instance per request or job, reset between them), so one request shares one set of
 * pending order ids and a dropped deferred callback cannot leave a long-lived process stuck: editing three lines of an
 * order, or moving twenty orders in a batch, ends in one signal after the response. The first
 * `queue()` registers the single `defer`; it answers "which of these are in the active schedule"
 * with one query and clears the set.
 */
final class BroadcastScheduledOrderChange
{
    /** @var array<int, true> */
    private array $pending = [];

    private bool $scheduled = false;

    public function handleStatusChanged(OrderStatusChanged|OrderStatusUndone $event): void
    {
        $this->queue($event->orderId);
    }

    /** Heard for an order archived or restored. */
    public function handleOrder(Order $order): void
    {
        $this->queue((int) $order->getKey());
    }

    /** Heard for a line saved or deleted. */
    public function handleLine(OrderItem $line): void
    {
        $this->queue((int) $line->order_id);
    }

    public function queue(int $orderId): void
    {
        $this->pending[$orderId] = true;

        if ($this->scheduled) {
            return;
        }

        $this->scheduled = true;
        // `always`: a request that fails after committing a change must still tell the screens.
        defer(fn () => $this->flush(), always: true);
    }

    private function flush(): void
    {
        $ids = array_keys($this->pending);
        $this->pending = [];
        $this->scheduled = false;

        if ($ids === []) {
            return;
        }

        // Soft-deleted entries and soft-deleted or closed schedules drop out: the entry's own and
        // the schedule's global scopes apply inside whereHas.
        $scheduleId = PrintScheduleEntry::query()
            ->whereIn('order_id', $ids)
            ->whereHas('schedule', fn ($schedule) => $schedule->active())
            ->value('print_schedule_id');

        if ($scheduleId !== null) {
            event(new PrintScheduleUpdated((int) $scheduleId, PrintScheduleChange::OrderChanged));
        }
    }
}
