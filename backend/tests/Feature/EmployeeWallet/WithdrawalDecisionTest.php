<?php

declare(strict_types=1);

namespace Tests\Feature\EmployeeWallet;

use App\Domain\EmployeeWallet\DTOs\WithdrawalApprovalData;
use App\Domain\EmployeeWallet\EmployeeWalletService;
use App\Domain\EmployeeWallet\Exceptions\WithdrawalRequestAlreadyDecided;
use App\Domain\EmployeeWallet\Models\EmployeeWalletEntry;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Treasury\Models\TreasuryMovement;
use Illuminate\Http\UploadedFile;

/**
 * Paying what an employee asked for, or refusing it. Paying is today's withdrawal and nothing
 * else, so the treasury reads the same afterwards. Arrange - Act - Assert.
 */
class WithdrawalDecisionTest extends EmployeeWalletTestCase
{
    // ── Paying ───────────────────────────────────────────────────────────────────────────

    public function test_approving_pays_from_the_wallet_and_the_drawer(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');

        // Act
        $response = $this->approve($this->approver(), $id);

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.request.status', 'approved')
            ->assertJsonPath('data.request.can_decide', false)
            ->assertJsonPath('data.wallet.balance', '600.00')
            ->assertJsonPath('data.wallet.held', '0.00')
            ->assertJsonPath('data.wallet.available', '600.00');
        $request = EmployeeWithdrawalRequest::query()->findOrFail($id);
        $this->assertNotNull($request->entry_id);
        $this->assertNotNull($request->decided_at);
        $this->assertSame('600.00', $this->balance($employee));
        $this->assertSame('600.00', $this->accountBalance($this->defaultCash()));
        $this->artisan('wallets:check')->assertSuccessful();
    }

    public function test_it_writes_exactly_what_a_direct_withdrawal_writes(): void
    {
        // Arrange — two wallets alike, one paid directly and one by request.
        $this->freezeTime();
        $direct = $this->employeeWith('1000');
        $asked = $this->employeeWith('1000');
        $payer = User::factory()->create();
        $headers = $this->headersFor($payer, [
            PermissionName::WithdrawFromEmployeeWallets,
            PermissionName::ApproveEmployeeWithdrawals,
        ]);
        $id = $this->openRequest($asked, '400');

        // Act
        $directId = $this->withdraw($headers, $direct, ['amount' => '400'])->assertCreated()->json('data.entry.id');
        $this->approve($headers, $id)->assertOk();
        $paidId = (int) EmployeeWithdrawalRequest::query()->findOrFail($id)->entry_id;

        // Assert
        $this->assertSame($this->entryShape((int) $directId), $this->entryShape($paidId));
        $this->assertSame($this->movementShapes((int) $directId), $this->movementShapes($paidId));
        $this->assertCount(2, $this->movementShapes($paidId));
    }

    public function test_a_transfer_is_paid_with_its_receipt(): void
    {
        // Arrange
        $employee = $this->employeeWithBankMoney('1000');
        $id = $this->askForTransfer($employee, '400');

        // Act
        $without = $this->approve($this->approver(), $id);
        $with = $this->approve($this->approver(), $id, [
            'receipt' => UploadedFile::fake()->create('حوالة.pdf', 20, 'application/pdf'),
            'reference' => 'TRF-88',
        ]);

        // Assert
        $without->assertUnprocessable()->assertJsonValidationErrors('receipt');
        $with->assertOk()->assertJsonPath('data.request.status', 'approved');
        $entry = EmployeeWalletEntry::query()->latest('id')->firstOrFail();
        $this->assertTrue($entry->hasReceipt());
        $this->assertSame('TRF-88', $entry->reference);
        $this->assertSame('600.00', $this->accountBalance($this->defaultOf(AccountKind::Bank)));
    }

    public function test_the_payer_may_choose_another_account(): void
    {
        // Arrange — a second drawer with money of its own.
        $drawer = TreasuryAccount::factory()->create(['kind' => AccountKind::Cash, 'is_default' => false]);
        $employee = User::factory()->create();
        $this->deposit($this->manager(), $employee, ['amount' => '500', 'treasury_account_id' => $drawer->id])
            ->assertCreated();
        $id = $this->openRequest($employee, '400');

        // Act
        $fromDefault = $this->approve($this->approver(), $id);
        $fromDrawer = $this->approve($this->approver(), $id, ['treasury_account_id' => $drawer->id]);

        // Assert — the default drawer is empty, so nothing was written the first time.
        $fromDefault->assertUnprocessable();
        $fromDrawer->assertOk();
        $this->assertSame('100.00', $this->accountBalance($drawer));
    }

