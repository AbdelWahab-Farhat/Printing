<?php

declare(strict_types=1);

namespace Tests\Feature\EmployeeWallet;

use App\Domain\Audit\Models\ActivityLog;
use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Exceptions\WithdrawalRequestIsPermanent;
use App\Domain\EmployeeWallet\Models\EmployeeBankAccount;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\Identity\Models\User;
use Illuminate\Database\QueryException;
use PHPUnit\Framework\Attributes\DataProvider;

/**
 * What the database itself refuses, whatever PHP does, and what the audit trail keeps.
 * Arrange - Act - Assert.
 */
class WithdrawalRequestTableTest extends EmployeeWalletTestCase
{
    private const IBAN = 'LY83002048000020100120361';

    /**
     * @param  array<string, mixed>  $broken
     */
    #[DataProvider('shapesThatMakeNoSense')]
    public function test_the_table_refuses_a_shape_that_makes_no_sense(array $broken, string $constraint): void
    {
        $this->expectException(QueryException::class);
        $this->expectExceptionMessage($constraint);

        EmployeeWithdrawalRequest::factory()->create($broken);
    }

    /**
     * @return array<string, array{array<string, mixed>, string}>
     */
    public static function shapesThatMakeNoSense(): array
    {
        return [
            'an amount of zero' => [['amount' => '0'], 'employee_withdrawal_requests_amount_positive'],
            'cash with a bank' => [['bank_name' => 'مصرف الجمهورية'], 'employee_withdrawal_requests_bank_details'],
            'a transfer to nowhere' => [['method' => 'bank_transfer'], 'employee_withdrawal_requests_bank_details'],
            'a method an employee cannot ask for' => [['method' => 'libyana'], 'employee_withdrawal_requests_bank_details'],
            'approved with nothing paid' => [
                ['status' => WithdrawalRequestStatus::Approved, 'decided_at' => '2026-12-24 10:00:00'],
                'employee_withdrawal_requests_decision',
            ],
            'rejected without a reason' => [
                ['status' => WithdrawalRequestStatus::Rejected, 'decided_at' => '2026-12-24 10:00:00'],
                'employee_withdrawal_requests_decision',
            ],
        ];
    }

    public function test_an_employee_has_one_open_request(): void
    {
        $employee = User::factory()->create();
        EmployeeWithdrawalRequest::factory()->for($employee, 'employee')->cancelled()->create();
        EmployeeWithdrawalRequest::factory()->for($employee, 'employee')->create();

        $this->expectException(QueryException::class);
        $this->expectExceptionMessage('employee_withdrawal_requests_one_pending');

        EmployeeWithdrawalRequest::factory()->for($employee, 'employee')->create();
    }

    public function test_an_employee_has_one_bank_account(): void
    {
        $employee = User::factory()->create();
        EmployeeBankAccount::factory()->for($employee, 'employee')->create()->delete();
        EmployeeBankAccount::factory()->for($employee, 'employee')->create();

        $this->expectException(QueryException::class);
        $this->expectExceptionMessage('employee_bank_accounts_one_per_employee');

        EmployeeBankAccount::factory()->for($employee, 'employee')->create();
    }

    public function test_a_request_is_never_deleted(): void
    {
        $request = EmployeeWithdrawalRequest::factory()->create();

        $this->expectException(WithdrawalRequestIsPermanent::class);

        $request->delete();
    }

    public function test_the_audit_trail_never_holds_a_full_account_number(): void
    {
        // Arrange
        $request = EmployeeWithdrawalRequest::factory()->transfer(self::IBAN)->create();
        $account = EmployeeBankAccount::factory()->create(['iban' => self::IBAN]);

        // Act — every event that writes a trail row.
        $account->forceFill(['iban' => 'LY38021001000000123456789'])->save();
        $account->delete();

        // Assert
        $trail = ActivityLog::query()
            ->whereIn('subject_type', [$request->getMorphClass(), $account->getMorphClass()])
            ->get();

        $this->assertCount(4, $trail);
        $everything = (string) json_encode($trail->toArray(), JSON_UNESCAPED_UNICODE);
        $this->assertStringNotContainsString(self::IBAN, $everything);
        $this->assertStringNotContainsString('LY38021001000000123456789', $everything);
        $this->assertStringContainsString('LY83 •••• 0361', $everything);
        $this->assertStringContainsString('LY38 •••• 6789', $everything);
    }

    public function test_a_change_hidden_by_the_mask_still_leaves_a_trace(): void
    {
        // Arrange — the two numbers read the same once masked.
        $account = EmployeeBankAccount::factory()->create(['iban' => 'LY83002048000020100120361']);

        // Act
        $account->forceFill(['iban' => 'LY83002048000099900120361'])->save();

        // Assert
        $this->assertSame(1, ActivityLog::query()
            ->where('subject_type', $account->getMorphClass())
            ->where('event', 'updated')
            ->count());
    }
}
