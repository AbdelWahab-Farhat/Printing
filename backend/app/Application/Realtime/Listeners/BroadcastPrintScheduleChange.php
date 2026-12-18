<?php

declare(strict_types=1);

namespace App\Application\Realtime\Listeners;

use App\Application\Realtime\Events\PrintScheduleUpdated;
use App\Domain\PrintSchedule\Events\PrintScheduleChanged;

use function Illuminate\Support\defer;

/**
 * Turns a schedule write into the screens' signal. Sent after the response (`defer`), not through
 * a queue, so a sleeping Reverb never fails the write that already committed.
 */
final class BroadcastPrintScheduleChange
{
    public function handle(PrintScheduleChanged $event): void
    {
        defer(fn () => event(new PrintScheduleUpdated($event->scheduleId, $event->change)));
    }
}