    public function test_an_account_that_cannot_pay_leaves_the_request_open(): void
    {
        // Arrange — the drawer is emptied after the employee asked.
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');
        $other = User::factory()->create();
        $this->credit($this->manager(), $other, ['amount' => '900'])->assertCreated();
        $this->withdraw($this->manager(), $other, ['amount' => '900'])->assertCreated();
        $before = [EmployeeWalletEntry::query()->count(), TreasuryMovement::query()->count()];

        // Act
        $response = $this->approve($this->approver(), $id);

        // Assert
        $response->assertUnprocessable();
        $this->assertSame($before, [EmployeeWalletEntry::query()->count(), TreasuryMovement::query()->count()]);
        $this->assertStillOpen($employee, $id, '600.00');
    }

    public function test_a_locked_period_leaves_the_request_open(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');
        $this->lockUntil(now()->addDay());

        // Act
        $response = $this->approve($this->approver(), $id);

        // Assert
        $response->assertUnprocessable();
        $this->assertStillOpen($employee, $id, '600.00');
    }

    public function test_a_lost_answer_repeated_pays_once(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');
        $headers = $this->approver();

        // Act
        $first = $this->approve($headers, $id, ['client_token' => 'pay-1']);
        $again = $this->approve($headers, $id, ['client_token' => 'pay-1']);
        $another = $this->approve($headers, $id, ['client_token' => 'pay-2']);
        $none = $this->approve($headers, $id);

        // Assert
        $first->assertOk();
        $again->assertOk()->assertJsonPath('data.request.entry_id', $first->json('data.request.entry_id'));
        $another->assertConflict();
        $none->assertConflict();
        $this->assertSame('600.00', $this->balance($employee));
    }

    public function test_a_request_cancelled_meanwhile_pays_nothing(): void
    {
        // Arrange — finance read the request before the employee took it back.
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');
        $asFinanceReadIt = EmployeeWithdrawalRequest::query()->findOrFail($id);
        $this->cancelRequest($this->headersFor($employee), $id)->assertOk();

        // Act
        $response = $this->approve($this->approver(), $id);
        $refusal = null;

        try {
            app(EmployeeWalletService::class)->approveWithdrawal(
                $asFinanceReadIt,
                WithdrawalApprovalData::fromArray([]),
                $this->admin(),
            );
        } catch (WithdrawalRequestAlreadyDecided $refused) {
            $refusal = $refused;
        }

        // Assert — the stale copy says pending; the row under the lock does not.
        $response->assertConflict();
        $this->assertStringContainsString('ألغى', (string) $response->json('message'));
        $this->assertNotNull($refusal);
        $this->assertSame('1000.00', $this->balance($employee));
    }

    public function test_the_amount_paid_is_the_amount_asked_for(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');

        // Act — nothing in the request body can change it.
        $this->approve($this->approver(), $id, ['amount' => '900', 'method' => 'libyana'])->assertOk();

        // Assert
        $this->assertSame('600.00', $this->balance($employee));
    }

    public function test_the_whole_wallet_can_be_paid_out(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '1000');

        // Act
        $response = $this->approve($this->approver(), $id);

