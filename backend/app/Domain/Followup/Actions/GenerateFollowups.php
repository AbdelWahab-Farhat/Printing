<?php

declare(strict_types=1);

namespace App\Domain\Followup\Actions;

use App\Domain\Followup\Enums\FollowupCancelReason;
use App\Domain\Followup\Enums\FollowupOutcome;
use App\Domain\Followup\Enums\FollowupReason;
use App\Domain\Followup\Enums\FollowupStatus;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Followup\Queries\FollowupOrders;
use App\Domain\Followup\Queries\FollowupWorkers;
use App\Domain\Followup\Support\FollowupAssigner;
use App\Domain\Followup\Support\FollowupCalendar;
use App\Domain\Followup\Support\FollowupMoves;
use App\Domain\Followup\Support\FollowupPolicy;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Settings\SettingsService;
use Illuminate\Database\Query\Builder;
use Illuminate\Support\Facades\DB;

/**
 * The morning run: closes what went stale, then makes today's tasks — CUSTOMER-FOLLOWUP-PLAN.md.
 *
 * **Idempotent** (D14). A second run the same day makes nothing new: post-delivery tasks are
 * keyed on their order, and the lapsed quota counts what was already handed out today. Runs — and
 * the callbacks RecordFollowupAttempt writes — are serialised by one advisory lock, so the check
 * for an open task before each insert cannot race; the partial unique index is the backstop.
 *
 * Order of work: sweep (D2, D4, D5) → move tasks off people who stopped being workers → on a
 * working day only, post-delivery (D2, D3) then lapsed (D1, D3, D7). Callbacks need no step:
 * they were made, with their day, when the contact was recorded.
 *
 * **One set of settings a day** (D7). The day's first run writes the settings it read to
 * `customer_followup_days`; any later run that day — a worker granted at noon, a missed morning —
 * makes its tasks with those, so a quota raised at noon reaches everybody tomorrow, as the
 * settings screen says. The same row remembers which workers a run of the day covered.
 */
final class GenerateFollowups
{
    /**
     * `pg_advisory_xact_lock` key — any constant no other lock in the app uses. Shared with
     * RecordFollowupAttempt, the only other writer of new tasks.
     */
    public const LOCK_KEY = 7_311_028;

    /** Takes the follow-up writers' lock for the rest of the current transaction. */
    public static function lock(): void
    {
        DB::select('select pg_advisory_xact_lock(?)', [self::LOCK_KEY]);
    }

    /**
     * The workers a run of `$day` has handed tasks to, or null when no run has happened that day.
     *
     * @return list<int>|null
     */
    public function coveredOn(string $day): ?array
    {
        $workerIds = DB::table('customer_followup_days')->where('day', $day)->value('worker_ids');

        return $workerIds === null ? null : array_values(array_map('intval', json_decode((string) $workerIds, true) ?: []));
    }

