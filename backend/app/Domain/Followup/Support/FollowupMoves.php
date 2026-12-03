<?php

declare(strict_types=1);

namespace App\Domain\Followup\Support;

use App\Domain\Followup\Models\CustomerFollowup;
use Illuminate\Support\Facades\DB;

/**
 * The log of tasks changing hands (`customer_followup_moves`), so the board can keep a task that
 * was already late as the late work of the employee it sat with (D9) after it moves on.
 *
 * Every move goes through {@see record()}: the admin's «نقل» (one task or all of them) and the
 * morning run handing on the tasks of someone who lost the work grant.
 */
final class FollowupMoves
{
    /**
     * Logs that `$tasks` left their current holder for `$toUserId`. Call it before the
     * assignee changes; a task already with `$toUserId` is not a move and is skipped.
     *
     * @param  iterable<CustomerFollowup>  $tasks  each with `id`, `assignee_id` and `due_on`
     * @param  int|null  $movedBy  null when the system moved them
     */
    public static function record(iterable $tasks, int $toUserId, ?int $movedBy): void
    {
        $now = now();
        $today = FollowupCalendar::today();
        $rows = [];

        foreach ($tasks as $task) {
            if ((int) $task->assignee_id === $toUserId) {
                continue;
            }

            $rows[] = [
                'followup_id' => $task->id,
                'from_user_id' => $task->assignee_id,
                'to_user_id' => $toUserId,
                'moved_by' => $movedBy,
                'due_on' => $task->due_on->toDateString(),
                'moved_on' => $today,
                'moved_at' => $now,
                'created_at' => $now,
                'updated_at' => $now,
            ];
        }

        foreach (array_chunk($rows, 500) as $chunk) {
            DB::table('customer_followup_moves')->insert($chunk);
        }
    }
}
