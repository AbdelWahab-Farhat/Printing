<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Support;

use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\Identity\AccessService;

/**
 * A withdrawal request as it stands now, held still until the transaction ends.
 *
 * The copy a caller brings was read before anybody waited for a lock, so whether it is still open
 * is asked of the row this returns and never of that copy. **One lock order:** the employee, then
 * the request, and the treasury account after both when there is money to move.
 */
final class WithdrawalRequestLock
{
    public function __construct(private readonly AccessService $access) {}

    public function take(EmployeeWithdrawalRequest $request): EmployeeWithdrawalRequest
    {
        $this->access->lockEmployee((int) $request->user_id);

        return EmployeeWithdrawalRequest::query()
            ->whereKey($request->getKey())
            ->lockForUpdate()
            ->firstOrFail();
    }
}
