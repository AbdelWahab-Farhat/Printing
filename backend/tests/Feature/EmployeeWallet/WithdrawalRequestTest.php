<?php

declare(strict_types=1);

namespace Tests\Feature\EmployeeWallet;

use App\Domain\EmployeeWallet\Models\EmployeeWalletEntry;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Treasury\Models\TreasuryMovement;
use PHPUnit\Framework\Attributes\DataProvider;

/**
 * Asking for money from one's own wallet, and changing one's mind. Arrange - Act - Assert.
 */
class WithdrawalRequestTest extends EmployeeWalletTestCase
{
    private const TRANSFER = [
        'method' => 'bank_transfer',
        'bank_name' => 'مصرف الجمهورية',
        'account_name' => 'سالم الفيتوري',
        'account_number' => 'LY83 0020 4800 0020 1001 2036 1',
    ];

    public function test_asking_reserves_the_money_and_moves_none(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $headers = $this->headersFor($employee);
        $before = [EmployeeWalletEntry::query()->count(), TreasuryMovement::query()->count()];

        // Act
        $response = $this->askFor($headers, '400', ['note' => 'قبل العيد']);

        // Assert
        $response->assertCreated()
            ->assertJsonPath('data.request.status', 'pending')
            ->assertJsonPath('data.request.status_label', 'قيد المراجعة')
            ->assertJsonPath('data.request.amount', '400.00')
            ->assertJsonPath('data.request.method_label', 'كاش')
            ->assertJsonPath('data.request.note', 'قبل العيد')
            ->assertJsonPath('data.request.can_cancel', true)
            ->assertJsonPath('data.wallet.balance', '1000.00')
            ->assertJsonPath('data.wallet.held', '400.00')
            ->assertJsonPath('data.wallet.available', '600.00')
            ->assertJsonPath('data.wallet.pending_request.amount', '400.00');
        $this->assertSame($before, [EmployeeWalletEntry::query()->count(), TreasuryMovement::query()->count()]);
        $this->assertSame('1000.00', $this->balance($employee));
    }

    public function test_my_wallet_tells_the_three_figures_and_the_open_request(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $headers = $this->headersFor($employee);

        // Act
        $before = $this->read($headers, 'my-wallet');
        $this->askFor($headers, '400')->assertCreated();
        $after = $this->read($headers, 'my-wallet');

        // Assert — `balance` is the total in both, as installed apps expect.
        $before->assertOk()
            ->assertJsonPath('data.balance', '1000.00')
            ->assertJsonPath('data.held', '0.00')
            ->assertJsonPath('data.available', '1000.00')
            ->assertJsonPath('data.pending_request', null)
            ->assertJsonPath('data.bank_account', null);
        $after->assertOk()
            ->assertJsonPath('data.balance', '1000.00')
            ->assertJsonPath('data.held', '400.00')
            ->assertJsonPath('data.available', '600.00')
            ->assertJsonPath('data.pending_request.status', 'pending');
    }

    public function test_a_transfer_keeps_where_it_is_to_go(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');

        // Act
        $response = $this->askFor($this->headersFor($employee), '400', self::TRANSFER);

        // Assert — an IBAN is stored cleaned.
        $response->assertCreated()
            ->assertJsonPath('data.request.bank_name', 'مصرف الجمهورية')
            ->assertJsonPath('data.request.account_name', 'سالم الفيتوري')
            ->assertJsonPath('data.request.account_number', 'LY83002048000020100120361');
    }

    public function test_a_transfer_may_go_to_a_number_that_is_not_an_iban(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');

        // Act
        $response = $this->askFor($this->headersFor($employee), '400', [
            ...self::TRANSFER,
            'account_number' => ' 0021-445-881 ',
        ]);

        // Assert
        $response->assertCreated()->assertJsonPath('data.request.account_number', '0021-445-881');
    }

    /**
     * @param  array<string, mixed>  $payload
     */
    #[DataProvider('requestsThatCannotStand')]
    public function test_a_request_that_cannot_stand_is_refused(array $payload, string $field): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');

