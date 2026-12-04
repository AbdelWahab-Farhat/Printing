<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Requests\Followup\RecordFollowupAttemptRequest;
use App\Application\Api\V1\Requests\Followup\UpdateFollowupSettingsRequest;
use App\Application\Api\V1\Resources\Followup\FollowupAttemptResource;
use App\Application\Api\V1\Resources\Followup\FollowupResource;
use App\Application\Controller;
use App\Domain\Customer\Models\Customer;
use App\Domain\Followup\Enums\FollowupOutcome;
use App\Domain\Followup\FollowupService;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Models\CustomerFollowupAttempt;
use App\Domain\Followup\Queries\FollowupAttemptsQuery;
use App\Domain\Followup\Queries\FollowupListQuery;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\Order;
use App\Support\ResponseTrait;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

/**
 * Customer follow-up
 *
 * «متابعة العملاء» — daily call lists, outcomes and each customer's follow-up log
 * (Docs/customers/CUSTOMER-FOLLOWUP-PLAN.md). Nothing here sends anything to a customer: the
 * employee writes from her own WhatsApp or Messenger and records what happened.
 */
class FollowupController extends Controller
{
    use ResponseTrait;

    public function __construct(private readonly FollowupService $followups) {}

    /**
     * Today's list
     *
     * The reader's open tasks due today or earlier — late ones first. Holders of
     * `customer_followups.view_all` or `.manage` may pass `assignee_id` to read a colleague's.
     */
    public function today(Request $request): JsonResponse
    {
        $reader = $this->reader($request);
        $validated = $request->validate(['assignee_id' => ['sometimes', 'integer', 'exists:users,id']]);
        $assigneeId = (int) ($validated['assignee_id'] ?? $reader->id);

        if ($assigneeId !== (int) $reader->id) {
            abort_unless($reader->canAny([
                PermissionName::ViewAllCustomerFollowups->value,
                PermissionName::ManageCustomerFollowups->value,
            ]), 403);
        } else {
            abort_unless($reader->can(PermissionName::WorkCustomerFollowups->value), 403);
        }

        $list = $this->followups->today(User::query()->findOrFail($assigneeId));
        $tasks = $list['tasks'];

        return $this->success([
            'date' => $list['date'],
            'tasks' => FollowupResource::collection($tasks),
            'open_count' => $tasks->count(),
            'late_count' => $tasks->filter(fn (CustomerFollowup $task) => $task->daysLate($list['date']) > 0)->count(),
            'done_today' => $list['done_today'],
            // «المنجزة اليوم» — closed with an outcome today, latest first.
            'done' => FollowupResource::collection($list['done']),
        ]);
    }

    /**
     * Record an attempt on a task
     */
    public function recordOnTask(RecordFollowupAttemptRequest $request, CustomerFollowup $followup): JsonResponse
    {
        $customer = Customer::query()->findOrFail($followup->customer_id);
        $attempt = $this->followups->record($customer, $this->reader($request), $request->toData(), $followup);

        return $this->created($this->afterAttempt($customer, $attempt->load(['user', 'order'])), 'تم تسجيل التواصل');
    }

    /**
     * Record an attempt from the customer page
     *
     * Lands on the customer's open task when there is one.
     */
    public function recordOnCustomer(RecordFollowupAttemptRequest $request, Customer $customer): JsonResponse
    {
        $attempt = $this->followups->record($customer, $this->reader($request), $request->toData());

        return $this->created($this->afterAttempt($customer, $attempt->load(['user', 'order'])), 'تم تسجيل التواصل');
    }

    /**
     * A customer's follow-up log
     *
     * Every attempt, newest first, and the open task — today's or a callback still ahead.
     */
    public function log(Request $request, Customer $customer): JsonResponse
    {
        abort_unless($this->reader($request)->canAny([
            PermissionName::WorkCustomerFollowups->value,
            PermissionName::ViewAllCustomerFollowups->value,
            PermissionName::ManageCustomerFollowups->value,
        ]), 403);

        $log = $this->followups->log($customer);

        return $this->success([
            'marketing_opt_out' => $customer->hasOptedOutOfMarketing(),
            'marketing_opt_out_at' => $customer->marketing_opt_out_at?->toIso8601String(),
            'open_task' => $log['open_task'] === null ? null : new FollowupResource($log['open_task']),
            'attempts' => FollowupAttemptResource::collection($log['attempts']),
        ]);
    }

