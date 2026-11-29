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
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * «لوحة المتابعة» — what was done and what came of it, by period and employee (R7).
 *
 * Per employee:
 * - **done**: tasks she closed with an outcome inside the period;
 * - **open / late**: tasks on her list now, due by the end of the period (late = before today);
 * - **due** = done + open — everything that was hers to do;
 * - **attempts / contacts / customers**: every recorded attempt, those where somebody answered,
 *   and how many different customers answered;
 * - **outcomes**: attempts per answer;
 * - **orders**: confirmed orders credited to her — direct and after contact, count and value
 *   ({@see FollowupAttribution}).
 *
 * Totals count each customer and each order once, so they are not always the sum of the rows.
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

        $done = $this->countBy(CustomerFollowup::query()
            ->where('status', FollowupStatus::Done->value)
            ->where('closed_at', '>=', $start)
            ->where('closed_at', '<', $end)
            ->whereNotNull('closed_by'), 'closed_by');

        $open = $this->countBy(CustomerFollowup::query()->open()
            ->whereDate('due_on', '<=', $openUpTo), 'assignee_id');

        $late = $this->countBy(CustomerFollowup::query()->open()
            ->whereDate('due_on', '<', $today)
            ->whereDate('due_on', '<=', $to), 'assignee_id');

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
            ->merge($done->keys())->merge($open->keys())->merge($outcomes->pluck('user_id'))
            ->merge(array_column($credits, 'user_id'))
            ->map(fn ($id): int => (int) $id)
            ->unique()
            ->when($userId !== null, fn ($ids) => $ids->filter(fn (int $id) => $id === $userId))
            ->values();

        $names = User::query()->whereIn('id', $userIds)->pluck('name', 'id');

        $rows = $userIds->map(function (int $id) use ($names, $done, $open, $late, $outcomes, $customers, $credits): array {
            $mine = $outcomes->where('user_id', $id);
            $orders = array_values(array_filter($credits, fn (array $credit) => $credit['user_id'] === $id));

            return [
                'user' => ['id' => $id, 'name' => (string) ($names[$id] ?? '—')],
                ...$this->tasks((int) ($done[$id] ?? 0), (int) ($open[$id] ?? 0), (int) ($late[$id] ?? 0)),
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
                    array_sum(array_column($rows, 'done')),
                    array_sum(array_column($rows, 'open')),
                    array_sum(array_column($rows, 'late')),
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
     * @return array{due: int, done: int, open: int, late: int}
     */
    private function tasks(int $done, int $open, int $late): array
    {
        return ['due' => $done + $open, 'done' => $done, 'open' => $open, 'late' => $late];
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
