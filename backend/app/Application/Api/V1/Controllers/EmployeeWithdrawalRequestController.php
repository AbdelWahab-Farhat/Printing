<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Controllers\Concerns\ReadsAuditTrail;
use App\Application\Api\V1\Controllers\Concerns\SummarisesEmployeeWallet;
use App\Application\Api\V1\Requests\Audit\ActivityLogFilterRequest;
use App\Application\Api\V1\Requests\EmployeeWallet\ApproveWithdrawalRequestRequest;
use App\Application\Api\V1\Requests\EmployeeWallet\RejectWithdrawalRequestRequest;
use App\Application\Api\V1\Resources\EmployeeWithdrawalRequestResource;
use App\Application\Controller;
use App\Domain\Audit\AuditService;
use App\Domain\EmployeeWallet\DTOs\WithdrawalApprovalData;
use App\Domain\EmployeeWallet\EmployeeWalletService;
use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * Employee withdrawal requests
 *
 * Finance's side: read the queue, pay a request or refuse it. Paying writes an ordinary withdrawal
 * from the employee's wallet. Nobody decides their own request but an administrator.
 */
class EmployeeWithdrawalRequestController extends Controller
{
    use ReadsAuditTrail, SummarisesEmployeeWallet;

    public function __construct(private readonly EmployeeWalletService $wallet) {}

    /**
     * List withdrawal requests
     *
     * Pending ones oldest first, all others newest first. `meta.pending_count` counts everything
     * pending, whatever is filtered. `q` matches the employee's name, phone or code. The account
     * number is complete for whoever may pay, and masked for other readers.
     */
    public function index(Request $request): JsonResponse
    {
        // Two permissions open it, and `can:` on a route takes one.
        abort_unless($this->actor($request)->canAny([
            PermissionName::ApproveEmployeeWithdrawals->value,
            PermissionName::ViewEmployeeWallets->value,
        ]), 403);

        $filters = $request->validate([
            'status' => ['nullable', Rule::enum(WithdrawalRequestStatus::class)],
            'user_id' => ['nullable', 'integer'],
            'q' => ['nullable', 'string', 'max:100'],
        ]);

        return $this->successWithPagination(
            EmployeeWithdrawalRequestResource::collection($this->wallet->requestQueue(
                $filters,
                min(max((int) $request->integer('per_page', 20), 1), 100),
            )),
            extraMeta: ['pending_count' => $this->wallet->openRequestCount()],
        );
    }

    /**
     * Approve and pay a request
     *
     * Writes an ordinary withdrawal for the request's amount and method, from the account sent or
     * the one the treasury picks. A transfer needs its receipt. When the account cannot pay or its
     * period is locked, nothing is written and the request stays pending. Answers 409 when the
     * request was already decided, unless it is the same `client_token` again.
     */
    public function approve(ApproveWithdrawalRequestRequest $request, EmployeeWithdrawalRequest $withdrawal): JsonResponse
    {
        $withdrawal = $this->wallet->approveWithdrawal(
            $withdrawal,
            WithdrawalApprovalData::fromArray($request->validated()),
            $this->actor($request),
        );

        return $this->decided($withdrawal, 'تم صرف الطلب');
    }

    /**
     * Reject a request
     *
     * With a reason the employee reads. The amount becomes available in their wallet again.
     */
    public function reject(RejectWithdrawalRequestRequest $request, EmployeeWithdrawalRequest $withdrawal): JsonResponse
    {
        $withdrawal = $this->wallet->rejectWithdrawal(
            $withdrawal,
            (string) $request->validated('reason'),
            $this->actor($request),
        );

        return $this->decided($withdrawal, 'رُفض الطلب');
    }

    /** Get the history of a request. Needs `logs.view`, as every history does. */
    public function logs(ActivityLogFilterRequest $request, EmployeeWithdrawalRequest $withdrawal, AuditService $audit): JsonResponse
    {
        return $this->auditTrailResponse($request, $withdrawal, $audit);
    }

    private function decided(EmployeeWithdrawalRequest $withdrawal, string $message): JsonResponse
    {
        return $this->success([
            'request' => new EmployeeWithdrawalRequestResource(
                $withdrawal->load(['employee', 'decider', 'entry.reversal']),
            ),
            'wallet' => $this->walletSummary($this->wallet, (int) $withdrawal->user_id),
        ], $message);
    }

    private function actor(Request $request): User
    {
        /** @var User $actor */
        $actor = $request->user();

        return $actor;
    }
}
