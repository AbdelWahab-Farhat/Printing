<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use App\Domain\PrintSchedule\Events\PrintScheduleChanged;
use App\Domain\PrintSchedule\Exceptions\PrintScheduleAlreadyActive;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;

/**
 * Opens a schedule from the chosen orders, in the order they were chosen.
 *
 * The active-schedule check is a courtesy for the common case; the partial unique indexes are
 * what actually stop two admins pressing the button at the same moment, and the loser of that
 * race reads the same Arabic refusal rather than a 500. The number is one past the highest ever
 * used, trashed schedules included, so a number is never reused.
 */
final class CreatePrintSchedule
{
    public function __construct(private readonly GuardSchedulableOrders $guard) {}

    /**
     * @param  list<int>  $orderIds
     */
    public function __invoke(array $orderIds, User $actor): PrintSchedule
    {
        try {
            return DB::transaction(function () use ($orderIds, $actor): PrintSchedule {
                if (PrintSchedule::query()->active()->exists()) {
                    throw PrintScheduleAlreadyActive::make();
                }

                $orders = ($this->guard)($orderIds);

                $schedule = PrintSchedule::openFor($actor);

                foreach ($orders->values() as $index => $order) {
                    (new PrintScheduleEntry)->forceFill([
                        'print_schedule_id' => $schedule->getKey(),
                        'order_id' => $order->getKey(),
                        'position' => $index + 1,
                        'added_by' => $actor->getKey(),
                    ])->save();
                }

                DB::afterCommit(fn () => PrintScheduleChanged::dispatch($schedule->getKey(), PrintScheduleChange::Created));

                return $schedule;
            });
        } catch (UniqueConstraintViolationException) {
            throw PrintScheduleAlreadyActive::make();
        }
    }
}