    /**
     * The settings `$today`'s tasks are made with: those its first run read, written down then
     * (D7). Called under the lock, so two first runs cannot both write the day.
     */
    private function dayPolicy(string $today): FollowupPolicy
    {
        $saved = DB::table('customer_followup_days')->where('day', $today)->value('policy');

        if ($saved !== null) {
            return FollowupPolicy::fromArray(json_decode((string) $saved, true) ?: []);
        }

        $policy = FollowupPolicy::fromSettings($this->settings->current());

        DB::table('customer_followup_days')->insert([
            'day' => $today,
            'policy' => json_encode($policy->toArray()),
            'worker_ids' => json_encode([]),
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        return $policy;
    }

    /**
     * Adds `$workerIds` to the workers `$today`'s runs have covered.
     *
     * @param  list<int>  $workerIds
     */
    private function cover(string $today, array $workerIds): void
    {
        $covered = array_values(array_unique([...($this->coveredOn($today) ?? []), ...$workerIds]));
        sort($covered);

        DB::table('customer_followup_days')->where('day', $today)->update([
            'worker_ids' => json_encode($covered),
            'updated_at' => now(),
        ]);
    }

    /** How far back a delivery is still picked up — covers off days and a missed run. */
    private const DELIVERY_CATCH_UP_DAYS = 7;

    /** Statuses that mean the order did not happen — they are not activity (D1). */
    private const DEAD_STATUSES = [OrderStatus::Cancelled, OrderStatus::RequestRejected];

    /** Statuses in which an order is finished with — anything else is an open order (D4). */
    private const FINISHED_STATUSES = [
        OrderStatus::Delivered,
        OrderStatus::Settled,
        OrderStatus::Cancelled,
        OrderStatus::RequestRejected,
    ];

    public function __construct(
        private readonly SettingsService $settings,
        private readonly FollowupWorkers $workers,
        private readonly FollowupAssigner $assigner,
    ) {}

    /**
     * @return array{cancelled: int, reassigned: int, delivered: int, lapsed: int}
     */
    public function __invoke(?string $today = null): array
    {
        $today ??= FollowupCalendar::today();

        return DB::transaction(function () use ($today): array {
            self::lock();

            $policy = $this->dayPolicy($today);
            $result = ['cancelled' => $this->sweep(), 'reassigned' => 0, 'delivered' => 0, 'lapsed' => 0];

            $workerIds = $this->workers->ids();
            $this->cover($today, $workerIds);

            if ($workerIds === []) {
                return $result;
            }

            $loads = $this->assigner->loads($today, $workerIds);
            $result['reassigned'] = $this->reassignOrphans($workerIds, $loads);

            if (FollowupCalendar::isOffDay($today, $policy->offDays)) {
                return $result;
            }

            $result['delivered'] = $this->delivered($today, $policy, $workerIds, $loads);
            $result['lapsed'] = $this->lapsed($today, $policy, $workerIds, $loads);

            return $result;
        });
    }

    /**
     * Closes open tasks the world has overtaken. Also run before an employee's list is read, so
     * a customer who ordered at eleven is off the list by twelve.
     *
     * @param  list<int>|null  $assigneeIds  Only these employees' tasks; null = everyone's.
     */
    public function sweep(?array $assigneeIds = null): int
    {
        $open = fn () => CustomerFollowup::query()->open()
            ->when($assigneeIds !== null, fn ($query) => $query->whereIn('assignee_id', $assigneeIds));

        $cancelled = $this->cancel(
            $open()->whereIn('customer_id', DB::table('customers')->whereNotNull('marketing_opt_out_at')->select('id')),
            FollowupCancelReason::OptedOut,
        );

        $cancelled += $this->cancel(
            $open()->whereIn('customer_id', DB::table('customers')
                ->where(fn (Builder $query) => $query->where('is_active', false)->orWhereNotNull('deleted_at'))
                ->select('id')),
            FollowupCancelReason::CustomerDeactivated,
        );

        // A confirmed order only (D4, D10): a request still waiting on review, or a «جديدة» order
        // still waiting on the deposit answer, leaves the task open — it may yet be refused.
        $cancelled += $this->cancel(
            $open()->where('reason', FollowupReason::Lapsed->value)
                ->whereExists(fn (Builder $query) => FollowupOrders::confirmed($query->from('orders')
                    ->select(DB::raw('1'))
                    ->whereNull('orders.deleted_at')
                    ->whereColumn('orders.customer_id', 'customer_followups.customer_id')
                    ->whereRaw('coalesce(orders.placed_at, orders.created_at) > customer_followups.created_at'))),
            FollowupCancelReason::OrderedOnTheirOwn,
        );

        $cancelled += $this->cancel(
            $open()->where('reason', FollowupReason::Delivered->value)
                ->whereNotExists(fn (Builder $query) => $query->from('orders')
                    ->select(DB::raw('1'))
                    ->whereColumn('orders.id', 'customer_followups.order_id')
                    ->whereNull('orders.deleted_at')
                    ->whereNotNull('orders.delivered_at')),
            FollowupCancelReason::DeliveryUndone,
        );

        return $cancelled;
    }

    /**
     * @param  \Illuminate\Database\Eloquent\Builder<CustomerFollowup>  $query
     */
    private function cancel(\Illuminate\Database\Eloquent\Builder $query, FollowupCancelReason $reason): int
    {
        return $query->update([
            'status' => FollowupStatus::Cancelled->value,
            'cancel_reason' => $reason->value,
            'closed_at' => now(),
            'updated_at' => now(),
        ]);
    }

    /**
     * Open tasks held by somebody who is no longer a worker go to whoever has fewest (D9).
     *
     * @param  list<int>  $workerIds
     * @param  array<int, int>  $loads
     */
    private function reassignOrphans(array $workerIds, array &$loads): int
    {
        $orphans = CustomerFollowup::query()->open()
            ->whereNotIn('assignee_id', $workerIds)
            ->orderBy('id')
            ->get(['id', 'assignee_id', 'due_on']);

        foreach ($orphans as $task) {
            $to = (int) $this->assigner->leastLoaded($loads);
            FollowupMoves::record([$task], $to, null);
            $task->forceFill(['assignee_id' => $to])->save();
            $loads[$to]++;
        }

        return $orphans->count();
    }

    /**
     * One post-delivery task per customer, for the latest delivery that came due (D2), unless
     * somebody spoke to them in the last few days (D3).
     *
     * @param  list<int>  $workerIds
     * @param  array<int, int>  $loads
     */
    private function delivered(string $today, FollowupPolicy $policy, array $workerIds, array &$loads): int
    {
        $lastDueDay = FollowupCalendar::addDays($today, -$policy->deliveredAfterDays);
        $windowStart = FollowupCalendar::startOf(FollowupCalendar::addDays($lastDueDay, -self::DELIVERY_CATCH_UP_DAYS + 1));
        $windowEnd = FollowupCalendar::startOf(FollowupCalendar::addDays($lastDueDay, 1));

        $orders = Order::query()
            ->whereNotNull('delivered_at')
            ->where('delivered_at', '>=', $windowStart)
            ->where('delivered_at', '<', $windowEnd)
            ->where(fn ($query) => $query->where('is_compensation', false)->orWhereNull('is_compensation'))
            ->whereIn('customer_id', $this->reachableCustomers())
            ->whereNotIn('customer_id', CustomerFollowup::query()->open()->select('customer_id'))
            // This delivery already has its call: a post-delivery task made after it. Two
            // deliveries close together share one task; a delivery after an earlier call gets
            // its own, on time (D2).
            ->whereNotExists(fn (Builder $query) => $query->from('customer_followups')
                ->select(DB::raw('1'))
                ->whereColumn('customer_followups.customer_id', 'orders.customer_id')
                ->where('customer_followups.reason', FollowupReason::Delivered->value)
                ->whereColumn('customer_followups.created_at', '>=', 'orders.delivered_at')
                ->whereNull('customer_followups.deleted_at'))
            ->whereNotIn('customer_id', $this->contactedSince(FollowupCalendar::addDays($today, -$policy->deliveredCooldownDays + 1)))
            ->orderByDesc('delivered_at')
            ->orderByDesc('id')
            ->get(['id', 'customer_id']);

        /** @var array<int, int> $latest customer id => order id */
        $latest = [];

        foreach ($orders as $order) {
            $latest[(int) $order->customer_id] ??= (int) $order->id;
        }

        $owners = $this->assigner->owners(array_keys($latest), $workerIds, $today, $policy->ownerDays);

        // The customers someone followed lately go back to her first; only then is the rest
        // shared out by load, so the balance counts every task the day already holds (D6).
        $owned = array_intersect_key($latest, $owners);
        $made = 0;

        foreach ($owned + array_diff_key($latest, $owners) as $customerId => $orderId) {
            $to = $owners[$customerId] ?? (int) $this->assigner->leastLoaded($loads);

            if ($this->make($customerId, FollowupReason::Delivered, $to, $today, $orderId)) {
                $loads[$to]++;
                $made++;
            }
        }

        return $made;
    }

    /**
     * Each worker's lapsed tasks, up to the daily quota (D1, D3, D7). Lapsed tasks still open from
     * earlier days, and those already handed out today, count towards it.
     *
     * @param  list<int>  $workerIds
     * @param  array<int, int>  $loads
     */
    private function lapsed(string $today, FollowupPolicy $policy, array $workerIds, array &$loads): int
    {
        $todayStart = FollowupCalendar::startOf($today);
        $needs = [];

        foreach ($workerIds as $workerId) {
            // Every lapsed task still open from an earlier day — left untouched, or moved to
            // today by a «لم يرد». Reading the due day instead would miss the second kind, and
            // two «لم يرد» yesterday would make seven today (D7).
            $carried = CustomerFollowup::query()->open()
                ->where('reason', FollowupReason::Lapsed->value)
                ->where('assignee_id', $workerId)
                ->where('created_at', '<', $todayStart)
                ->count();

            $handedOutToday = CustomerFollowup::query()
                ->where('reason', FollowupReason::Lapsed->value)
                ->where('assignee_id', $workerId)
                ->where('created_at', '>=', $todayStart)
                ->count();

            $needs[$workerId] = max(0, $policy->dailyQuota - $carried - $handedOutToday);
        }

        $total = array_sum($needs);

        if ($total === 0) {
            return 0;
        }

        $candidates = $this->lapsedCandidates($today, $policy, $total);
        $owners = $this->assigner->owners(array_map(fn ($row): int => (int) $row->id, $candidates), $workerIds, $today, $policy->ownerDays);
        $made = 0;

        foreach ($candidates as $row) {
            $customerId = (int) $row->id;
            $owner = $owners[$customerId] ?? null;
            $to = $owner !== null && $needs[$owner] > 0 ? $owner : $this->mostInNeed($needs, $loads);

            if ($to === null) {
                break;
            }

            if ($this->make($customerId, FollowupReason::Lapsed, $to, $today)) {
                $needs[$to]--;
                $loads[$to]++;
                $made++;
            }
        }

        return $made;
    }

    /**
     * Lapsed customers, those not tried for longest (or never) first, then the longest silent.
     *
     * @return list<object{id: int}>
     */
    private function lapsedCandidates(string $today, FollowupPolicy $policy, int $limit): array
    {
        $lastLiveOrder = $this->liveOrders(DB::query())
            ->selectRaw('max(coalesce(orders.placed_at, orders.created_at))')
            ->whereColumn('orders.customer_id', 'customers.id');

        $lastAttempt = fn (string $column) => DB::table('customer_followup_attempts')
            ->select($column)
            ->whereColumn('customer_followup_attempts.customer_id', 'customers.id')
            ->whereNull('customer_followup_attempts.deleted_at')
            ->orderByDesc('contacted_at')
            ->orderByDesc('id')
            ->limit(1);

        $inner = DB::table('customers')
            ->select('customers.id')
            ->selectSub($lastLiveOrder, 'last_order_at')
            ->selectSub($lastAttempt('contacted_at'), 'last_attempt_at')
            ->selectSub($lastAttempt('outcome'), 'last_outcome')
            ->whereIn('customers.id', $this->reachableCustomers())
            ->whereNotIn('customers.id', CustomerFollowup::query()->open()->select('customer_id'))
            // A customer with an order on its way is not lapsed, whatever the dates say (D4).
            ->whereNotExists(fn (Builder $query) => $query->from('orders')
                ->select(DB::raw('1'))
                ->whereColumn('orders.customer_id', 'customers.id')
                ->whereNull('orders.deleted_at')
                ->whereNotIn('orders.status', array_map(fn (OrderStatus $s) => $s->value, self::FINISHED_STATUSES)));

        $lapsedBefore = FollowupCalendar::startOf(FollowupCalendar::addDays($today, -$policy->lapsedDays + 1));
        $cooldownStart = FollowupCalendar::startOf(FollowupCalendar::addDays($today, -$policy->lapsedCooldownDays + 1));
        $notInterestedStart = FollowupCalendar::startOf(FollowupCalendar::addDays($today, -$policy->notInterestedCooldownDays + 1));

        return DB::query()->fromSub($inner, 'c')
            ->where('last_order_at', '<', $lapsedBefore)
            ->where(fn (Builder $query) => $query
                ->whereNull('last_attempt_at')
                ->orWhere(fn (Builder $query) => $query
                    ->where('last_attempt_at', '<', $cooldownStart)
                    ->where(fn (Builder $query) => $query
                        ->where('last_outcome', '!=', FollowupOutcome::NotInterested->value)
                        ->orWhere('last_attempt_at', '<', $notInterestedStart))))
            ->orderByRaw('last_attempt_at asc nulls first')
            ->orderBy('last_order_at')
            ->orderBy('id')
            ->limit($limit)
            ->get(['id'])
            ->all();
    }

    /**
     * The worker with the most of their quota still to fill; ties go to the lighter list, then
     * the lower id.
     *
     * @param  array<int, int>  $needs
     * @param  array<int, int>  $loads
     */
    private function mostInNeed(array $needs, array $loads): ?int
    {
        $best = null;

        foreach ($needs as $userId => $need) {
            if ($need <= 0) {
                continue;
            }

            if ($best === null
                || $need > $needs[$best]
                || ($need === $needs[$best] && ($loads[$userId] < $loads[$best]
                    || ($loads[$userId] === $loads[$best] && $userId < $best)))) {
                $best = $userId;
            }
        }

        return $best;
    }

    /**
     * Writes one task. False when the customer already has an open one — checked under the
     * writers' lock, so nothing can slip in between the check and the insert.
     */
    private function make(int $customerId, FollowupReason $reason, int $assigneeId, string $today, ?int $orderId = null): bool
    {
        if (CustomerFollowup::query()->open()->where('customer_id', $customerId)->exists()) {
            return false;
        }

        CustomerFollowup::query()->forceCreate([
            'customer_id' => $customerId,
            'reason' => $reason,
            'assignee_id' => $assigneeId,
            'due_on' => $today,
            'order_id' => $orderId,
        ]);

        return true;
    }

    /** Customers a task may be made for: active, not deleted, not opted out (D4, D5). */
    private function reachableCustomers(): Builder
    {
        return DB::table('customers')
            ->select('id')
            ->whereNull('deleted_at')
            ->where('is_active', true)
            ->whereNull('marketing_opt_out_at');
    }

    /** Customers with any attempt from the start of `$date` on. */
    private function contactedSince(string $date): \Illuminate\Database\Eloquent\Builder
    {
        return CustomerFollowupAttempt::query()
            ->where('contacted_at', '>=', FollowupCalendar::startOf($date))
            ->select('customer_id');
    }

    /** Orders that count as activity: not deleted, not cancelled, not rejected. */
    private function liveOrders(Builder $query): Builder
    {
        return $query->from('orders')
            ->whereNull('orders.deleted_at')
            ->whereNotIn('orders.status', array_map(fn (OrderStatus $s) => $s->value, self::DEAD_STATUSES));
    }
}
