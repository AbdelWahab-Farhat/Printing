<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Controllers\Concerns\SummarisesEmployeeWallet;
use App\Application\Api\V1\Requests\EmployeeWallet\StoreWithdrawalRequestRequest;
use App\Application\Api\V1\Resources\EmployeeWithdrawalRequestResource;
use App\Application\Controller;
use App\Domain\EmployeeWallet\DTOs\WithdrawalRequestData;
use App\Domain\EmployeeWallet\EmployeeWalletService;
use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\Identity\Models\User;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * My withdrawal requests
 *
 * An employee asking for money from their own wallet. No permission: every path here is about the
 * signed-in employee, and there is no parameter that names anybody else.
 */
class MyWithdrawalRequestController extends Controller
{
    use ResponseTrait, SummarisesEmployeeWallet;

    public function __construct(private readonly EmployeeWalletService $wallet) {}

    /**
     * List my withdrawal requests
     *
     * Newest first, in pages. `status` narrows them to one state.
     */
    public function index(Request $request): JsonResponse
    {
        $filters = $request->validate([
            'status' => ['nullable', Rule::enum(WithdrawalRequestStatus::class)],
        ]);

        return $this->successWithPagination(EmployeeWithdrawalRequestResource::collection(
            $this->wallet->requestsOf(
                (int) $this->employee($request)->getKey(),
                $filters['status'] ?? null,
                min(max((int) $request->integer('per_page', 20), 1), 100),
            ),
        ));
    }

    /**
     * Request a withdrawal
     *
     * Reserves the amount and moves no money: `balance` stays as it is, and `available` is lower
     * until the request is paid, rejected or cancelled. It may not exceed what is available, and
     * only one request may be open at a time. A transfer needs all three bank details.
     */
    public function store(StoreWithdrawalRequestRequest $request): JsonResponse
    {
        $employee = $this->employee($request);

        $withdrawal = $this->wallet->requestWithdrawal(
            $employee,
            WithdrawalRequestData::fromArray($request->validated()),
        );

        $data = [
            'request' => new EmployeeWithdrawalRequestResource($withdrawal),
            'wallet' => $this->walletSummary($this->wallet, (int) $employee->getKey()),
        ];

        // A repeat with the same token is answered 200 with the first request, so the screen knows
        // that nothing was written this time.
        return $withdrawal->wasRecentlyCreated
            ? $this->created($data, 'أُرسل طلب السحب')
            : $this->success($data, 'هذا الطلب مُرسل من قبل');
    }

    /**
     * Cancel my withdrawal request
     *
     * Its owner only, while it is pending. Another employee's request does not exist here (404).
     */
    public function cancel(Request $request, EmployeeWithdrawalRequest $withdrawal): JsonResponse
    {
        $userId = (int) $this->employee($request)->getKey();

        abort_unless((int) $withdrawal->user_id === $userId, 404);

        $withdrawal = $this->wallet->cancelWithdrawal($withdrawal);

        return $this->success([
            'request' => new EmployeeWithdrawalRequestResource($withdrawal),
            'wallet' => $this->walletSummary($this->wallet, $userId),
        ], 'أُلغي طلب السحب');
    }

    private function employee(Request $request): User
    {
        /** @var User $user */
        $user = $request->user();

        return $user;
    }
}