        // Act
        $response = $this->askFor($this->headersFor($employee), '400', $payload);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors($field);
        $this->assertSame(0, EmployeeWithdrawalRequest::query()->count());
    }

    /**
     * @return array<string, array{array<string, mixed>, string}>
     */
    public static function requestsThatCannotStand(): array
    {
        return [
            'nothing' => [['amount' => '0'], 'amount'],
            'a negative amount' => [['amount' => '-5'], 'amount'],
            'three decimals' => [['amount' => '10.555'], 'amount'],
            'more than is there' => [['amount' => '1000.01'], 'amount'],
            'by card' => [['method' => 'bank_card'], 'method'],
            'by Libyana' => [['method' => 'libyana'], 'method'],
            'a transfer with no bank' => [[...self::TRANSFER, 'bank_name' => null], 'bank_name'],
            'a transfer to nobody' => [[...self::TRANSFER, 'account_name' => null], 'account_name'],
            'a transfer to no number' => [[...self::TRANSFER, 'account_number' => ''], 'account_number'],
            'cash with a bank account' => [[...self::TRANSFER, 'method' => 'cash'], 'account_number'],
            'a long note' => [['note' => str_repeat('أ', 501)], 'note'],
        ];
    }

    public function test_a_wallet_in_debt_cannot_ask(): void
    {
        // Arrange
        $employee = User::factory()->create();
        $this->adjust(
            $this->auth([...self::ALL_GRANTS, PermissionName::TakeEmployeeWalletsBelowZero]),
            $employee,
            ['direction' => 'debit', 'amount' => '50'],
        )->assertCreated();

        // Act
        $response = $this->askFor($this->headersFor($employee), '1');

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('amount');
        $this->assertStringContainsString('دَين', (string) $response->json('errors.amount.0'));
    }

    public function test_a_second_request_waits_for_the_first(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $headers = $this->headersFor($employee);
        $first = $this->askFor($headers, '100')->assertCreated()->json('data.request.id');

        // Act
        $second = $this->askFor($headers, '100');
        $this->cancelRequest($headers, $first)->assertOk();
        $afterwards = $this->askFor($headers, '100');

        // Assert
        $second->assertUnprocessable();
        $this->assertStringContainsString('طلب سحب معلّق', (string) $second->json('message'));
        $afterwards->assertCreated();
    }

    public function test_a_double_tap_makes_one_request(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $headers = $this->headersFor($employee);

        // Act
        $first = $this->askFor($headers, '100', ['client_token' => 'tap-1']);
        $second = $this->askFor($headers, '100', ['client_token' => 'tap-1']);

        // Assert
        $first->assertCreated();
        $second->assertOk()->assertJsonPath('data.request.id', $first->json('data.request.id'));
        $this->assertSame(1, EmployeeWithdrawalRequest::query()->count());
    }

    public function test_cancelling_gives_the_money_back_to_available(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $headers = $this->headersFor($employee);
        $id = $this->askFor($headers, '400')->json('data.request.id');
        $before = [EmployeeWalletEntry::query()->count(), TreasuryMovement::query()->count()];

        // Act — and once more, as after a lost answer.
        $response = $this->cancelRequest($headers, $id);
        $again = $this->cancelRequest($headers, $id);

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.request.status', 'cancelled')
            ->assertJsonPath('data.request.can_cancel', false)
            ->assertJsonPath('data.wallet.available', '1000.00')
            ->assertJsonPath('data.wallet.pending_request', null);
        $again->assertOk()->assertJsonPath('data.request.status', 'cancelled');
        $this->assertSame($before, [EmployeeWalletEntry::query()->count(), TreasuryMovement::query()->count()]);
    }

    public function test_a_decided_request_cannot_be_cancelled(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');
        $this->approve($this->approver(), $id)->assertOk();

        // Act
        $response = $this->cancelRequest($this->headersFor($employee), $id);

        // Assert
        $response->assertConflict();
        $this->assertSame('approved', EmployeeWithdrawalRequest::query()->findOrFail($id)->status->value);
    }

    public function test_somebody_elses_request_does_not_exist_for_me(): void
    {
        // Arrange — even for an administrator: cancelling belongs to the one who asked.
        $id = $this->openRequest($this->employeeWith('1000'), '400');

        // Act & Assert
        $this->cancelRequest($this->auth(), $id)->assertNotFound();
        $this->cancelRequest($this->headersFor($this->admin()), $id)->assertNotFound();
        $this->assertSame('pending', EmployeeWithdrawalRequest::query()->findOrFail($id)->status->value);
    }

    public function test_my_requests_are_mine_newest_first_and_filtered(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $headers = $this->headersFor($employee);
        $first = $this->askFor($headers, '100')->json('data.request.id');
        $this->cancelRequest($headers, $first);
        $second = $this->askFor($headers, '200')->json('data.request.id');
        $this->openRequest($this->employeeWith('1000'), '300');

        // Act
        $all = $this->read($headers, 'my-wallet/withdrawal-requests');
        $cancelled = $this->read($headers, 'my-wallet/withdrawal-requests?status=cancelled');
        $unknown = $this->read($headers, 'my-wallet/withdrawal-requests?status=paid');

        // Assert
        $all->assertOk();
        $this->assertSame([$second, $first], array_column((array) $all->json('data'), 'id'));
        $this->assertSame([$first], array_column((array) $cancelled->json('data'), 'id'));
        $unknown->assertUnprocessable()->assertJsonValidationErrors('status');
    }
}
