<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Actions;

use App\Domain\EmployeeWallet\DTOs\BankAccountData;
use App\Domain\EmployeeWallet\Models\EmployeeBankAccount;
use App\Domain\Identity\AccessService;
use Illuminate\Support\Facades\DB;

/** Keeps the one account an employee's transfers go to, creating it or editing it. */
final class SaveBankAccount
{
    public function __construct(private readonly AccessService $access) {}

    public function __invoke(int $userId, BankAccountData $data): EmployeeBankAccount
    {
        return DB::transaction(function () use ($userId, $data): EmployeeBankAccount {
            // Two first saves at once would both find nothing; the lock makes the second an edit.
            $this->access->lockEmployee($userId);

            $account = EmployeeBankAccount::query()->where('user_id', $userId)->first() ?? new EmployeeBankAccount;

            $account->fill([
                'account_name' => $data->accountName,
                'bank_name' => $data->bankName,
                'iban' => $data->iban,
            ]);
            $account->user_id = $userId;
            $account->save();

            return $account;
        });
    }
}
