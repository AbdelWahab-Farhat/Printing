<?php

declare(strict_types=1);

namespace App\Domain\Followup\Actions;

use App\Domain\Followup\Exceptions\FollowupRefused;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Queries\FollowupWorkers;
use App\Domain\Identity\Models\User;

/**
 * Moves open tasks to another worker — one task, or everything an employee holds (D9: Huda on
 * leave, her seven tasks go to Reem in one action). The due day stays, so a late task stays late.
 */
final class ReassignFollowups
{
    public function __construct(private readonly FollowupWorkers $workers) {}

    public function one(CustomerFollowup $task, User $to): CustomerFollowup
    {
        $this->guard($to);

        if (! $task->isOpen()) {
            throw FollowupRefused::taskIsClosed();
        }

        $task->forceFill(['assignee_id' => $to->id])->save();

        return $task;
    }

    /**
     * `$from`'s open tasks to `$to` — all of them, or only the ones in `$taskIds`. Ids that are
     * not `$from`'s, or no longer open, are left where they are. Returns how many moved.
     *
     * @param  list<int>|null  $taskIds
     */
    public function all(User $from, User $to, ?array $taskIds = null): int
    {
        $this->guard($to);

        return CustomerFollowup::query()->open()
            ->where('assignee_id', $from->id)
            ->when($taskIds !== null, fn ($query) => $query->whereIn('id', $taskIds))
            ->update(['assignee_id' => $to->id, 'updated_at' => now()]);
    }

    private function guard(User $to): void
    {
        if (! $this->workers->isWorker($to)) {
            throw FollowupRefused::notAWorker();
        }
    }
}
