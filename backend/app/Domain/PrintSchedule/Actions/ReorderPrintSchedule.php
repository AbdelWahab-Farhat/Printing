<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\PrintSchedule\Enums\PrintScheduleChange;
use App\Domain\PrintSchedule\Events\PrintScheduleChanged;
use App\Domain\PrintSchedule\Exceptions\PrintScheduleEntryIsCompleted;
use App\Domain\PrintSchedule\Exceptions\PrintScheduleSequenceMismatch;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use Illuminate\Support\Facades\DB;

/**
 * Saves a new order for the schedule's entries. Printed entries keep their exact position; the
 * rest move freely around them.
 */
final class ReorderPrintSchedule
{
    public function __construct(private readonly LockPrintScheduleForWrite $lock) {}

    /**
     * @param  list<int>  $entryIds  every entry id of the schedule, in the wanted order
     */
    public function __invoke(PrintSchedule $schedule, int $version, array $entryIds, User $actor): PrintSchedule
    {
        return DB::transaction(function () use ($schedule, $version, $entryIds): PrintSchedule {
            $locked = ($this->lock)($schedule, $version);

            $current = $locked->entries()->with('order')->orderBy('position')->get();

            $currentIds = $current->pluck('id')->map(fn ($id) => (int) $id)->all();
            $sent = array_map('intval', $entryIds);

            $sortedSent = $sent;
            $sortedCurrent = $currentIds;
            sort($sortedSent);
            sort($sortedCurrent);

            // Equal sorted lists also rule out duplicates, missing and foreign ids.
            if ($sortedSent !== $sortedCurrent) {
                throw PrintScheduleSequenceMismatch::make();
            }

            foreach ($current->values() as $index => $entry) {
                if ($entry->isCompleted() && $sent[$index] !== (int) $entry->getKey()) {
                    throw PrintScheduleEntryIsCompleted::make($entry->order->code);
                }
            }

            $byId = $current->keyBy('id');

            foreach ($sent as $index => $id) {
                $entry = $byId[$id];

                if ($entry->position !== $index + 1) {
                    $entry->forceFill(['position' => $index + 1])->save();
                }
            }

            $locked->forceFill(['version' => $locked->version + 1])->save();

            DB::afterCommit(fn () => PrintScheduleChanged::dispatch($locked->getKey(), PrintScheduleChange::Reordered));

            return $locked;
        });
    }
}
