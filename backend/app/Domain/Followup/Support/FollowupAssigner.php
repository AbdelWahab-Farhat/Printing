<?php

declare(strict_types=1);

namespace App\Domain\Followup\Support;

use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use Illuminate\Support\Facades\DB;

/**
 * Who a new task goes to (D6): the customer's own employee when there is one, else whoever has
 * the fewest tasks today.
 */
final class FollowupAssigner
{
    /**
     * Open tasks due on or before `$today`, per worker — zero for a worker with none.
     *
     * @param  list<int>  $workerIds
     * @return array<int, int>
     */
    public function loads(string $today, array $workerIds): array
    {
        $loads = array_fill_keys($workerIds, 0);

        if ($workerIds === []) {
            return $loads;
        }

        CustomerFollowup::query()->open()
            ->whereIn('assignee_id', $workerIds)
            ->whereDate('due_on', '<=', $today)
            ->groupBy('assignee_id')
            ->select('assignee_id', DB::raw('count(*) as total'))
            ->get()
            ->each(function ($row) use (&$loads): void {
                $loads[(int) $row->assignee_id] = (int) $row->total;
            });

        return $loads;
    }

    /**
     * The employee who last tried each customer within `ownerDays`, when that employee is still a
     * worker — «a customer goes back to her».
     *
     * @param  list<int>  $customerIds
     * @param  list<int>  $workerIds
     * @return array<int, int> customer id => user id
     */
    public function owners(array $customerIds, array $workerIds, string $today, int $ownerDays): array
    {
        if ($customerIds === [] || $workerIds === [] || $ownerDays <= 0) {
            return [];
        }

        $since = FollowupCalendar::startOf(FollowupCalendar::addDays($today, -$ownerDays + 1));
        $owners = [];

        CustomerFollowupAttempt::query()
            ->whereIn('customer_id', $customerIds)
            ->where('contacted_at', '>=', $since)
            ->orderBy('customer_id')
            ->orderByDesc('contacted_at')
            ->orderByDesc('id')
            ->get(['customer_id', 'user_id'])
            ->each(function (CustomerFollowupAttempt $attempt) use (&$owners): void {
                $owners[(int) $attempt->customer_id] ??= (int) $attempt->user_id;
            });

        return array_filter($owners, fn (int $userId): bool => in_array($userId, $workerIds, true));
    }

    /**
     * The worker with the fewest tasks; ties go to the lower id, so a run is repeatable.
     *
     * @param  array<int, int>  $loads
     */
    public function leastLoaded(array $loads): ?int
    {
        if ($loads === []) {
            return null;
        }

        $best = null;

        foreach ($loads as $userId => $load) {
            if ($best === null || $load < $loads[$best] || ($load === $loads[$best] && $userId < $best)) {
                $best = $userId;
            }
        }

        return $best;
    }
}
