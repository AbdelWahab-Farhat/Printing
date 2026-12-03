<?php

declare(strict_types=1);

namespace App\Domain\Followup\Actions;

use App\Domain\Followup\Exceptions\FollowupRefused;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Queries\FollowupWorkers;
use App\Domain\Followup\Support\FollowupMoves;
use App\Domain\Identity\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * Moves open tasks to another worker — one task, or everything an employee holds (D9: Huda on
 * leave, her seven tasks go to Reem in one action). The due day stays, so a late task stays late.
 *
 * Each move is logged ({@see FollowupMoves}), so the board keeps a task that was already late as
 * the late work of the one it sat with.
 */
final class ReassignFollowups
{
    public function __construct(private readonly FollowupWorkers $workers) {}

    public function one(CustomerFollowup $task, User $to, ?User $by = null): CustomerFollowup
    {
        $this->guard($to);

        return DB::transaction(function () use ($task, $to, $by): CustomerFollowup {
            $task = CustomerFollowup::query()->lockForUpdate()->findOrFail($task->id);

            if (! $task->isOpen()) {
                throw FollowupRefused::taskIsClosed();
            }

            FollowupMoves::record([$task], (int) $to->id, $by?->id);
            $task->forceFill(['assignee_id' => $to->id])->save();

            return $task;
        });
    }

    /**
     * `$from`'s open tasks to `$to` — all of them, or only the ones in `$taskIds`. Ids that are
     * not `$from`'s, or no longer open, are left where they are. Returns how many moved.
     *
     * @param  list<int>|null  $taskIds
     */
    public function all(User $from, User $to, ?array $taskIds = null, ?User $by = null): int
    {
        $this->guard($to);

        return DB::transaction(function () use ($from, $to, $taskIds, $by): int {
            $tasks = CustomerFollowup::query()->open()
                ->where('assignee_id', $from->id)
                ->when($taskIds !== null, fn ($query) => $query->whereIn('id', $taskIds))
                ->lockForUpdate()
                ->get(['id', 'assignee_id', 'due_on']);

            if ($tasks->isEmpty()) {
                return 0;
            }

            FollowupMoves::record($tasks, (int) $to->id, $by?->id);

            return CustomerFollowup::query()
                ->whereIn('id', $tasks->modelKeys())
                ->update(['assignee_id' => $to->id, 'updated_at' => now()]);
        });
    }

    private function guard(User $to): void
    {
        if (! $this->workers->isWorker($to)) {
            throw FollowupRefused::notAWorker();
        }
    }
}
