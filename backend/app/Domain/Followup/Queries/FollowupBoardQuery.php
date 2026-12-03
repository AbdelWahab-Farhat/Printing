<?php

declare(strict_types=1);

namespace App\Domain\Followup\Queries;

use App\Domain\Followup\Enums\FollowupOutcome;
use App\Domain\Followup\Enums\FollowupStatus;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Followup\Support\FollowupCalendar;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\Order;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Query\Builder as QueryBuilder;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * «لوحة المتابعة» — what was done and what came of it, by period and employee (R7).
 *
 * Per employee:
 * - **done**: tasks she closed with an outcome inside the period;
 * - **open**: tasks on her list now, due by the end of the period;
 * - **late**: the open ones due before today, and the tasks that left her already late — moved
 *   on a day of the period (or after it) past their due day (D9: Huda on leave, her late tasks
 *   go to Reem; the board keeps them as Huda's late, and they are Reem's too while she holds
 *   them late);
 * - **due**: done, open and those moved-away late tasks, each task once — everything that was
 *   hers to do;
 * - **attempts / contacts / customers**: every recorded attempt, those where somebody answered,
 *   and how many different customers answered;
 * - **outcomes**: attempts per answer;
 * - **orders**: confirmed orders credited to her — direct and after contact, count and value
 *   ({@see FollowupAttribution}).
 *
 * Totals count each task, customer and order once, so they are not always the sum of the rows.
 */
final class FollowupBoardQuery
{
    public function __construct(
        private readonly FollowupAttribution $attribution,
        private readonly FollowupWorkers $workers,
    ) {}

    /**
     * @return array<string, mixed>
     */
    public function __invoke(string $from, string $to, int $windowDays, ?int $userId = null): array
    {
        $today = FollowupCalendar::today();
        $start = FollowupCalendar::startOf($from);
        $end = FollowupCalendar::startOf(FollowupCalendar::addDays($to, 1));
        $openUpTo = min($to, $today);

        $doneTasks = CustomerFollowup::query()
            ->where('status', FollowupStatus::Done->value)
            ->where('closed_at', '>=', $start)
            ->where('closed_at', '<', $end)
            ->whereNotNull('closed_by');

        $openTasks = CustomerFollowup::query()->open()
            ->whereDate('due_on', '<=', $openUpTo);

        $lateTasks = CustomerFollowup::query()->open()
            ->whereDate('due_on', '<', $today)
            ->whereDate('due_on', '<=', $to);

        // D9: a task that left an employee already late stays her late work for the period.
        $movedLate = DB::table('customer_followup_moves')
            ->whereColumn('due_on', '<', 'moved_on')
            ->where('moved_on', '>=', $from)
            ->where('due_on', '<=', $to)
            ->select('from_user_id as user_id', 'followup_id as task_id');

        $done = $this->countBy(clone $doneTasks, 'closed_by');
        $open = $this->countBy(clone $openTasks, 'assignee_id');

        $dueSets = $this->pairs($doneTasks, 'closed_by')
            ->union($this->pairs($openTasks, 'assignee_id'))
            ->union($movedLate);
        $lateSets = $this->pairs($lateTasks, 'assignee_id')->union($movedLate);

        $due = $this->distinctTasks($dueSets);
        $late = $this->distinctTasks($lateSets);

        $attempts = CustomerFollowupAttempt::query()
            ->where('contacted_at', '>=', $start)
            ->where('contacted_at', '<', $end);

        $outcomes = (clone $attempts)
            ->groupBy('user_id', 'outcome')
            ->select('user_id', 'outcome', DB::raw('count(*) as total'))
            ->get();

        $customers = (clone $attempts)
            ->where('outcome', '!=', FollowupOutcome::NoAnswer->value)
            ->groupBy('user_id')
            ->select('user_id', DB::raw('count(distinct customer_id) as total'))
            ->toBase()
            ->get()
            ->pluck('total', 'user_id');

        $customersTotal = (int) (clone $attempts)
            ->where('outcome', '!=', FollowupOutcome::NoAnswer->value)
            ->distinct()
            ->count('customer_id');

        $credits = $this->attribution->credits($from, $to, $windowDays);

        $userIds = collect($this->workers->ids())
            ->merge($due->keys())->merge($late->keys())->merge($outcomes->pluck('user_id'))
            ->merge(array_column($credits, 'user_id'))
            ->map(fn ($id): int => (int) $id)
            ->unique()
            ->when($userId !== null, fn ($ids) => $ids->filter(fn (int $id) => $id === $userId))
            ->values();

        $names = User::query()->whereIn('id', $userIds)->pluck('name', 'id');

        $rows = $userIds->map(function (int $id) use ($names, $due, $done, $open, $late, $outcomes, $customers, $credits): array {
            $mine = $outcomes->where('user_id', $id);
            $orders = array_values(array_filter($credits, fn (array $credit) => $credit['user_id'] === $id));

            return [
                'user' => ['id' => $id, 'name' => (string) ($names[$id] ?? '—')],
                ...$this->tasks(
                    (int) ($due[$id] ?? 0),
                    (int) ($done[$id] ?? 0),
                    (int) ($open[$id] ?? 0),
                    (int) ($late[$id] ?? 0),
                ),
                ...$this->contacts($mine, (int) ($customers[$id] ?? 0)),
                'orders' => $this->orderTotals($orders),
            ];
        })->sortBy('user.name')->values()->all();

        $visibleCredits = $userId === null
            ? $credits
            : array_values(array_filter($credits, fn (array $credit) => $credit['user_id'] === $userId));

        $allOutcomes = $userId === null ? $outcomes : $outcomes->where('user_id', $userId);

        return [
            'from' => $from,
            'to' => $to,
            'order_window_days' => $windowDays,
            'totals' => [
                ...$this->tasks(
                    $this->distinctTotal($dueSets, $userId),
                    array_sum(array_column($rows, 'done')),
                    array_sum(array_column($rows, 'open')),
                    $this->distinctTotal($lateSets, $userId),
                ),
                ...$this->contacts($allOutcomes, $userId === null ? $customersTotal : (int) ($customers[$userId] ?? 0)),
                'orders' => $this->orderTotals($visibleCredits),
            ],
            'employees' => $rows,
            'orders' => array_map(fn (array $credit): array => [
                'id' => $credit['order']->id,
                'code' => $credit['order']->code,
                'customer_name' => $credit['order']->customer?->name,
                'placed_at' => $credit['order']->placed_at?->toIso8601String(),
                'grand_total' => (string) $credit['order']->grand_total,
                'kind' => $credit['kind'],
                'user' => ['id' => $credit['user_id'], 'name' => (string) ($names[$credit['user_id']] ?? '—')],
            ], array_reverse($visibleCredits)),
        ];
    }

