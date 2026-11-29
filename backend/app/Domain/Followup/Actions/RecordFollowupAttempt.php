<?php

declare(strict_types=1);

namespace App\Domain\Followup\Actions;

use App\Domain\Customer\Models\Customer;
use App\Domain\Followup\DTOs\FollowupAttemptData;
use App\Domain\Followup\Enums\FollowupOutcome;
use App\Domain\Followup\Enums\FollowupReason;
use App\Domain\Followup\Enums\FollowupStatus;
use App\Domain\Followup\Exceptions\FollowupRefused;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Followup\Queries\FollowupOrders;
use App\Domain\Followup\Queries\FollowupWorkers;
use App\Domain\Followup\Support\FollowupAssigner;
use App\Domain\Followup\Support\FollowupCalendar;
use App\Domain\Followup\Support\FollowupPolicy;
use App\Domain\Identity\Models\User;
use App\Domain\Settings\SettingsService;
use Illuminate\Support\Facades\DB;

/**
 * Records one contact attempt — from a task, or from the customer page (R4).
 *
 * From the page, the attempt lands on the customer's open task when there is one, so the task
 * closes however the employee got there. Then:
 *
 * - «لم يرد» keeps the task open and moves it to the next working day; after
 *   `followup_no_answer_tries` it closes as «لم يرد» (D8).
 * - Any other outcome closes the task.
 * - «لا يرغب بالتواصل» also opts the customer out (D5).
 * - A next contact day makes a callback task on that day — or the first working day after it —
 *   for the employee who agreed it (D6, D15).
 *
 * Opening WhatsApp or copying the message records nothing: only this does (R5).
 */
final class RecordFollowupAttempt
{
    /** How far ahead a callback may be set. */
    private const MAX_CALLBACK_DAYS = 365;

    public function __construct(
        private readonly SettingsService $settings,
        private readonly FollowupWorkers $workers,
        private readonly FollowupAssigner $assigner,
        private readonly SetMarketingOptOut $optOut,
        private readonly FollowupOrders $orders,
    ) {}

    public function __invoke(Customer $customer, User $user, FollowupAttemptData $data, ?CustomerFollowup $task = null): CustomerFollowupAttempt
    {
        $policy = FollowupPolicy::fromSettings($this->settings->current());
        $today = FollowupCalendar::today();

        $this->checkCallback($customer, $data, $today);

        return DB::transaction(function () use ($customer, $user, $data, $task, $policy, $today): CustomerFollowupAttempt {
            // A callback is a new task: take the writers' lock the morning run holds, so the two
            // never both make an open task for one customer.
            GenerateFollowups::lock();

            $task = $task !== null
                ? CustomerFollowup::query()->lockForUpdate()->findOrFail($task->id)
                : CustomerFollowup::query()->open()->where('customer_id', $customer->id)->lockForUpdate()->first();

            if ($task !== null && (! $task->isOpen() || (int) $task->customer_id !== (int) $customer->id)) {
                throw FollowupRefused::taskIsClosed();
            }

            // The direct link (D11), checked under the lock so two employees cannot both claim
            // one order; the partial unique index is the backstop.
            if ($data->orderId !== null) {
                if ($data->outcome !== FollowupOutcome::OrderCreated) {
                    throw FollowupRefused::orderNeedsOrderCreated();
                }

                if (! $this->orders->isLinkable($data->orderId, (int) $customer->id, $today, $policy->orderWindowDays)) {
                    throw FollowupRefused::orderNotLinkable();
                }
            }

            $attempt = CustomerFollowupAttempt::query()->forceCreate([
                'customer_id' => $customer->id,
                'followup_id' => $task?->id,
                'reason' => $task?->reason,
                'user_id' => $user->id,
                'outcome' => $data->outcome,
                'note' => $data->note,
                'callback_on' => $data->callbackOn,
                'order_id' => $data->orderId,
                'contacted_at' => now(),
            ]);

            if ($task !== null) {
                $this->advance($task, $data->outcome, $user, $policy, $today);
            }

            if ($data->outcome === FollowupOutcome::DoNotContact) {
                ($this->optOut)($customer, true, $user);
            }

            if ($data->callbackOn !== null) {
                $this->scheduleCallback($customer, $user, $data->callbackOn, $policy, $today);
            }

            return $attempt;
        });
    }

    private function checkCallback(Customer $customer, FollowupAttemptData $data, string $today): void
    {
        if ($data->callbackOn === null) {
            if ($data->outcome->requiresCallback()) {
                throw FollowupRefused::callbackRequired();
            }

            return;
        }

        if (! $data->outcome->allowsCallback()) {
            throw FollowupRefused::callbackNotAllowed();
        }

        if ($customer->hasOptedOutOfMarketing()) {
            throw FollowupRefused::customerOptedOut();
        }

        if ($data->callbackOn <= $today || $data->callbackOn > FollowupCalendar::addDays($today, self::MAX_CALLBACK_DAYS)) {
            throw FollowupRefused::callbackMustBeAhead();
        }
    }

    private function advance(CustomerFollowup $task, FollowupOutcome $outcome, User $user, FollowupPolicy $policy, string $today): void
    {
        if ($outcome === FollowupOutcome::NoAnswer) {
            $tries = $task->no_answer_count + 1;

            if ($tries < $policy->noAnswerTries) {
                $task->forceFill([
                    'no_answer_count' => $tries,
                    'due_on' => FollowupCalendar::nextWorkingDay($today, $policy->offDays),
                ])->save();

                return;
            }

            $task->no_answer_count = $tries;
        }

        $task->forceFill([
            'status' => FollowupStatus::Done,
            'outcome' => $outcome,
            'closed_at' => now(),
            'closed_by' => $user->id,
        ])->save();
    }

    private function scheduleCallback(Customer $customer, User $user, string $agreedOn, FollowupPolicy $policy, string $today): void
    {
        $workerIds = $this->workers->ids();

        $assignee = in_array((int) $user->id, $workerIds, true)
            ? (int) $user->id
            : ($this->assigner->leastLoaded($this->assigner->loads($today, $workerIds)) ?? (int) $user->id);

        $dueOn = FollowupCalendar::onOrAfterWorkingDay($agreedOn, $policy->offDays);

        CustomerFollowup::query()->forceCreate([
            'customer_id' => $customer->id,
            'reason' => FollowupReason::Callback,
            'assignee_id' => $assignee,
            'due_on' => $dueOn,
            'agreed_on' => $dueOn !== $agreedOn ? $agreedOn : null,
        ]);
    }
}
