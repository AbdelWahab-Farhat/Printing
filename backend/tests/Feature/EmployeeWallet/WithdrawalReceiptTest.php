<?php

declare(strict_types=1);

namespace Tests\Feature\EmployeeWallet;

use App\Domain\EmployeeWallet\Models\EmployeeWalletEntry;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Testing\TestResponse;

/**
 * Who may open the receipt of a transfer. A bank receipt prints the whole account number, so it is
 * for whoever is shown that number: the employee, and those who pay. Arrange - Act - Assert.
 */
class WithdrawalReceiptTest extends EmployeeWalletTestCase
{
    public function test_the_employee_opens_the_receipt_of_their_paid_transfer(): void
    {
        // Arrange
        $employee = $this->employeeWithBankMoney('1000');
        $this->payByTransfer($employee, UploadedFile::fake()->create('حوالة.jpg', 20, 'image/jpeg'));

        // Act
        $response = $this->read($this->headersFor($employee), 'my-wallet/withdrawal-requests');

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.0.has_receipt', true)
            ->assertJsonPath('data.0.receipt_is_image', true)
            ->assertJsonPath('data.0.receipt_filename', 'حوالة.jpg');
        $this->assertStringContainsString($this->storedReceipt(), (string) $response->json('data.0.receipt_url'));
    }

    public function test_whoever_paid_is_answered_with_the_receipt_and_finds_it_in_the_queue(): void
    {
        // Arrange
        $employee = $this->employeeWithBankMoney('1000');

        // Act
        $paid = $this->payByTransfer($employee);
        $queue = $this->read($this->approver(), 'employee-withdrawal-requests?status=approved');

        // Assert
        foreach ([$paid->json('data.request'), $queue->json('data.0')] as $request) {
            $this->assertTrue($request['has_receipt']);
            $this->assertFalse($request['receipt_is_image']);
            $this->assertSame('حوالة.pdf', $request['receipt_filename']);
            $this->assertStringContainsString($this->storedReceipt(), $request['receipt_url']);
        }
    }

    public function test_a_request_with_nothing_attached_has_no_receipt(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $this->approve($this->approver(), $this->openRequest($employee, '400'))->assertOk();
        $this->openRequest($employee, '100');

        // Act
        $response = $this->read($this->headersFor($employee), 'my-wallet/withdrawal-requests');

        // Assert
        foreach ([0 => 'pending', 1 => 'approved'] as $index => $status) {
            $response->assertJsonPath("data.{$index}.status", $status)
                ->assertJsonPath("data.{$index}.has_receipt", false)
                ->assertJsonPath("data.{$index}.receipt_is_image", false)
                ->assertJsonPath("data.{$index}.receipt_url", null)
                ->assertJsonPath("data.{$index}.receipt_filename", null);
        }
    }

    public function test_a_reader_shown_a_masked_number_is_not_given_the_receipt(): void
    {
        // Arrange
        $employee = $this->employeeWithBankMoney('1000');
        $this->payByTransfer($employee);
        $reader = $this->auth([PermissionName::ViewEmployeeWallets]);

        // Act
        $request = $this->read($reader, 'employee-withdrawal-requests?status=approved');
        $ofEmployee = $this->read($reader, "users/{$employee->id}/wallet/entries?type=withdrawal");
        $ofEverybody = $this->read($reader, 'employee-wallet-entries?type=withdrawal');

        // Assert
        foreach ([$request, $ofEmployee, $ofEverybody] as $response) {
            $response->assertOk()
                ->assertJsonCount(1, 'data')
                ->assertJsonPath('data.0.has_receipt', false)
                ->assertJsonPath('data.0.receipt_is_image', false)
                ->assertJsonPath('data.0.receipt_url', null)
                ->assertJsonPath('data.0.receipt_filename', null);
        }
    }

    public function test_those_who_pay_find_it_on_the_withdrawal_in_the_wallet(): void
    {
        // Arrange
        $employee = $this->employeeWithBankMoney('1000');
        $this->payByTransfer($employee);

        foreach ([PermissionName::WithdrawFromEmployeeWallets, PermissionName::ApproveEmployeeWithdrawals] as $pays) {
            // Act
            $response = $this->read(
                $this->auth([PermissionName::ViewEmployeeWallets, $pays]),
                "users/{$employee->id}/wallet/entries?type=withdrawal",
            );

            // Assert
            $response->assertOk()->assertJsonPath('data.0.has_receipt', true);
            $this->assertStringContainsString($this->storedReceipt(), (string) $response->json('data.0.receipt_url'));
        }
    }

    public function test_a_deposits_receipt_is_still_for_everyone_who_reads_the_wallet(): void
    {
        // Arrange
        $employee = $this->employeeWithBankMoney('1000');

        // Act
        $response = $this->read(
            $this->auth([PermissionName::ViewEmployeeWallets]),
            "users/{$employee->id}/wallet/entries",
        );

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.0.type', 'deposit')
            ->assertJsonPath('data.0.has_receipt', true);
        $this->assertNotNull($response->json('data.0.receipt_url'));
    }

    private function payByTransfer(User $employee, ?UploadedFile $receipt = null): TestResponse
    {
        return $this->approve($this->approver(), $this->askForTransfer($employee, '400'), [
            'receipt' => $receipt ?? UploadedFile::fake()->create('حوالة.pdf', 20, 'application/pdf'),
        ])->assertOk();
    }

    /** Where the last receipt was stored: its link has to lead to that file. */
    private function storedReceipt(): string
    {
        return basename((string) EmployeeWalletEntry::query()->latest('id')->firstOrFail()->receipt_path);
    }
}
