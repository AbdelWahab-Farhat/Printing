<?php

namespace Database\Factories;

use App\Domain\EmployeeWallet\Enums\EmployeeWalletMethod;
use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\Identity\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<EmployeeWithdrawalRequest>
 *
 * A row on its own, for tests that read requests or need one open. A test about asking or paying
 * goes through the API, which also checks the wallet.
 */
class EmployeeWithdrawalRequestFactory extends Factory
{
    /** @var class-string<EmployeeWithdrawalRequest> */
    protected $model = EmployeeWithdrawalRequest::class;

    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'amount' => '100.00',
            'method' => EmployeeWalletMethod::Cash,
            'status' => WithdrawalRequestStatus::Pending,
        ];
    }

    public function transfer(string $accountNumber = 'LY83002048000020100120361'): self
    {
        return $this->state([
            'method' => EmployeeWalletMethod::BankTransfer,
            'bank_name' => 'مصرف الجمهورية',
            'account_name' => 'سالم الفيتوري',
            'account_number' => $accountNumber,
        ]);
    }

    public function cancelled(): self
    {
        return $this->state(['status' => WithdrawalRequestStatus::Cancelled]);
    }

    public function rejected(string $reason = 'لا يوجد كاش اليوم'): self
    {
        return $this->state([
            'status' => WithdrawalRequestStatus::Rejected,
            'rejection_reason' => $reason,
            'decided_at' => now(),
        ]);
    }
}
