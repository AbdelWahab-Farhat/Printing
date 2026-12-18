<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use App\Domain\PrintSchedule\Events\PrintScheduleChanged;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Illuminate\Support\Facades\DB;

/**
 * Appends orders after the last entry of the active schedule, all or nothing.
 */
final class AddOrdersToPrintSchedule
{
    public function __construct(
        private readonly LockPrintScheduleForWrite $lock,
        private readonly GuardSchedulableOrders $guard,
    ) {}

    /**
     * @param  list<int>  $orderIds
     */
    public function __invoke(PrintSchedule $schedule, int $version, array $orderIds, User $actor): PrintSchedule
    {
        return DB::transaction(function () use ($schedule, $version, $orderIds, $actor): PrintSchedule {
            $locked = ($this->lock)($schedule, $version);
            $orders = ($this->guard)($orderIds, $locked);

            $position = (int) $locked->entries()->max('position');

            foreach ($orders as $order) {
                (new PrintScheduleEntry)->forceFill([
                    'print_schedule_id' => $locked->getKey(),
                    'order_id' => $order->getKey(),
                    'position' => ++$position,
                    'added_by' => $actor->getKey(),
                ])->save();
            }

            $locked->forceFill(['version' => $locked->version + 1])->save();

            DB::afterCommit(fn () => PrintScheduleChanged::dispatch($locked->getKey(), PrintScheduleChange::OrdersAdded));

            return $locked;
        });
    }
}
