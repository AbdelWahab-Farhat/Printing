<?php

declare(strict_types=1);

namespace Tests\Feature\EmployeeWallet;

use App\Domain\EmployeeWallet\Models\EmployeeBankAccount;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use Illuminate\Testing\TestResponse;
use PHPUnit\Framework\Attributes\DataProvider;

/**
 * The one bank account an employee keeps, so they stop retyping it. Arrange - Act - Assert.
 */
class BankAccountTest extends EmployeeWalletTestCase
{
    private const IBAN = 'LY83002048000020100120361';

    public function test_an_employee_saves_their_account_cleaned(): void
    {
        // Arrange
        $headers = $this->auth();

        // Act
        $response = $this->save($headers, ['iban' => 'ly٨٣ 0020 4800 0020 1001 2036 1']);

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.wallet.bank_account.iban', self::IBAN)
            ->assertJsonPath('data.wallet.bank_account.bank_name', 'مصرف الجمهورية')
            ->assertJsonPath('data.wallet.bank_account.account_name', 'سالم الفيتوري');
        $this->read($headers, 'my-wallet')->assertJsonPath('data.bank_account.iban', self::IBAN);
    }

    public function test_saving_again_edits_the_same_account(): void
    {
        // Arrange
        $headers = $this->auth();
        $this->save($headers)->assertOk();

        // Act
        $this->save($headers, ['bank_name' => 'مصرف الوحدة'])->assertOk();

        // Assert
        $this->assertSame(1, EmployeeBankAccount::withTrashed()->count());
        $this->assertSame('مصرف الوحدة', EmployeeBankAccount::query()->sole()->bank_name);
    }

    /**
     * @param  array<string, mixed>  $broken
     */
    #[DataProvider('accountsThatCannotStand')]
    public function test_an_account_that_cannot_stand_is_refused(array $broken, string $field): void
    {
        $response = $this->save($this->auth(), $broken);

        $response->assertUnprocessable()->assertJsonValidationErrors($field);
        $this->assertSame(0, EmployeeBankAccount::query()->count());
    }

    /**
     * @return array<string, array{array<string, mixed>, string}>
     */
    public static function accountsThatCannotStand(): array
    {
        return [
            'a mistyped digit' => [['iban' => 'LY83002048000020100120362'], 'iban'],
            'not an iban' => [['iban' => '0021445881'], 'iban'],
            'no iban' => [['iban' => null], 'iban'],
            'no bank' => [['bank_name' => ''], 'bank_name'],
            'no holder' => [['account_name' => ''], 'account_name'],
        ];
    }

    public function test_removing_it_leaves_no_account_and_can_be_repeated(): void
    {
        // Arrange
        $headers = $this->auth();
        $this->save($headers)->assertOk();

        // Act
        $response = $this->remove($headers);
        $again = $this->remove($headers);

        // Assert
        $response->assertOk()->assertJsonPath('data.wallet.bank_account', null);
        $again->assertOk();
        $this->save($headers)->assertOk();
    }

    public function test_an_earlier_request_keeps_the_details_it_was_made_with(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $headers = $this->headersFor($employee);
        $this->save($headers)->assertOk();
        $id = $this->askFor($headers, '400', [
            'method' => 'bank_transfer',
            'bank_name' => 'مصرف الجمهورية',
            'account_name' => 'سالم الفيتوري',
            'account_number' => self::IBAN,
        ])->assertCreated()->json('data.request.id');

        // Act
        $this->save($headers, ['iban' => 'LY38021001000000123456789', 'bank_name' => 'مصرف الوحدة'])->assertOk();
        $this->remove($headers)->assertOk();

        // Assert
        $request = EmployeeWithdrawalRequest::query()->findOrFail($id);
        $this->assertSame([self::IBAN, 'مصرف الجمهورية'], [$request->account_number, $request->bank_name]);
    }

    public function test_one_employees_account_is_not_anothers(): void
    {
        // Arrange
        $this->save($this->auth())->assertOk();
        $other = $this->auth();

        // Act
        $this->remove($other)->assertOk();

        // Assert
        $this->read($other, 'my-wallet')->assertJsonPath('data.bank_account', null);
        $this->assertSame(1, EmployeeBankAccount::query()->count());
    }

    /**
     * @param  array<string, string>  $headers
     * @param  array<string, mixed>  $payload
     */
    private function save(array $headers, array $payload = []): TestResponse
    {
        $this->app->get('auth')->forgetGuards();

        return $this->withHeaders($headers)->putJson('/api/v1/my-wallet/bank-account', [
            'account_name' => 'سالم الفيتوري',
            'bank_name' => 'مصرف الجمهورية',
            'iban' => self::IBAN,
            ...$payload,
        ]);
    }

    /**
     * @param  array<string, string>  $headers
     */
    private function remove(array $headers): TestResponse
    {
        $this->app->get('auth')->forgetGuards();

        return $this->withHeaders($headers)->deleteJson('/api/v1/my-wallet/bank-account');
    }
}