    /**
     * «لا يرغب بالتواصل» on or off
     */
    public function setOptOut(Request $request, Customer $customer): JsonResponse
    {
        $validated = $request->validate(['opt_out' => ['required', 'boolean']], [
            'opt_out.required' => 'حدّد هل يرغب العميل بالتواصل',
        ]);

        $customer = $this->followups->setOptOut($customer, (bool) $validated['opt_out'], $this->reader($request));

        return $this->success([
            'marketing_opt_out' => $customer->hasOptedOutOfMarketing(),
            'marketing_opt_out_at' => $customer->marketing_opt_out_at?->toIso8601String(),
        ], $customer->hasOptedOutOfMarketing() ? 'لن تُنشأ له مهام متابعة' : 'عاد العميل إلى قوائم المتابعة');
    }

    /**
     * Move one task
     */
    public function reassign(Request $request, CustomerFollowup $followup): JsonResponse
    {
        $validated = $request->validate(['assignee_id' => ['required', 'integer', 'exists:users,id']], [
            'assignee_id.required' => 'اختر الموظف',
        ]);

        $task = $this->followups->reassignOne(
            $followup,
            User::query()->findOrFail((int) $validated['assignee_id']),
            $this->reader($request),
        );

        return $this->success(new FollowupResource($task->load(FollowupListQuery::TASK_RELATIONS)), 'تم نقل المهمة');
    }