    /**
     * @param  Builder<CustomerFollowup>  $query
     * @return Collection<int|string, int|string> key => count
     */
    private function countBy(Builder $query, string $column)
    {
        return $query->groupBy($column)
            ->select($column, DB::raw('count(*) as total'))
            ->toBase()
            ->get()
            ->pluck('total', $column);
    }

    /**
     * (user_id, task_id) of the tasks a query finds, owned through `$column`.
     *
     * @param  Builder<CustomerFollowup>  $query
     */
    private function pairs(Builder $query, string $column): QueryBuilder
    {
        return (clone $query)->toBase()->select("{$column} as user_id", 'id as task_id');
    }

    /**
     * Different tasks per employee in a union of (user_id, task_id).
     *
     * @return Collection<int|string, int|string> user id => count
     */
    private function distinctTasks(QueryBuilder $pairs)
    {
        return DB::query()->fromSub($pairs, 'tasks')
            ->whereNotNull('user_id')
            ->groupBy('user_id')
            ->select('user_id', DB::raw('count(distinct task_id) as total'))
            ->get()
            ->pluck('total', 'user_id');
    }

    /** Different tasks in a union of (user_id, task_id) — one employee's, or everybody's. */
    private function distinctTotal(QueryBuilder $pairs, ?int $userId): int
    {
        return (int) DB::query()->fromSub($pairs, 'tasks')
            ->whereNotNull('user_id')
            ->when($userId !== null, fn ($query) => $query->where('user_id', $userId))
            ->distinct()
            ->count('task_id');
    }

    /**
     * @return array{due: int, done: int, open: int, late: int}
     */
    private function tasks(int $due, int $done, int $open, int $late): array
    {
        return ['due' => $due, 'done' => $done, 'open' => $open, 'late' => $late];
    }

    /**
     * @param  Collection<int, mixed>  $outcomes  rows of user_id, outcome, total
     * @return array{attempts: int, contacts: int, customers_contacted: int, outcomes: list<array{key: string, label: string, count: int}>}
     */
    private function contacts($outcomes, int $customers): array
    {
        $counts = [];

        foreach ($outcomes as $row) {
            $key = $row->outcome instanceof FollowupOutcome ? $row->outcome->value : (string) $row->outcome;
            $counts[$key] = ($counts[$key] ?? 0) + (int) $row->total;
        }

        return [
            'attempts' => array_sum($counts),
            'contacts' => array_sum($counts) - ($counts[FollowupOutcome::NoAnswer->value] ?? 0),
            'customers_contacted' => $customers,
            'outcomes' => array_map(fn (FollowupOutcome $outcome): array => [
                'key' => $outcome->value,
                'label' => $outcome->label(),
                'count' => $counts[$outcome->value] ?? 0,
            ], FollowupOutcome::cases()),
        ];
    }

    /**
     * @param  list<array{order: Order, kind: string}>  $credits
     * @return array<string, array{count: int, value: string}>
     */
    private function orderTotals(array $credits): array
    {
        $totals = [];

        foreach ([FollowupAttribution::DIRECT, FollowupAttribution::AFTER_CONTACT] as $kind) {
            $mine = array_filter($credits, fn (array $credit) => $credit['kind'] === $kind);
            $value = '0.00';

            foreach ($mine as $credit) {
                $value = bcadd($value, (string) $credit['order']->grand_total, 2);
            }

            $totals[$kind] = ['count' => count($mine), 'value' => $value];
        }

        return $totals;
    }
}
