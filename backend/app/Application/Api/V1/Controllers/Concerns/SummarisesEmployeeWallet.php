<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers\Concerns;

use App\Application\Api\V1\Resources\EmployeeBankAccountResource;
use App\Application\Api\V1\Resources\EmployeeWithdrawalRequestResource;
use App\Domain\EmployeeWallet\EmployeeWalletService;

/**
 * A wallet as every screen that shows one reads it, so a write can answer with the state it left
 * behind and the app does not have to ask again.
 */
trait SummarisesEmployeeWallet
{
    /**
     * `balance` is the total and always was: `available` is what is left of it once `held`, the open
     * request, is set aside.
     *
     * @return array{balance: string, held: string, available: string, pending_request: ?EmployeeWithdrawalRequestResource, bank_account: ?EmployeeBankAccountResource}
     */
    private function walletSummary(EmployeeWalletService $wallet, int $userId): array
    {
        $figures = $wallet->figuresOf($userId);
        $open = $wallet->openRequestOf($userId);
        $bankAccount = $wallet->bankAccountOf($userId);

        return [
            'balance' => $figures->balance,
            'held' => $figures->held,
            'available' => $figures->available,
            'pending_request' => $open === null ? null : new EmployeeWithdrawalRequestResource($open),
            'bank_account' => $bankAccount === null ? null : new EmployeeBankAccountResource($bankAccount),
        ];
    }
}