    /**
     * Move every open task of one employee
     */
    public function reassignAll(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'from_user_id' => ['required', 'integer', 'exists:users,id'],
            'to_user_id' => ['required', 'integer', 'exists:users,id', Rule::notIn([$request->input('from_user_id')])],
            // Only these tasks; absent = every open task of the employee.
            'followup_ids' => ['sometimes', 'array', 'min:1', 'max:500'],
            'followup_ids.*' => ['integer', 'distinct'],
        ], [
            'from_user_id.required' => 'اختر الموظف الذي تُنقل منه المهام',
            'to_user_id.required' => 'اختر الموظف الذي تُنقل إليه المهام',
            'to_user_id.not_in' => 'اختر موظفاً آخر',
            'followup_ids.min' => 'اختر مهمة واحدة على الأقل',
        ]);

        $moved = $this->followups->reassignAll(
            User::query()->findOrFail((int) $validated['from_user_id']),
            User::query()->findOrFail((int) $validated['to_user_id']),
            isset($validated['followup_ids'])
                ? array_values(array_map('intval', $validated['followup_ids']))
                : null,
            $this->reader($request),
        );

        return $this->success(['moved' => $moved], "تم نقل {$moved} مهمة");
    }

    /**
     * One employee's open tasks
     *
     * Every task still open — late, today's, and callbacks ahead — to choose which to move.
     */
    public function openTasks(User $user): JsonResponse
    {
        return $this->success(FollowupResource::collection($this->followups->openTasksOf($user)));
    }

    /**
     * Orders to link
     *
     * The customer's orders «تم إنشاء طلب» may name: placed in the last `order_window_days`, not
     * cancelled or refused, not linked to another contact. Newest first.
     */
    public function linkableOrders(Customer $customer): JsonResponse
    {
        return $this->success($this->followups->linkableOrders($customer)->map(fn (Order $order) => [
            'id' => $order->id,
            'code' => $order->code,
            'status' => ['key' => $order->status->value, 'label' => $order->status->label()],
            'placed_at' => $order->placed_at?->toIso8601String(),
            'grand_total' => (string) $order->grand_total,
        ])->values());
    }

    /**
     * The follow-up board
     *
     * By period (`from`, `to`, Tripoli dates, at most a year) and optionally one employee
     * (`user_id`): tasks due, done and late; attempts, contacts and customers reached; each
     * outcome; and the confirmed orders credited — direct and after contact, counted once.
     */
    public function board(Request $request): JsonResponse
    {
        ['from' => $from, 'to' => $to, 'user_id' => $userId] = $this->boardPeriod($request);

        return $this->success($this->followups->board($from, $to, $userId));
    }

    /**
     * The attempts behind a board number
     *
     * Same period and employee as the board. `scope`: `attempts` (every attempt, default),
     * `contacts` (somebody answered) or `done` (the attempt that closed each task closed in the
     * period); `outcome` narrows to one answer. Newest first, paginated.
     */
    public function boardAttempts(Request $request): JsonResponse
    {
        ['from' => $from, 'to' => $to, 'user_id' => $userId] = $this->boardPeriod($request, [
            'scope' => ['sometimes', Rule::in(FollowupAttemptsQuery::SCOPES)],
            'outcome' => ['sometimes', 'nullable', Rule::enum(FollowupOutcome::class)],
            'per_page' => ['sometimes', 'integer', 'min:1', 'max:100'],
        ]);

        $page = $this->followups->boardAttempts(
            $from,
            $to,
            (string) $request->input('scope', FollowupAttemptsQuery::SCOPE_ATTEMPTS),
            $userId,
            $request->filled('outcome') ? FollowupOutcome::from((string) $request->input('outcome')) : null,
            (int) $request->input('per_page', 20),
        );

        return $this->successWithPagination(FollowupAttemptResource::collection($page));
    }

    /**
     * Follow-up employees
     *
     * «موظفو المتابعة» — everyone who gets a daily list (holders of `customer_followups.work`),
     * with today's open, late and done counts. For `view_all` or `manage`.
     */
    public function workers(Request $request): JsonResponse
    {
        abort_unless($this->reader($request)->canAny([
            PermissionName::ViewAllCustomerFollowups->value,
            PermissionName::ManageCustomerFollowups->value,
        ]), 403);

        return $this->success($this->followups->workers()->map(fn (User $user) => [
            'id' => $user->id,
            'name' => $user->name,
            'employee_code' => $user->employee_code,
            'open_followups' => (int) $user->getAttribute('open_followups'),
            'late_followups' => (int) $user->getAttribute('late_followups'),
            'done_today' => (int) $user->getAttribute('done_today'),
        ])->values());
    }

    /**
     * Read the follow-up settings
     */
    public function settings(): JsonResponse
    {
        return $this->success($this->followups->policy()->toArray());
    }

    /**
     * Update the follow-up settings
     *
     * Takes effect from the next morning's run; tasks already made are not recalculated.
     */
    public function updateSettings(UpdateFollowupSettingsRequest $request): JsonResponse
    {
        $policy = $this->followups->updatePolicy($request->validated(), $this->reader($request));

        return $this->success($policy->toArray(), 'تم حفظ إعدادات المتابعة');
    }

    /**
     * What the screen redraws after an attempt: the attempt, and the customer's open task now.
     *
     * @return array<string, mixed>
     */
    private function afterAttempt(Customer $customer, CustomerFollowupAttempt $attempt): array
    {
        $open = $this->followups->openTaskOf($customer->refresh());

        return [
            'attempt' => new FollowupAttemptResource($attempt),
            'open_task' => $open === null ? null : new FollowupResource($open),
            'marketing_opt_out' => $customer->hasOptedOutOfMarketing(),
        ];
    }

    /**
     * The board's question — a period of a year at most, and maybe one employee — checked once for
     * the board and the lists it opens, so the two never read different periods. For `view_all`
     * or `manage`.
     *
     * @param  array<string, mixed>  $extraRules
     * @return array{from: string, to: string, user_id: ?int}
     */
    private function boardPeriod(Request $request, array $extraRules = []): array
    {
        abort_unless($this->reader($request)->canAny([
            PermissionName::ViewAllCustomerFollowups->value,
            PermissionName::ManageCustomerFollowups->value,
        ]), 403);

        $validated = $request->validate([
            'from' => ['required', 'date_format:Y-m-d'],
            'to' => ['required', 'date_format:Y-m-d', 'after_or_equal:from'],
            'user_id' => ['sometimes', 'nullable', 'integer', 'exists:users,id'],
            ...$extraRules,
        ], [
            'from.required' => 'حدّد بداية الفترة',
            'to.required' => 'حدّد نهاية الفترة',
            'to.after_or_equal' => 'نهاية الفترة قبل بدايتها',
        ]);

        $from = (string) $validated['from'];
        $to = (string) $validated['to'];

        if (CarbonImmutable::parse($from)->diffInDays(CarbonImmutable::parse($to)) > 366) {
            throw ValidationException::withMessages(['to' => 'الفترة لا تتجاوز سنة']);
        }

        return [
            'from' => $from,
            'to' => $to,
            'user_id' => isset($validated['user_id']) ? (int) $validated['user_id'] : null,
        ];
    }

    private function reader(Request $request): User
    {
        $user = $request->user();
        abort_unless($user instanceof User, 401);

        return $user;
    }
}
