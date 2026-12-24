<?php

namespace Database\Factories;

use App\Domain\EmployeeWallet\Models\EmployeeBankAccount;
use App\Domain\Identity\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<EmployeeBankAccount>
 */
class EmployeeBankAccountFactory extends Factory
{
    /** @var class-string<EmployeeBankAccount> */
    protected $model = EmployeeBankAccount::class;

    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'account_name' => 'سالم الفيتوري',
            'bank_name' => 'مصرف الجمهورية',
            'iban' => 'LY83002048000020100120361',
        ];
    }
}
