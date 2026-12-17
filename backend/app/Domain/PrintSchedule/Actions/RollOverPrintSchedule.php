<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use App\Domain\PrintSchedule\Events\PrintScheduleChanged;
use App\Domain\PrintSchedule\Exceptions\PrintScheduleAlreadyActive;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use App\Domain\PrintSchedule\Support\PrintCompletion;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;

/**
 * Closes the schedule and opens the next one with the unfinished orders already in it, then the
 * new orders after them, all in one transaction: if anything fails, nothing happened, so no
 * order is ever lost between two schedules.
 *
 * The old schedule is closed before the new row is inserted because only one may be active.
 * New ids are checked against the new schedule after the carried entries are in it, so an id
 * that is already being carried is refused by name.
 */
final class RollOverPrintSchedule
{
    public function __construct(
        private readonly LockPrintScheduleForWrite $lock,
        private readonly FreezePrintSchedule $freeze,
        private readonly GuardSchedulableOrders $guard,
    ) {}

    /**
     * @param  list<int>  $newOrderIds
     * @return PrintSchedule the new schedule
     */
    public function __invoke(PrintSchedule $schedule, int $version, array $newOrderIds, User $actor): PrintSchedule
    {
        try {
            return DB::transaction(function () use ($schedule, $version, $newOrderIds, $actor): PrintSchedule {
                $locked = ($this->lock)($schedule, $version);

                $entries = $this->freeze->entriesOf($locked);

                // Not printed, not archived, still on the press road; a design-bound order stays behind.
                $carried = $entries->filter(fn (PrintScheduleEntry $entry): bool => ! $entry->isCompleted()
                    && $entry->order !== null
                    && ! $entry->order->trashed()
                    && PrintCompletion::isSchedulable($entry->order->status))->values();

                ($this->freeze)($locked, $actor, $carried->modelKeys(), $entries);

                $next = PrintSchedule::openFor($actor);

                $position = 0;
                foreach ($carried as $entry) {
                    (new PrintScheduleEntry)->forceFill([
                        'print_schedule_id' => $next->getKey(),
                        'order_id' => $entry->order_id,
                        'position' => ++$position,
                        'carried_from_entry_id' => $entry->getKey(),
                        'added_by' => $entry->added_by,
                    ])->save();
                }

                foreach (($this->guard)($newOrderIds, $next) as $order) {
                    (new PrintScheduleEntry)->forceFill([
                        'print_schedule_id' => $next->getKey(),
                        'order_id' => $order->getKey(),
                        'position' => ++$position,
                        'added_by' => $actor->getKey(),
                    ])->save();
                }

                DB::afterCommit(fn () => PrintScheduleChanged::dispatch($next->getKey(), PrintScheduleChange::RolledOver));

                return $next;
            });
        } catch (UniqueConstraintViolationException) {
            throw PrintScheduleAlreadyActive::make();
        }
    }
}
