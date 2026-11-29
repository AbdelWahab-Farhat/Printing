<?php

declare(strict_types=1);

namespace App\Domain\Followup;

use App\Domain\Customer\Models\Customer;
use App\Domain\Followup\Actions\GenerateFollowups;
use App\Domain\Followup\Actions\ReassignFollowups;
use App\Domain\Followup\Actions\RecordFollowupAttempt;
use App\Domain\Followup\Actions\SetMarketingOptOut;
use App\Domain\Followup\DTOs\FollowupAttemptData;
use App\Domain\Followup\Enums\FollowupOutcome;
use App\Domain\Followup\Exceptions\FollowupRefused;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Followup\Queries\FollowupAttemptsQuery;
use App\Domain\Followup\Queries\FollowupBoardQuery;
use App\Domain\Followup\Queries\FollowupListQuery;
use App\Domain\Followup\Queries\FollowupOrders;
use App\Domain\Followup\Queries\FollowupWorkers;
use App\Domain\Followup\Support\FollowupCalendar;
use App\Domain\Followup\Support\FollowupPolicy;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\Order;
use App\Domain\Settings\SettingsService;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\Cache;

/**
 * The door to «متابعة العملاء» — Docs/customers/CUSTOMER-FOLLOWUP-PLAN.md.
 */
class FollowupService
{
    public function __construct(
        private readonly GenerateFollowups $generate,
        private readonly RecordFollowupAttempt $record,
        private readonly SetMarketingOptOut $optOut,
        private readonly ReassignFollowups $reassign,
        private readonly FollowupListQuery $lists,
        private readonly FollowupWorkers $workers,
        private readonly SettingsService $settings,
        private readonly FollowupBoardQuery $board,
        private readonly FollowupOrders $orders,
        private readonly FollowupAttemptsQuery $attempts,
    ) {}

    /**
     * The morning run (D14). Marks the day as done, so opening the screen later does not run it
     * again — and so a quota raised at noon waits for tomorrow, as the settings screen says.
     *
     * @return array{cancelled: int, reassigned: int, delivered: int, lapsed: int}
     */
    public function generate(?string $today = null): array
    {
        $today ??= FollowupCalendar::today();
        // Read before the run: these are the employees the run hands work to.
        $covered = $this->workers->ids();
        $result = ($this->generate)($today);
        Cache::put(self::generatedKey($today), $covered, now()->addDays(2));

        return $result;
    }

    /**
     * An employee's list for today. Runs the day's generation first when it has not run, or when
     * it ran before this employee was given `customer_followups.work` — so somebody granted the
     * work at noon gets a list at noon, not tomorrow. A run that already covered her only closes
     * the tasks the world overtook since (a customer who ordered at eleven is off the list by
     * twelve).
     *
     * Running again is safe: the lapsed quota counts what was handed out today, and post-delivery
     * tasks are keyed on their order — colleagues' lists do not grow.
     *
     * @return array{date: string, tasks: Collection<int, CustomerFollowup>, done: Collection<int, CustomerFollowup>, done_today: int}
     */
    public function today(User $assignee): array
    {
        $today = FollowupCalendar::today();
        $covered = Cache::get(self::generatedKey($today));

        if (! is_array($covered)
            || (! in_array((int) $assignee->id, $covered, true) && $this->workers->isWorker($assignee))) {
            $this->generate($today);
        } else {
            $this->generate->sweep([(int) $assignee->id]);
        }

        $done = $this->lists->doneTodayTasks((int) $assignee->id, $today);

        return [
            'date' => $today,
            'tasks' => $this->lists->today((int) $assignee->id, $today),
            'done' => $done,
            'done_today' => $done->count(),
        ];
    }

    public function record(Customer $customer, User $user, FollowupAttemptData $data, ?CustomerFollowup $task = null): CustomerFollowupAttempt
    {
        return ($this->record)($customer, $user, $data, $task);
    }

    /**
     * @return array{attempts: Collection<int, CustomerFollowupAttempt>, open_task: ?CustomerFollowup}
     */
    public function log(Customer $customer): array
    {
        return [
            'attempts' => $this->lists->attempts((int) $customer->id),
            'open_task' => $this->lists->openTaskOf((int) $customer->id),
        ];
    }

    public function openTaskOf(Customer $customer): ?CustomerFollowup
    {
        return $this->lists->openTaskOf((int) $customer->id);
    }

    public function setOptOut(Customer $customer, bool $optOut, User $actor): Customer
    {
        return ($this->optOut)($customer, $optOut, $actor);
    }

    public function reassignOne(CustomerFollowup $task, User $to): CustomerFollowup
    {
        return $this->reassign->one($task, $to);
    }

    /**
     * @param  list<int>|null  $taskIds  Only these of `$from`'s open tasks; null = all of them.
     */
    public function reassignAll(User $from, User $to, ?array $taskIds = null): int
    {
        return $this->reassign->all($from, $to, $taskIds);
    }

    /**
     * Every open task an employee holds — today's, late ones, and callbacks still ahead — for
     * choosing which to move. Oldest due first.
     *
     * @return Collection<int, CustomerFollowup>
     */
    public function openTasksOf(User $assignee): Collection
    {
        return $this->lists->openOf((int) $assignee->id);
    }

    /**
     * @return Collection<int, User>
     */
    public function workers(): Collection
    {
        return $this->workers->withLoad(FollowupCalendar::today());
    }

    /**
     * «لوحة المتابعة» for a period, optionally for one employee.
     *
     * @return array<string, mixed>
     */
    public function board(string $from, string $to, ?int $userId = null): array
    {
        return ($this->board)($from, $to, $this->policy()->orderWindowDays, $userId);
    }

    /**
     * The attempts behind a number on the board, one page at a time.
     *
     * @return LengthAwarePaginator<int, CustomerFollowupAttempt>
     */
    public function boardAttempts(string $from, string $to, string $scope, ?int $userId = null, ?FollowupOutcome $outcome = null, int $perPage = 20): LengthAwarePaginator
    {
        return ($this->attempts)($from, $to, $scope, $userId, $outcome, $perPage);
    }

    /**
     * The orders «تم إنشاء طلب» may name for this customer (D11).
     *
     * @return Collection<int, Order>
     */
    public function linkableOrders(Customer $customer): Collection
    {
        return $this->orders->linkable((int) $customer->id, FollowupCalendar::today(), $this->policy()->orderWindowDays);
    }

    public function policy(): FollowupPolicy
    {
        return FollowupPolicy::fromSettings($this->settings->current());
    }

    /**
     * @param  array<string, int|list<int>>  $values  Keys of {@see FollowupPolicy::COLUMNS}.
     */
    public function updatePolicy(array $values, User $actor): FollowupPolicy
    {
        if (array_key_exists('off_days', $values)) {
            $offDays = array_values(array_unique(array_map('intval', (array) $values['off_days'])));
            sort($offDays);

            if (count($offDays) >= 7) {
                throw FollowupRefused::everyDayIsOff();
            }

            $values['off_days'] = $offDays;
        }

        $columns = [];

        foreach ($values as $key => $value) {
            $columns[FollowupPolicy::COLUMNS[$key]] = $value;
        }

        $this->settings->updateFollowupSettings($columns, (int) $actor->id);

        return $this->policy();
    }

    private static function generatedKey(string $today): string
    {
        return 'followups:generated:'.$today;
    }
}
