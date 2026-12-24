<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Actions;

use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Exceptions\WithdrawalRequestAlreadyDecided;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\EmployeeWallet\Support\WithdrawalRequestLock;
use Illuminate\Support\Facades\DB;

/** The employee takes their request back, and its money is available again. */
final class CancelWithdrawalRequest
{
    public function __construct(private readonly WithdrawalRequestLock $lock) {}

    public function __invoke(EmployeeWithdrawalRequest $request): EmployeeWithdrawalRequest
    {
        return DB::transaction(function () use ($request): EmployeeWithdrawalRequest {
            $request = $this->lock->take($request);

            // Only its owner cancels, so a second time is the same tap whose answer was lost.
            if ($request->status === WithdrawalRequestStatus::Cancelled) {
                return $request;
            }

            if (! $request->isPending()) {
                throw WithdrawalRequestAlreadyDecided::make($request->status);
            }

            $request->status = WithdrawalRequestStatus::Cancelled;
            $request->save();

            return $request;
        });
    }
}