        // Assert
        $response->assertOk()->assertJsonPath('data.wallet.available', '0.00');
    }

    public function test_a_stopped_employees_request_can_still_be_settled(): void
    {
        // Arrange
        $paid = $this->employeeWith('1000');
        $refused = $this->employeeWith('1000');
        $paidId = $this->openRequest($paid, '400');
        $refusedId = $this->openRequest($refused, '400');
        User::query()->whereKey([$paid->id, $refused->id])->update(['is_active' => false]);

        // Act & Assert
        $this->approve($this->approver(), $paidId)->assertOk();
        $this->reject($this->approver(), $refusedId)->assertOk();
        $this->assertSame('600.00', $this->balance($paid));
    }

    public function test_undoing_the_payout_returns_the_money_and_does_not_reopen(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $headers = $this->headersFor($employee);
        $id = $this->openRequest($employee, '400');
        $this->approve($this->approver(), $id)->assertOk();
        $entryId = (int) EmployeeWithdrawalRequest::query()->findOrFail($id)->entry_id;

        // Act
        $this->reverse($this->manager(), $entryId)->assertCreated();

        // Assert
        $mine = $this->read($headers, 'my-wallet/withdrawal-requests');
        $mine->assertJsonPath('data.0.status', 'approved')->assertJsonPath('data.0.is_payout_reversed', true);
        $this->read($headers, 'my-wallet')
            ->assertJsonPath('data.available', '1000.00')
            ->assertJsonPath('data.pending_request', null);
        $this->askFor($headers, '100')->assertCreated();
        $this->artisan('wallets:check')->assertSuccessful();
    }

    // ── Refusing ─────────────────────────────────────────────────────────────────────────

    public function test_refusing_frees_the_money_and_tells_the_employee_why(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');
        $before = [EmployeeWalletEntry::query()->count(), TreasuryMovement::query()->count()];

        // Act
        $response = $this->reject($this->approver(), $id, 'لا يوجد كاش اليوم');

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.request.status', 'rejected')
            ->assertJsonPath('data.wallet.available', '1000.00');
        $this->read($this->headersFor($employee), 'my-wallet/withdrawal-requests')
            ->assertJsonPath('data.0.rejection_reason', 'لا يوجد كاش اليوم');
        $this->assertSame($before, [EmployeeWalletEntry::query()->count(), TreasuryMovement::query()->count()]);
    }

    public function test_refusing_needs_a_reason(): void
    {
        // Arrange
        $id = $this->openRequest($this->employeeWith('1000'), '400');

        // Act & Assert
        $this->reject($this->approver(), $id, null)->assertUnprocessable()->assertJsonValidationErrors('reason');
        $this->reject($this->approver(), $id, '   ')->assertUnprocessable()->assertJsonValidationErrors('reason');
        $this->reject($this->approver(), $id, str_repeat('أ', 501))
            ->assertUnprocessable()->assertJsonValidationErrors('reason');
        $this->assertSame('pending', EmployeeWithdrawalRequest::query()->findOrFail($id)->status->value);
    }

    public function test_what_was_decided_is_not_decided_again(): void
    {
        // Arrange
        $refusedId = $this->openRequest($this->employeeWith('1000'), '400');
        $paidId = $this->openRequest($this->employeeWith('1000'), '400');
        $this->reject($this->approver(), $refusedId)->assertOk();
        $this->approve($this->approver(), $paidId)->assertOk();

        // Act & Assert
        $this->approve($this->approver(), $refusedId)->assertConflict();
        $this->reject($this->approver(), $refusedId)->assertConflict();
        $this->reject($this->approver(), $paidId)->assertConflict();
    }

    // ─────────────────────────────────────────────────────────────────────────────────────

    private function assertStillOpen(User $employee, int $requestId, string $available): void
    {
        $this->assertSame('pending', EmployeeWithdrawalRequest::query()->findOrFail($requestId)->status->value);
        $this->read($this->headersFor($employee), 'my-wallet')->assertJsonPath('data.available', $available);
    }

    /**
     * What the ledger row says, without what belongs to one wallet or one moment of writing.
     *
     * @return array<string, mixed>
     */
    private function entryShape(int $entryId): array
    {
        return collect(EmployeeWalletEntry::query()->findOrFail($entryId)->getAttributes())
            ->except(['id', 'user_id', 'notes', 'client_token'])
            ->all();
    }

    /**
     * @return list<array<string, mixed>>
     */
    private function movementShapes(int $entryId): array
    {
        return TreasuryMovement::query()
            ->where('source_type', (new EmployeeWalletEntry)->getMorphClass())
            ->where('source_id', $entryId)
            ->orderBy('id')
            ->get()
            ->map(fn (TreasuryMovement $m): array => collect($m->getAttributes())
                ->except(['id', 'uuid', 'source_id', 'notes', 'reference'])
                ->all())
            ->all();
    }
}
