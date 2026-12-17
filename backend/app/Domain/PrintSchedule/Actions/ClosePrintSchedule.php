<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use App\Domain\PrintSchedule\Events\PrintScheduleChanged;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use Illuminate\Support\Facades\DB;

/**
 * Closes the schedule with nothing carried over: the orders that were not printed simply stop
 * being scheduled (they are candidates again) and the closed schedule remembers them as such.
 */
final class ClosePrintSchedule
{
    public function __construct(
        private readonly LockPrintScheduleForWrite $lock,
        private readonly FreezePrintSchedule $freeze,
    ) {}

    public function __invoke(PrintSchedule $schedule, int $version, User $actor): PrintSchedule
    {
        return DB::transaction(function () use ($schedule, $version, $actor): PrintSchedule {
            $locked = ($this->lock)($schedule, $version);

            ($this->freeze)($locked, $actor, []);

            DB::afterCommit(fn () => PrintScheduleChanged::dispatch($locked->getKey(), PrintScheduleChange::Closed));

            return $locked;
        });
    }
}
