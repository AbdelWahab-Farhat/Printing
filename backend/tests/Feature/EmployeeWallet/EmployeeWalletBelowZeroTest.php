<?php

declare(strict_types=1);

namespace Tests\Feature\EmployeeWallet;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;

/**
 * «خصم وسحب تحت الصفر» — EMPLOYEE-WALLET-DESIGN §١٥.
 *
 * With `users.wallet.below_zero` on top of the adjust or withdraw grant, a debit adjustment or a
 * withdrawal (an advance) may leave the wallet negative: the employee owes the company. Without
 * it nothing changes. The payable stays minus the wallets throughout, and `wallets:check` passes,
 * listing the negative wallet.
 */
class EmployeeWalletBelowZeroTest extends EmployeeWalletTestCase
{
    /** @return array<string, string> */
    private function trusted(): array
    {
        return $this->auth([...self::ALL_GRANTS, PermissionName::TakeEmployeeWalletsBelowZero]);
    }

    public function test_a_debit_adjustment_may_take_an_empty_wallet_below_zero(): void
    {
        // Arrange
        $employee = User::factory()->create();

        // Act
        $response = $this->adjust($this->trusted(), $employee, [
            'direction' => 'debit',
            'amount' => '150',
            'reason' => 'لوح طباعة مكسور',
        ]);

        // Assert
        $response->assertCreated()->assertJsonPath('data.balance', '-150.00');
        $this->assertSame('-150.00', $this->balance($employee));
        $this->assertSame('150.00', $this->accountBalance($this->walletsPayable()));
        $this->assertSame('0.00', $this->accountBalance($this->defaultCash()));
        $this->artisan('wallets:check')
            ->expectsOutputToContain("محفظة الموظف #{$employee->id} تحت الصفر: -150.00")
            ->assertSuccessful();
    }

    public function test_without_the_grant_a_debit_adjustment_still_stops_at_zero(): void
    {
        // Arrange
        $employee = User::factory()->create();

        // Act
        $response = $this->adjust($this->manager(), $employee, ['direction' => 'debit', 'amount' => '1']);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('amount');
        $this->assertSame('0.00', $this->balance($employee));
    }

    public function test_an_advance_takes_the_cash_and_leaves_the_wallet_owing(): void
    {
        // Arrange — another employee's deposit puts 300 in the drawer.
        $employee = User::factory()->create();
        $headers = $this->trusted();
        $this->deposit($headers, User::factory()->create(), ['amount' => '300'])->assertCreated();

        // Act
        $response = $this->withdraw($headers, $employee, ['amount' => '300']);

        // Assert
        $response->assertCreated()->assertJsonPath('data.balance', '-300.00');
        $this->assertSame('0.00', $this->accountBalance($this->defaultCash()));
        $this->assertSame('0.00', $this->accountBalance($this->walletsPayable()));
        $this->artisan('wallets:check')->assertSuccessful();
    }

    public function test_the_next_salary_fills_the_advance_first(): void
    {
        // Arrange
        $employee = User::factory()->create();
        $headers = $this->trusted();
        $this->deposit($headers, User::factory()->create(), ['amount' => '300'])->assertCreated();
        $this->withdraw($headers, $employee, ['amount' => '300'])->assertCreated();

        // Act
        $response = $this->credit($headers, $employee, ['amount' => '1000']);

        // Assert
        $response->assertCreated()->assertJsonPath('data.balance', '700.00');
        $this->artisan('wallets:check')->assertSuccessful();
    }

    public function test_an_advance_still_needs_the_cash_in_the_drawer(): void
    {
        // Arrange
        $employee = User::factory()->create();

        // Act
        $response = $this->withdraw($this->trusted(), $employee, ['amount' => '100']);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('amount');
        $this->assertSame('0.00', $this->balance($employee));
    }

    public function test_without_the_grant_a_wallet_in_debt_refuses_a_withdrawal_and_says_why(): void
    {
        // Arrange
        $employee = User::factory()->create();
        $this->adjust($this->trusted(), $employee, ['direction' => 'debit', 'amount' => '40'])->assertCreated();
        $this->deposit($this->manager(), User::factory()->create(), ['amount' => '100'])->assertCreated();

        // Act
        $response = $this->withdraw($this->manager(), $employee, ['amount' => '10']);

        // Assert
        $response->assertUnprocessable()
            ->assertJsonValidationErrors(['amount' => 'على المحفظة دَين (40.00)، فلا يُخصم منها شيء']);
        $this->assertSame('-40.00', $this->balance($employee));
    }

    public function test_an_administrator_holds_the_grant_without_being_given_it(): void
    {
        // Arrange
        $employee = User::factory()->create();

        // Act
        $response = $this->adjust($this->headersFor($this->admin()), $employee, ['direction' => 'debit', 'amount' => '25']);

        // Assert
        $response->assertCreated()->assertJsonPath('data.balance', '-25.00');
    }

    public function test_the_grant_alone_does_not_open_the_adjustment(): void
    {
        // Arrange
        $employee = User::factory()->create();
        $headers = $this->auth([PermissionName::ViewEmployeeWallets, PermissionName::TakeEmployeeWalletsBelowZero]);

        // Act
        $response = $this->adjust($headers, $employee, ['direction' => 'debit', 'amount' => '25']);

        // Assert
        $response->assertForbidden();
        $this->assertSame('0.00', $this->balance($employee));
    }
}
