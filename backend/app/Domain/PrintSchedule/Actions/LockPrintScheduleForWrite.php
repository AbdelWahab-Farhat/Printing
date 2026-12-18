<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Actions;

use App\Domain\PrintSchedule\Exceptions\PrintScheduleIsClosed;
use App\Domain\PrintSchedule\Exceptions\PrintScheduleWasChanged;
use App\Domain\PrintSchedule\Models\PrintSchedule;

/**
 * The first step of every write to an existing schedule, inside the caller's transaction.
 *
 * Locks the row so two writers line up one behind the other, then checks the version the caller
 * read: a stale one means another session changed the schedule and the write must not land on a
 * list the caller never saw. The caller bumps `version` once per write.
 */
final class LockPrintScheduleForWrite
{
    public function __invoke(PrintSchedule $schedule, int $version): PrintSchedule
    {
        $locked = PrintSchedule::query()->whereKey($schedule->getKey())->lockForUpdate()->firstOrFail();

        if (! $locked->isActive()) {
            throw PrintScheduleIsClosed::make();
        }

        if ((int) $locked->version !== $version) {
            throw PrintScheduleWasChanged::make();
        }

        return $locked;
    }
}
