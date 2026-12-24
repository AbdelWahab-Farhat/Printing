<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Actions;

use App\Domain\EmployeeWallet\DTOs\EmployeeMoneyData;
use App\Domain\EmployeeWallet\DTOs\WithdrawalApprovalData;
use App\Domain\EmployeeWallet\Enums\EmployeeWalletEntryType;
use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Exceptions\WithdrawalRequestAlreadyDecided;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\EmployeeWallet\Support\WithdrawalRequestLock;
use Illuminate\Support\Facades\DB;

/**
 * Finance pays a request.
 *
 * **The payment is today's withdrawal and nothing else** ({@see RecordEmployeeMoney}): the same
 * receipt rule, period lock and account guard, the same two treasury movements, undone the same
 * way. All of it is one transaction, so a payment that is refused leaves the request open.
 *
 * Paid once: the request is locked and must still be pending, and one ledger entry can settle only
 * one request. The same `client_token` again is an answer that was lost, and gets it back.
 */
final class ApproveWithdrawalRequest
{
    public function __construct(
        private readonly WithdrawalRequestLock $lock,
        private readonly RecordEmployeeMoney $money,
    ) {}

    /**
     * @return array{EmployeeWithdrawalRequest, bool} the request, and whether this call paid it
     */
    public function __invoke(EmployeeWithdrawalRequest $request, WithdrawalApprovalData $data, int $actorId): array
    {
        return DB::transaction(function () use ($request, $data, $actorId): array {
            $request = $this->lock->take($request);

            if ($this->isRepeat($request, $data->clientToken)) {
                return [$request, false];
            }

            if (! $request->isPending()) {
                throw WithdrawalRequestAlreadyDecided::make($request->status);
            }

            $entry = ($this->money)(
                (int) $request->user_id,
                EmployeeWalletEntryType::Withdrawal,
                new EmployeeMoneyData(
                    amount: (string) $request->amount,
                    method: $request->method,
                    reference: $data->reference,
                    notes: "صرف طلب السحب رقم {$request->getKey()}",
                    receipt: $data->receipt,
                    treasuryAccountId: $data->treasuryAccountId,
                ),
                $actorId,
                settlesRequestId: (int) $request->getKey(),
            );

            $request->status = WithdrawalRequestStatus::Approved;
            $request->entry_id = $entry->getKey();
            $request->decided_by = $actorId;
            $request->decided_at = now();
            $request->decision_token = $data->clientToken;
            $request->save();

            return [$request, true];
        });
    }

    private function isRepeat(EmployeeWithdrawalRequest $request, ?string $clientToken): bool
    {
        return $clientToken !== null
            && $request->status === WithdrawalRequestStatus::Approved
            && $request->decision_token === $clientToken;
    }
}
