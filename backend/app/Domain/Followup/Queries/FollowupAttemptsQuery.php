<?php

declare(strict_types=1);

namespace App\Domain\Followup\Queries;

use App\Domain\Followup\Enums\FollowupOutcome;
use App\Domain\Followup\Enums\FollowupStatus;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Followup\Support\FollowupCalendar;
use Carbon\CarbonImmutable;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Query\Builder as QueryBuilder;
use Illuminate\Support\Facades\DB;

/**
 * The attempts behind a number on «لوحة المتابعة», one by one, newest first.
 *
 * Each scope lists exactly what {@see FollowupBoardQuery} counted for the same period and
 * employee, so a tapped number and the list it opens agree:
 *
 * - **attempts**: every attempt recorded in the period;
 * - **contacts**: those where somebody answered (everything but «لم يرد»);
 * - **done**: the attempt that closed each task closed in the period — a task's last attempt,
 *   recorded by the employee the board credits with closing it.
 *
 * `outcome` narrows any scope to one answer, which is what the board's outcome rows open.
 */
final class FollowupAttemptsQuery
{
    public const SCOPE_ATTEMPTS = 'attempts';

    public const SCOPE_CONTACTS = 'contacts';

    public const SCOPE_DONE = 'done';

    public const SCOPES = [self::SCOPE_ATTEMPTS, self::SCOPE_CONTACTS, self::SCOPE_DONE];

    /**
     * @return LengthAwarePaginator<int, CustomerFollowupAttempt>
     */
    public function __invoke(
        string $from,
        string $to,
        string $scope = self::SCOPE_ATTEMPTS,
        ?int $userId = null,
        ?FollowupOutcome $outcome = null,
        int $perPage = 20,
    ): LengthAwarePaginator {
        $start = FollowupCalendar::startOf($from);
        $end = FollowupCalendar::startOf(FollowupCalendar::addDays($to, 1));

        $query = CustomerFollowupAttempt::query()
            ->with(['customer', 'user', 'order'])
            ->when($userId !== null, fn (Builder $q) => $q->where('user_id', $userId))
            ->when($outcome !== null, fn (Builder $q) => $q->where('outcome', $outcome->value));

        if ($scope === self::SCOPE_DONE) {
            $this->closingAttempts($query, $start, $end);
        } else {
            $query->where('contacted_at', '>=', $start)->where('contacted_at', '<', $end);
        }

        if ($scope === self::SCOPE_CONTACTS) {
            $query->where('outcome', '!=', FollowupOutcome::NoAnswer->value);
        }

        return $query->orderByDesc('contacted_at')->orderByDesc('id')->paginate($perPage);
    }

    /**
     * Narrows to the last attempt of every task closed in the period. The board counts those
     * tasks by `closed_at`, so the period is read off the task, not off the attempt.
     *
     * @param  Builder<CustomerFollowupAttempt>  $query
     */
    private function closingAttempts(Builder $query, CarbonImmutable $start, CarbonImmutable $end): void
    {
        $query
            ->whereHas('followup', fn (Builder $task) => $task
                ->where('status', FollowupStatus::Done->value)
                ->whereNotNull('closed_by')
                ->where('closed_at', '>=', $start)
                ->where('closed_at', '<', $end))
            ->whereIn('id', fn (QueryBuilder $last) => $last
                ->from('customer_followup_attempts')
                ->whereNotNull('followup_id')
                ->whereNull('deleted_at')
                ->groupBy('followup_id')
                ->select(DB::raw('max(id)')));
    }
}
