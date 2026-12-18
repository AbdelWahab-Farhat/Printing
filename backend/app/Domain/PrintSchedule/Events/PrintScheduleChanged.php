<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Events;

use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use Illuminate\Foundation\Events\Dispatchable;

/**
 * A schedule was written. Dispatched only after the write's transaction commits, so a listener
 * never announces a change that was rolled back.
 */
final readonly class PrintScheduleChanged
{
    use Dispatchable;

    public function __construct(
        public int $scheduleId,
        public PrintScheduleChange $change,
    ) {}
}
