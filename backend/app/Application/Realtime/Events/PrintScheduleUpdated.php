<?php

declare(strict_types=1);

namespace App\Application\Realtime\Events;

use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use Illuminate\Broadcasting\PrivateChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcastNow;
use Illuminate\Contracts\Broadcasting\ShouldRescue;

/**
 * A signal to every open schedule screen that the schedule changed, so each one refetches.
 *
 * **An id and a reason only**: the figures and the entries depend on what the reader may see, and
 * the refetch computes them for that reader. Sending the schedule itself would also let a stale
 * payload overwrite a newer one that arrived first.
 */
final class PrintScheduleUpdated implements ShouldBroadcastNow, ShouldRescue
{
    public const NAME = 'print_schedule.changed';

    public function __construct(
        public readonly int $scheduleId,
        public readonly PrintScheduleChange $change,
    ) {}

    /**
     * @return array<int, PrivateChannel>
     */
    public function broadcastOn(): array
    {
        return [new PrivateChannel('print-schedule')];
    }

    public function broadcastAs(): string
    {
        return self::NAME;
    }

    /**
     * @return array<string, mixed>
     */
    public function broadcastWith(): array
    {
        return ['schedule_id' => $this->scheduleId, 'change' => $this->change->value];
    }
}
