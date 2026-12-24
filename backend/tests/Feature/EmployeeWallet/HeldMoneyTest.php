<?php

declare(strict_types=1);

namespace Tests\Feature\EmployeeWallet;

use App\Domain\EmployeeWallet\EmployeeWalletService;
use App\Domain\EmployeeWallet\Models\EmployeeWalletEntry;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use Illuminate\Support\Facades\DB;
use PHPUnit\Framework\Attributes\DataProvider;

/**
 * Money an employee asked for is spoken for until somebody decides: none of the three actions that
 * lower a balance may reach it, whoever is asking. Arrange - Act - Assert.
 */
class HeldMoneyTest extends EmployeeWalletTestCase
{
    /**
     * @return array<string, array{bool}>
     */
    public static function withAndWithoutBelowZero(): array
    {
        return ['an ordinary manager' => [false], 'one who may go below zero' => [true]];
    }

    #[DataProvider('withAndWithoutBelowZero')]
    public function test_a_withdrawal_reaches_the_available_money_and_no_further(bool $belowZero): void
    {
        // Arrange — 1,000 in the wallet and in the drawer, 400 asked for.
        $headers = $this->headers($belowZero);
        $employee = $this->employeeWith1000($headers);
        $this->hold($employee, '400');

        // Act
        $tooMuch = $this->withdraw($headers, $employee, ['amount' => '600.01']);
        $exact = $this->withdraw($headers, $employee, ['amount' => '600']);

        // Assert
        $tooMuch->assertUnprocessable()->assertJsonValidationErrors('amount');
        $this->assertStringContainsString('400.00', (string) $tooMuch->json('errors.amount.0'));
        $exact->assertCreated();
        $this->assertSame('400.00', $this->balance($employee));
    }

    #[DataProvider('withAndWithoutBelowZero')]
    public function test_a_downward_adjustment_reaches_the_available_money_and_no_further(bool $belowZero): void
    {
        // Arrange
        $headers = $this->headers($belowZero);
        $employee = $this->employeeWith1000($headers);
        $this->hold($employee, '400');

        // Act
        $tooMuch = $this->adjust($headers, $employee, ['direction' => 'debit', 'amount' => '600.01']);
        $exact = $this->adjust($headers, $employee, ['direction' => 'debit', 'amount' => '600']);

        // Assert
        $tooMuch->assertUnprocessable()->assertJsonValidationErrors('amount');
        $this->assertStringContainsString('400.00', (string) $tooMuch->json('errors.amount.0'));
        $exact->assertCreated();
        $this->assertSame('400.00', $this->balance($employee));
    }

    #[DataProvider('withAndWithoutBelowZero')]
    public function test_undoing_money_that_came_in_does_not_reach_what_is_held(bool $belowZero): void
    {
        // Arrange
        $headers = $this->headers($belowZero);
        $employee = $this->employeeWith1000($headers);
        $entry = EmployeeWalletEntry::query()->where('user_id', $employee->id)->sole();
        $request = $this->hold($employee, '400');

        // Act
        $whileOpen = $this->reverse($headers, (int) $entry->id);
        DB::table('employee_withdrawal_requests')->where('id', $request->id)->update(['status' => 'cancelled']);
        $afterwards = $this->reverse($headers, (int) $entry->id);

        // Assert
        $whileOpen->assertUnprocessable();
        $this->assertStringContainsString('400.00', (string) $whileOpen->json('message'));
        $afterwards->assertCreated();
        $this->assertSame('0.00', $this->balance($employee));
    }

    public function test_money_coming_in_is_never_stopped_by_a_request(): void
    {
        // Arrange
        $headers = $this->manager();
        $employee = $this->employeeWith1000($headers);
        $this->hold($employee, '1000');

        // Act
        $this->deposit($headers, $employee, ['amount' => '10'])->assertCreated();
        $this->credit($headers, $employee, ['amount' => '20'])->assertCreated();
        $this->adjust($headers, $employee, ['direction' => 'credit', 'amount' => '30'])->assertCreated();
        app(EmployeeWalletService::class)->paySalary((int) $employee->id, '40', '2026-12', 'راتب ديسمبر');

        // Assert
        $this->assertSame('1100.00', $this->balance($employee));
    }

    public function test_undoing_a_withdrawal_puts_money_back_whatever_is_held(): void
    {
        // Arrange
        $headers = $this->manager();
        $employee = $this->employeeWith1000($headers);
        $withdrawal = $this->withdraw($headers, $employee, ['amount' => '600'])->assertCreated();
        $this->hold($employee, '400');

        // Act
        $response = $this->reverse($headers, (int) $withdrawal->json('data.entry.id'));

        // Assert
        $response->assertCreated();
        $this->assertSame('1000.00', $this->balance($employee));
    }

    public function test_with_nothing_held_below_zero_works_as_it_did(): void
    {
        // Arrange — another employee's deposit fills the drawer.
        $headers = $this->headers(true);
        $employee = $this->employeeWith1000($headers);
        $this->deposit($headers, User::factory()->create(), ['amount' => '500'])->assertCreated();
        EmployeeWithdrawalRequest::factory()->for($employee, 'employee')->cancelled()->create(['amount' => '400']);

        // Act
        $response = $this->withdraw($headers, $employee, ['amount' => '1500']);

        // Assert
        $response->assertCreated()->assertJsonPath('data.balance', '-500.00');
    }

    public function test_one_employees_request_holds_nothing_in_another_wallet(): void
    {
        // Arrange
        $headers = $this->manager();
        $employee = $this->employeeWith1000($headers);
        $this->hold(User::factory()->create(), '400');

        // Act
        $response = $this->withdraw($headers, $employee, ['amount' => '1000']);

        // Assert
        $response->assertCreated();
    }

    public function test_the_check_fails_when_a_wallet_holds_less_than_was_asked_for(): void
    {
        // Arrange
        $headers = $this->manager();
        $employee = $this->employeeWith1000($headers);
        $this->hold($employee, '400');
        $this->artisan('wallets:check')->assertSuccessful();

        // Act — a figure no action would write.
        DB::table('employee_withdrawal_requests')->where('user_id', $employee->id)->update(['amount' => '1000.01']);

        // Assert
        $this->artisan('wallets:check')
            ->expectsOutputToContain("#{$employee->id}")
            ->assertFailed();
    }

    /**
     * @return array<string, string>
     */
    private function headers(bool $belowZero): array
    {
        return $this->auth($belowZero
            ? [...self::ALL_GRANTS, PermissionName::TakeEmployeeWalletsBelowZero]
            : self::ALL_GRANTS);
    }

    /**
     * @param  array<string, string>  $headers
     */
    private function employeeWith1000(array $headers): User
    {
        $employee = User::factory()->create();
        $this->deposit($headers, $employee, ['amount' => '1000'])->assertCreated();

        return $employee;
    }

    private function hold(User $employee, string $amount): EmployeeWithdrawalRequest
    {
        return EmployeeWithdrawalRequest::factory()->for($employee, 'employee')->create(['amount' => $amount]);
    }
}
