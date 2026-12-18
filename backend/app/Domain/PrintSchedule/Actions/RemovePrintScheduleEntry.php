<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use App\Domain\PrintSchedule\Events\PrintScheduleChanged;
use App\Domain\PrintSchedule\Exceptions\PrintScheduleEntryIsCompleted;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Illuminate\Support\Facades\DB;

/**
 * Takes one not-yet-printed order out of the schedule and closes up the positions.
 *
 * Any not-completed entry may go, including design, shortage, cancelled and archived orders. The
 * entry is soft-deleted, so the order can be added again; the order itself is never touched.
 */
final class RemovePrintScheduleEntry
{
    public function __construct(private readonly LockPrintScheduleForWrite $lock) {}

    public function __invoke(PrintSchedule $schedule, int $version, PrintScheduleEntry $entry, User $actor): PrintSchedule
    {
        return DB::transaction(function () use ($schedule, $version, $entry): PrintSchedule {
            $locked = ($this->lock)($schedule, $version);

            // One query for the rows and what "completed" reads; archived orders stay loadable.
            $entries = $locked->entries()->with('order')->orderBy('position')->get();
            $target = $entries->firstWhere('id', $entry->getKey());

            // Removed by another session between the route binding and the lock.
            abort_if($target === null, 404);

            if ($target->isCompleted()) {
                throw PrintScheduleEntryIsCompleted::make($target->order->code);
            }

            $target->delete();

            $position = 0;
            foreach ($entries->where('id', '!=', $target->getKey()) as $remaining) {
                $position++;

                if ($remaining->position !== $position) {
                    $remaining->forceFill(['position' => $position])->save();
                }
            }

            $locked->forceFill(['version' => $locked->version + 1])->save();

            DB::afterCommit(fn () => PrintScheduleChanged::dispatch($locked->getKey(), PrintScheduleChange::OrderRemoved));

            return $locked;
        });
    }
}
