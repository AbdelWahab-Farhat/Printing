<?php

declare(strict_types=1);

namespace App\Domain\Followup\Queries;

use App\Domain\Followup\Enums\FollowupStatus;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Followup\Support\FollowupCalendar;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;

/**
 * The reads behind «متابعة العملاء»: an employee's list for today, and a customer's log.
 *
 * Every task comes with what the card shows beside the reason — the customer's last real order
 * and last attempt — read in two queries for the whole list, never one per row.
 */
final class FollowupListQuery
{
    /** What a task card draws. */
    public const TASK_RELATIONS = ['customer.socialLinks', 'assignee', 'order'];

    /**
     * Open tasks due on or before `$today`: late ones first, then callback, delivery, lapsed.
     *
     * @return Collection<int, CustomerFollowup>
     */
    public function today(int $assigneeId, string $today): Collection
    {
        $tasks = CustomerFollowup::query()->open()
            ->with(self::TASK_RELATIONS)
            ->where('assignee_id', $assigneeId)
            ->whereDate('due_on', '<=', $today)
            ->get();

        $sorted = $tasks->sort(function (CustomerFollowup $a, CustomerFollowup $b): int {
            return [$a->due_on->toDateString(), -$a->reason->priority(), $a->id]
                <=> [$b->due_on->toDateString(), -$b->reason->priority(), $b->id];
        })->values();

        return $this->decorate(new Collection($sorted->all()));
    }

    /**
     * Every open task of one employee, whatever its due day — for «نقل المهام». Oldest due first.
     *
     * @return Collection<int, CustomerFollowup>
     */
    public function openOf(int $assigneeId): Collection
    {
        return CustomerFollowup::query()->open()
            ->with(self::TASK_RELATIONS)
            ->where('assignee_id', $assigneeId)
            ->orderBy('due_on')
            ->orderBy('id')
            ->get();
    }

    /**
     * The tasks this employee closed with an outcome today, latest first — the «المنجزة اليوم»
     * tab. Each carries its closing attempt as `lastAttempt`: the answer, the note, the order.
     *
     * @return Collection<int, CustomerFollowup>
     */
    public function doneTodayTasks(int $userId, string $today): Collection
    {
        $tasks = CustomerFollowup::query()
            ->with(self::TASK_RELATIONS)
            ->where('status', FollowupStatus::Done->value)
            ->where('closed_by', $userId)
            ->where('closed_at', '>=', FollowupCalendar::startOf($today))
            ->orderByDesc('closed_at')
            ->orderByDesc('id')
            ->get();

        return $this->decorate($tasks);
    }

    /** Tasks this employee closed today — the «أنجزت اليوم» count. */
    public function doneToday(int $userId, string $today): int
    {
        return CustomerFollowup::query()
            ->where('status', FollowupStatus::Done->value)
            ->where('closed_by', $userId)
            ->where('closed_at', '>=', FollowupCalendar::startOf($today))
            ->count();
    }

    /**
     * A customer's log, newest first (R6).
     *
     * @return Collection<int, CustomerFollowupAttempt>
     */
    public function attempts(int $customerId, int $limit = 100): Collection
    {
        return CustomerFollowupAttempt::query()
            ->with(['user', 'order'])
            ->where('customer_id', $customerId)
            ->orderByDesc('contacted_at')
            ->orderByDesc('id')
            ->limit($limit)
            ->get();
    }

    /** The customer's open task — today's or a callback still ahead. */
    public function openTaskOf(int $customerId): ?CustomerFollowup
    {
        $task = CustomerFollowup::query()->open()
            ->with(self::TASK_RELATIONS)
            ->where('customer_id', $customerId)
            ->first();

        return $task === null ? null : $this->decorate(new Collection([$task]))->first();
    }

    /**
     * Stamps `last_order_at` and `last_attempt` on each task.
     *
     * An open task's `last_attempt` is the customer's latest, whatever task it was on. A closed
     * task's is its own closing attempt (CUSTOMER-FOLLOWUP-API.md §Task): a later call to the
     * same customer — a callback the next morning — must not take its place on «المنجزة اليوم».
     *
     * @param  Collection<int, CustomerFollowup>  $tasks
     * @return Collection<int, CustomerFollowup>
     */
    private function decorate(Collection $tasks): Collection
    {
        $customerIds = $tasks->pluck('customer_id')->unique()->values()->all();

        if ($customerIds === []) {
            return $tasks;
        }

        $closedIds = $tasks->reject(fn (CustomerFollowup $task) => $task->isOpen())->pluck('id')->all();

        $lastOrders = Order::query()
            ->whereIn('customer_id', $customerIds)
            ->whereNotIn('status', [OrderStatus::Cancelled->value, OrderStatus::RequestRejected->value])
            ->groupBy('customer_id')
            ->select('customer_id', DB::raw('max(coalesce(placed_at, created_at)) as last_at'))
            ->pluck('last_at', 'customer_id');

        $lastAttempts = CustomerFollowupAttempt::query()
            ->with('user')
            ->whereIn('id', CustomerFollowupAttempt::query()
                ->whereIn('customer_id', $customerIds)
                ->groupBy('customer_id')
                ->select(DB::raw('max(id)')))
            ->get()
            ->keyBy('customer_id');

        $closingAttempts = $closedIds === [] ? new Collection : CustomerFollowupAttempt::query()
            ->with('user')
            ->whereIn('id', CustomerFollowupAttempt::query()
                ->whereIn('followup_id', $closedIds)
                ->groupBy('followup_id')
                ->select(DB::raw('max(id)')))
            ->get()
            ->keyBy('followup_id');

        foreach ($tasks as $task) {
            $at = $lastOrders[$task->customer_id] ?? null;
            $task->setAttribute('last_order_at', $at !== null ? CarbonImmutable::parse((string) $at, 'UTC') : null);
            $task->setRelation('lastAttempt', $task->isOpen()
                ? ($lastAttempts[$task->customer_id] ?? null)
                : ($closingAttempts[$task->id] ?? null));
        }

        return $tasks;
    }
}
