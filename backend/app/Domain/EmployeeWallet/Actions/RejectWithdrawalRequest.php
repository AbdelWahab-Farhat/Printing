<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Actions;

use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Exceptions\WithdrawalRequestAlreadyDecided;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\EmployeeWallet\Support\WithdrawalRequestLock;
use Illuminate\Support\Facades\DB;

/** Finance refuses a request with a reason the employee reads, and its money is available again. */
final class RejectWithdrawalRequest
{
    public function __construct(private readonly WithdrawalRequestLock $lock) {}

    public function __invoke(EmployeeWithdrawalRequest $request, string $reason, int $actorId): EmployeeWithdrawalRequest
    {
        return DB::transaction(function () use ($request, $reason, $actorId): EmployeeWithdrawalRequest {
            $request = $this->lock->take($request);

            if (! $request->isPending()) {
                throw WithdrawalRequestAlreadyDecided::make($request->status);
            }

            $request->status = WithdrawalRequestStatus::Rejected;
            $request->rejection_reason = $reason;
            $request->decided_by = $actorId;
            $request->decided_at = now();
            $request->save();

            return $request;
        });
    }
}
