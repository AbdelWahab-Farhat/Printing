<?php

declare(strict_types=1);

namespace Tests\Feature\Treasury;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Models\ExpenseCategory;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Treasury\Models\TreasuryMovement;
use App\Domain\Treasury\Models\TreasuryOperation;
use App\Domain\Treasury\TreasuryService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * «الذمم المالية» — one account per party, running both ways: above zero they owe us («لنا»),
 * below zero we owe them («علينا»). TREASURY-DESIGN §٢٦. Arrange - Act - Assert throughout.
 */
class ReceivableAccountTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    /**
     * @param  list<PermissionName>  $without
     * @return array<string, string>
     */
    private function manager(array $without = []): array
    {
        $grants = array_filter(
            [
                PermissionName::ViewTreasury,
                PermissionName::RecordTreasuryOperations,
                PermissionName::AdjustTreasuryBalances,
                PermissionName::ReverseTreasuryOperations,
                PermissionName::ManageTreasury,
                PermissionName::ManageReceivables,
            ],
            fn (PermissionName $p) => ! in_array($p, $without, true),
        );

        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, array_values($grants)));

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /**
     * @param  array<string, string>  $headers
     */
    private function party(array $headers, string $name = 'بريمولا'): TreasuryAccount
    {
        $id = $this->postJson('/api/v1/treasury/accounts', ['name' => $name, 'kind' => 'payable'], $headers)
            ->assertCreated()
            ->json('data.id');

        return TreasuryAccount::query()->findOrFail($id);
    }

    private function defaultOf(AccountKind $kind): TreasuryAccount
    {
        return TreasuryAccount::query()->where('kind', $kind->value)->where('is_default', true)->firstOrFail();
    }

    private function balance(TreasuryAccount $account): string
    {
        return app(TreasuryService::class)->balanceOf($account);
    }

    /**
     * @param  array<string, string>  $headers
     * @param  array<string, mixed>  $body
     */
    private function operation(array $headers, array $body): TestResponse
    {
        return $this->postJson('/api/v1/treasury/operations', $body, $headers);
    }

    /**
     * Money into an account by a deposit — the line a correction points at.
     *
     * @param  array<string, string>  $headers
     */
    private function deposit(array $headers, TreasuryAccount $account, string $amount): TreasuryMovement
    {
        $id = $this->operation($headers, [
            'type' => 'deposit', 'to_account_id' => $account->id, 'amount' => $amount, 'notes' => 'إيداع',
        ])->assertCreated()->json('data.id');

        return TreasuryMovement::query()->where('operation_id', $id)->firstOrFail();
    }

    /**
     * @param  array<string, string>  $headers
     */
    private function liquidity(array $headers): string
    {
        return (string) $this->getJson('/api/v1/treasury/accounts', $headers)->assertOk()->json('data.summary.liquidity');
    }

    private function category(string $code): ExpenseCategory
    {
        return ExpenseCategory::query()->where('code', $code)->firstOrFail();
    }

    public function test_the_acceptance_scenario_runs_from_a_correction_through_zero_and_back(): void
    {
        // Arrange — the bank holds 20,000, one of which is a 630 deposit paid to Primula
        $headers = $this->manager();
        $primula = $this->party($headers);
        $bank = $this->defaultOf(AccountKind::Bank);
        $cash = $this->defaultOf(AccountKind::Cash);
        $this->deposit($headers, $bank, '19370');
        $this->deposit($headers, $cash, '10000');
        $wrongDeposit = $this->deposit($headers, $bank, '630');
        $income = $this->category('other_income');

        // Act + Assert — each step against the figures the spec names

        // 1. The 630 correction: Primula owes us 630, the bank is 630 lighter.
        $liquidity = $this->liquidity($headers);
        $this->operation($headers, [
            'type' => 'reclassification', 'from_account_id' => $bank->id, 'to_account_id' => $primula->id,
            'amount' => '630', 'corrects_movement_id' => $wrongDeposit->id, 'notes' => 'عربون زبون لدى بريمولا',
        ])->assertCreated()->assertJsonPath('data.corrects_movement_id', $wrongDeposit->id);
        $this->assertSame('630.00', $this->balance($primula));
        $this->assertSame('19370.00', $this->balance($bank));
        $this->assertSame(bcsub($liquidity, '630', 2), $this->liquidity($headers));

        // 2. Receive 5,000 from them: we owe 4,370, liquidity up 5,000.
        $liquidity = $this->liquidity($headers);
        $this->operation($headers, [
            'type' => 'receivable_receipt', 'from_account_id' => $primula->id, 'to_account_id' => $cash->id,
            'amount' => '5000', 'notes' => 'اقتراض',
        ])->assertCreated();
        $this->assertSame('-4370.00', $this->balance($primula));
        $this->assertSame(bcadd($liquidity, '5000', 2), $this->liquidity($headers));

        // 3. Transfer 2,000 to them: we owe 2,370, liquidity down 2,000.
        $liquidity = $this->liquidity($headers);
        $this->operation($headers, [
            'type' => 'receivable_payment', 'from_account_id' => $cash->id, 'to_account_id' => $primula->id,
            'amount' => '2000', 'notes' => 'تسديد',
        ])->assertCreated();
        $this->assertSame('-2370.00', $this->balance($primula));
        $this->assertSame(bcsub($liquidity, '2000', 2), $this->liquidity($headers));

        // 4. Record 1,000 owed to us: we owe 1,370, liquidity unchanged.
        $liquidity = $this->liquidity($headers);
        $this->operation($headers, [
            'type' => 'receivable_charge', 'to_account_id' => $primula->id, 'category_id' => $income->id,
            'amount' => '1000', 'notes' => 'تعويض تلف',
        ])->assertCreated();
        $this->assertSame('-1370.00', $this->balance($primula));
        $this->assertSame($liquidity, $this->liquidity($headers));

        // 5. Transfer 3,000 to them: past zero, they owe us 1,630.
        $liquidity = $this->liquidity($headers);
        $this->operation($headers, [
            'type' => 'receivable_payment', 'from_account_id' => $cash->id, 'to_account_id' => $primula->id,
            'amount' => '3000', 'notes' => 'تحويل',
        ])->assertCreated();
        $this->assertSame('1630.00', $this->balance($primula));
        $this->assertSame(bcsub($liquidity, '3000', 2), $this->liquidity($headers));

        // 6. Receive 1,630: the receivable is settled at zero.
        $liquidity = $this->liquidity($headers);
        $this->operation($headers, [
            'type' => 'receivable_receipt', 'from_account_id' => $primula->id, 'to_account_id' => $cash->id,
            'amount' => '1630', 'notes' => 'استرداد',
        ])->assertCreated();
        $this->assertSame('0.00', $this->balance($primula));
        $this->assertSame(bcadd($liquidity, '1630', 2), $this->liquidity($headers));
    }

    public function test_a_debt_we_owe_from_zero_is_an_expense_on_credit_and_moves_no_money(): void
    {
        // Arrange
        $headers = $this->manager();
        $landlord = $this->party($headers, 'المؤجر');
        $rent = ExpenseCategory::query()->where('name', 'إيجار')->firstOrFail();
        $liquidity = $this->liquidity($headers);

        // Act
        $response = $this->operation($headers, [
            'type' => 'receivable_credit', 'from_account_id' => $landlord->id, 'category_id' => $rent->id,
            'amount' => '2500', 'notes' => 'إيجار نوفمبر',
        ]);

        // Assert — we owe 2,500, liquidity is the same, and «المصاريف» counts it
        $response->assertCreated();
        $this->assertSame('-2500.00', $this->balance($landlord));
        $this->assertSame($liquidity, $this->liquidity($headers));
        $this->getJson('/api/v1/treasury/expenses?from=2000-01-01', $headers)
            ->assertOk()
            ->assertJsonPath('meta.expenses_total', '2500.00');
    }

    public function test_a_debt_can_move_from_one_party_to_another(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $partner = $this->party($headers, 'مطبعة الشريك');

        // Act — the partner takes over 800 of what Primula owes us
        $response = $this->operation($headers, [
            'type' => 'receivable_charge', 'from_account_id' => $partner->id, 'to_account_id' => $primula->id,
            'amount' => '800', 'notes' => 'حوالة دين',
        ]);

        // Assert
        $response->assertCreated();
        $this->assertSame('800.00', $this->balance($primula));
        $this->assertSame('-800.00', $this->balance($partner));
    }

    public function test_the_counter_entry_must_match_the_direction(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $rent = ExpenseCategory::query()->where('name', 'إيجار')->firstOrFail();
        $income = $this->category('other_income');

        // Act
        $chargeOnExpense = $this->operation($headers, [
            'type' => 'receivable_charge', 'to_account_id' => $primula->id, 'category_id' => $rent->id,
            'amount' => '10', 'notes' => 'x',
        ]);
        $creditOnIncome = $this->operation($headers, [
            'type' => 'receivable_credit', 'from_account_id' => $primula->id, 'category_id' => $income->id,
            'amount' => '10', 'notes' => 'x',
        ]);
        $noCounter = $this->operation($headers, [
            'type' => 'receivable_charge', 'to_account_id' => $primula->id, 'amount' => '10', 'notes' => 'x',
        ]);
        $expenseOnIncome = $this->operation($headers, [
            'type' => 'expense', 'from_account_id' => $this->defaultOf(AccountKind::Cash)->id,
            'category_id' => $income->id, 'amount' => '10',
        ]);

        // Assert
        $chargeOnExpense->assertUnprocessable()->assertJsonValidationErrors('category_id');
        $creditOnIncome->assertUnprocessable()->assertJsonValidationErrors('category_id');
        $noCounter->assertUnprocessable()->assertJsonValidationErrors('category_id');
        $expenseOnIncome->assertUnprocessable()->assertJsonValidationErrors('category_id');
        $this->assertSame('0.00', $this->balance($primula));
    }

    public function test_every_receivable_operation_needs_a_reason(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $cash = $this->defaultOf(AccountKind::Cash);

        // Act
        $response = $this->operation($headers, [
            'type' => 'receivable_receipt', 'from_account_id' => $primula->id, 'to_account_id' => $cash->id, 'amount' => '50',
        ]);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('notes');
        $this->assertSame('0.00', $this->balance($primula));
    }

    public function test_money_cannot_leave_an_account_that_does_not_hold_it(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $cash = $this->defaultOf(AccountKind::Cash);
        $this->deposit($headers, $cash, '100');

        // Act
        $response = $this->operation($headers, [
            'type' => 'receivable_payment', 'from_account_id' => $cash->id, 'to_account_id' => $primula->id,
            'amount' => '150', 'notes' => 'تحويل',
        ]);

        // Assert
        $response->assertUnprocessable();
        $this->assertSame('0.00', $this->balance($primula));
        $this->assertSame('100.00', $this->balance($cash));
    }

    public function test_a_movement_is_corrected_once_and_only_off_its_own_account(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $bank = $this->defaultOf(AccountKind::Bank);
        $cash = $this->defaultOf(AccountKind::Cash);
        $wrongDeposit = $this->deposit($headers, $bank, '630');
        $this->deposit($headers, $cash, '1000');
        $correction = fn (TreasuryAccount $from, string $amount) => $this->operation($headers, [
            'type' => 'reclassification', 'from_account_id' => $from->id, 'to_account_id' => $primula->id,
            'amount' => $amount, 'corrects_movement_id' => $wrongDeposit->id, 'notes' => 'عربون لدى بريمولا',
        ]);

        // Act
        $offAnotherAccount = $correction($cash, '630');
        $moreThanTheLine = $correction($bank, '700');
        $first = $correction($bank, '630');
        $second = $correction($bank, '630');

        // Assert
        $offAnotherAccount->assertUnprocessable()->assertJsonValidationErrors('corrects_movement_id');
        $moreThanTheLine->assertUnprocessable()->assertJsonValidationErrors('amount');
        $first->assertCreated();
        $second->assertUnprocessable()->assertJsonValidationErrors('corrects_movement_id');
        $this->assertSame('630.00', $this->balance($primula));
        $this->assertSame('0.00', $this->balance($bank));
    }

    public function test_a_reversed_correction_can_be_made_again(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $bank = $this->defaultOf(AccountKind::Bank);
        $wrongDeposit = $this->deposit($headers, $bank, '630');
        $body = [
            'type' => 'reclassification', 'from_account_id' => $bank->id, 'to_account_id' => $primula->id,
            'amount' => '630', 'corrects_movement_id' => $wrongDeposit->id, 'notes' => 'عربون لدى بريمولا',
        ];
        $first = $this->operation($headers, $body)->assertCreated()->json('data.id');
        $this->postJson("/api/v1/treasury/operations/{$first}/reverse", ['reason' => 'خطأ في المبلغ'], $headers)
            ->assertCreated();

        // Act
        $again = $this->operation($headers, $body);

        // Assert
        $again->assertCreated();
        $this->assertSame('630.00', $this->balance($primula));
    }

    public function test_the_same_request_sent_twice_is_written_once(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $cash = $this->defaultOf(AccountKind::Cash);
        $body = [
            'type' => 'receivable_receipt', 'from_account_id' => $primula->id, 'to_account_id' => $cash->id,
            'amount' => '500', 'notes' => 'اقتراض', 'client_token' => '0b5f1c1e-4e0a-4c1e-9d55-2b7f3b1a9c11',
        ];

        // Act
        $first = $this->operation($headers, $body);
        $second = $this->operation($headers, $body);

        // Assert
        $first->assertCreated();
        $second->assertOk()->assertJsonPath('data.id', $first->json('data.id'));
        $this->assertSame('-500.00', $this->balance($primula));
        $this->assertSame('500.00', $this->balance($cash));
    }

    public function test_when_one_side_fails_neither_side_is_written(): void
    {
        // Arrange — the database refuses any movement on Primula's receivable
        $headers = $this->manager();
        $primula = $this->party($headers);
        $cash = $this->defaultOf(AccountKind::Cash);
        $this->deposit($headers, $cash, '1000');
        DB::unprepared("CREATE FUNCTION refuse_receivable_movement() RETURNS trigger AS \$\$
            BEGIN IF NEW.account_id = {$primula->id} THEN RAISE EXCEPTION 'refused'; END IF; RETURN NEW; END;
            \$\$ LANGUAGE plpgsql;
            CREATE TRIGGER refuse_receivable_movement BEFORE INSERT ON treasury_movements
            FOR EACH ROW EXECUTE FUNCTION refuse_receivable_movement();");
        $operations = TreasuryOperation::query()->count();

        // Act
        $response = $this->operation($headers, [
            'type' => 'receivable_payment', 'from_account_id' => $cash->id, 'to_account_id' => $primula->id,
            'amount' => '400', 'notes' => 'تحويل',
        ]);

        // Assert
        $response->assertServerError();
        $this->assertSame($operations, TreasuryOperation::query()->count());
        $this->assertSame('1000.00', $this->balance($cash));
        $this->assertSame('0.00', $this->balance($primula));
    }

    public function test_without_the_receivables_grant_nothing_touches_a_receivable(): void
    {
        // Arrange
        $owner = $this->manager();
        $primula = $this->party($owner);
        $cash = $this->defaultOf(AccountKind::Cash);
        $this->deposit($owner, $cash, '1000');
        $clerk = $this->manager(without: [PermissionName::ManageReceivables]);

        // Act
        $receipt = $this->operation($clerk, [
            'type' => 'receivable_receipt', 'from_account_id' => $primula->id, 'to_account_id' => $cash->id,
            'amount' => '100', 'notes' => 'اقتراض',
        ]);
        $oldTransfer = $this->operation($clerk, [
            'type' => 'transfer', 'from_account_id' => $cash->id, 'to_account_id' => $primula->id, 'amount' => '100',
        ]);
        $plainTransfer = $this->operation($clerk, [
            'type' => 'transfer', 'from_account_id' => $cash->id,
            'to_account_id' => $this->defaultOf(AccountKind::Bank)->id, 'amount' => '100',
        ]);

        // Assert
        $receipt->assertForbidden();
        $oldTransfer->assertForbidden();
        $plainTransfer->assertCreated();
        $this->assertSame('0.00', $this->balance($primula));
    }

    public function test_a_system_payable_takes_no_receivable_operation(): void
    {
        // Arrange
        $headers = $this->manager();
        $wallets = app(TreasuryService::class)->customerWalletsPayable();
        $cash = $this->defaultOf(AccountKind::Cash);
        $this->deposit($headers, $cash, '1000');

        // Act
        $response = $this->operation($headers, [
            'type' => 'receivable_payment', 'from_account_id' => $cash->id, 'to_account_id' => $wallets->id,
            'amount' => '100', 'notes' => 'تحويل',
        ]);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('to_account_id');
        $this->assertSame('0.00', $this->balance($wallets));
    }

    public function test_the_money_side_must_be_a_money_account_and_the_party_side_a_receivable(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $cash = $this->defaultOf(AccountKind::Cash);
        $bank = $this->defaultOf(AccountKind::Bank);
        $this->deposit($headers, $cash, '1000');

        // Act
        $cashToBank = $this->operation($headers, [
            'type' => 'receivable_payment', 'from_account_id' => $cash->id, 'to_account_id' => $bank->id,
            'amount' => '100', 'notes' => 'x',
        ]);
        $partyToParty = $this->operation($headers, [
            'type' => 'receivable_receipt', 'from_account_id' => $primula->id, 'to_account_id' => $this->party($headers, 'آخر')->id,
            'amount' => '100', 'notes' => 'x',
        ]);

        // Assert
        $cashToBank->assertUnprocessable()->assertJsonValidationErrors('to_account_id');
        $partyToParty->assertUnprocessable()->assertJsonValidationErrors('to_account_id');
    }

    public function test_the_statement_says_the_operation_the_balance_before_and_after_and_the_correction(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $bank = $this->defaultOf(AccountKind::Bank);
        $wrongDeposit = $this->deposit($headers, $bank, '630');
        $this->operation($headers, [
            'type' => 'reclassification', 'from_account_id' => $bank->id, 'to_account_id' => $primula->id,
            'amount' => '630', 'corrects_movement_id' => $wrongDeposit->id, 'notes' => 'عربون زبون لدى بريمولا',
        ])->assertCreated();

        // Act
        $statement = $this->getJson("/api/v1/treasury/accounts/{$primula->id}/movements", $headers);
        $bankStatement = $this->getJson("/api/v1/treasury/accounts/{$bank->id}/movements", $headers);

        // Assert
        $statement->assertOk()
            ->assertJsonPath('data.0.kind', 'reclassification')
            ->assertJsonPath('data.0.kind_label', 'تصحيح حركة مالية')
            ->assertJsonPath('data.0.balance_before', '0.00')
            ->assertJsonPath('data.0.balance_after', '630.00')
            ->assertJsonPath('data.0.counterpart_account.id', $bank->id)
            ->assertJsonPath('data.0.notes', 'عربون زبون لدى بريمولا')
            ->assertJsonPath('data.0.corrects_movement_id', $wrongDeposit->id);
        $bankStatement->assertOk()
            ->assertJsonPath('data.1.id', $wrongDeposit->id)
            ->assertJsonPath('data.1.is_corrected', true);
    }

    public function test_a_receivable_says_so_and_the_categories_list_keeps_income_apart(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);

        // Act
        $account = $this->getJson("/api/v1/treasury/accounts/{$primula->id}", $headers);
        $expenses = $this->getJson('/api/v1/treasury/expense-categories', $headers);
        $income = $this->getJson('/api/v1/treasury/expense-categories?kind=income', $headers);

        // Assert
        $account->assertOk()
            ->assertJsonPath('data.account.kind_label', 'ذمة مالية')
            ->assertJsonPath('data.account.is_receivable', true);
        $this->assertNotContains('other_income', array_column($expenses->json('data'), 'code'));
        $this->assertSame(['other_income'], array_column($income->json('data'), 'code'));
    }

    public function test_without_the_receivables_grant_a_receivable_operation_is_not_undone(): void
    {
        // Arrange — the owner records a receipt and an older transfer into Primula's receivable
        $owner = $this->manager();
        $primula = $this->party($owner);
        $cash = $this->defaultOf(AccountKind::Cash);
        $bank = $this->defaultOf(AccountKind::Bank);
        $this->deposit($owner, $cash, '1000');
        $receipt = $this->operation($owner, [
            'type' => 'receivable_receipt', 'from_account_id' => $primula->id, 'to_account_id' => $cash->id,
            'amount' => '500', 'notes' => 'اقتراض',
        ])->assertCreated()->json('data.id');
        $oldTransfer = $this->operation($owner, [
            'type' => 'transfer', 'from_account_id' => $cash->id, 'to_account_id' => $primula->id, 'amount' => '100',
        ])->assertCreated()->json('data.id');
        $plainTransfer = $this->operation($owner, [
            'type' => 'transfer', 'from_account_id' => $cash->id, 'to_account_id' => $bank->id, 'amount' => '100',
        ])->assertCreated()->json('data.id');
        $clerk = $this->manager(without: [PermissionName::ManageReceivables]);

        // Act
        $statement = $this->getJson("/api/v1/treasury/accounts/{$primula->id}/movements", $clerk);
        $undoReceipt = $this->postJson("/api/v1/treasury/operations/{$receipt}/reverse", ['reason' => 'خطأ'], $clerk);
        $undoOldTransfer = $this->postJson("/api/v1/treasury/operations/{$oldTransfer}/reverse", ['reason' => 'خطأ'], $clerk);
        $undoPlainTransfer = $this->postJson("/api/v1/treasury/operations/{$plainTransfer}/reverse", ['reason' => 'خطأ'], $clerk);

        // Assert — the app is told not to offer it, and the server refuses it
        $statement->assertOk();
        $this->assertSame([false, false], array_column($statement->json('data'), 'is_reversible'));
        $undoReceipt->assertForbidden();
        $undoOldTransfer->assertForbidden();
        $undoPlainTransfer->assertCreated();
        $this->assertSame('-400.00', $this->balance($primula));
    }

    public function test_with_the_receivables_grant_a_receivable_operation_is_undone(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $cash = $this->defaultOf(AccountKind::Cash);
        $receipt = $this->operation($headers, [
            'type' => 'receivable_receipt', 'from_account_id' => $primula->id, 'to_account_id' => $cash->id,
            'amount' => '500', 'notes' => 'اقتراض',
        ])->assertCreated()->json('data.id');

        // Act
        $statement = $this->getJson("/api/v1/treasury/accounts/{$primula->id}/movements", $headers);
        $undo = $this->postJson("/api/v1/treasury/operations/{$receipt}/reverse", ['reason' => 'خطأ'], $headers);

        // Assert
        $statement->assertOk()->assertJsonPath('data.0.is_reversible', true);
        $undo->assertCreated();
        $this->assertSame('0.00', $this->balance($primula));
    }

    public function test_the_statement_names_the_corrected_line_and_the_party_its_money_went_to(): void
    {
        // Arrange
        $headers = $this->manager();
        $primula = $this->party($headers);
        $bank = $this->defaultOf(AccountKind::Bank);
        $wrongDeposit = $this->deposit($headers, $bank, '630');
        $this->operation($headers, [
            'type' => 'reclassification', 'from_account_id' => $bank->id, 'to_account_id' => $primula->id,
            'amount' => '630', 'corrects_movement_id' => $wrongDeposit->id, 'notes' => 'عربون زبون لدى بريمولا',
        ])->assertCreated();

        // Act
        $statement = $this->getJson("/api/v1/treasury/accounts/{$primula->id}/movements", $headers);
        $bankStatement = $this->getJson("/api/v1/treasury/accounts/{$bank->id}/movements", $headers);

        // Assert
        $statement->assertOk()
            ->assertJsonPath('data.0.corrects_movement.id', $wrongDeposit->id)
            ->assertJsonPath('data.0.corrects_movement.amount', '630.00')
            ->assertJsonPath('data.0.corrects_movement.account_name', $bank->name)
            ->assertJsonPath('data.0.corrects_movement.occurred_at', $wrongDeposit->occurred_at->toIso8601String());
        $bankStatement->assertOk()
            ->assertJsonPath('data.1.id', $wrongDeposit->id)
            ->assertJsonPath('data.1.corrected_by.party_name', 'بريمولا')
            ->assertJsonPath('data.0.corrected_by', null);
    }

    public function test_a_receivable_opens_owed_to_us_or_owed_by_us(): void
    {
        // Arrange
        $headers = $this->manager();
        $hope = $this->party($headers, 'محل الأمل');
        $lender = $this->party($headers, 'قرض المالك');

        // Act
        $owedToUs = $this->operation($headers, [
            'type' => 'opening', 'to_account_id' => $hope->id, 'amount' => '1500', 'balance_side' => 'owed_to_us',
        ]);
        $weOwe = $this->operation($headers, [
            'type' => 'opening', 'to_account_id' => $lender->id, 'amount' => '1500',
        ]);

        // Assert
        $owedToUs->assertCreated();
        $weOwe->assertCreated();
        $this->assertSame('1500.00', $this->balance($hope));
        $this->assertSame('-1500.00', $this->balance($lender));
    }

    public function test_a_receivable_is_counted_owed_to_us_or_owed_by_us(): void
    {
        // Arrange — we owe Primula 500
        $headers = $this->manager();
        $primula = $this->party($headers);
        $cash = $this->defaultOf(AccountKind::Cash);
        $this->operation($headers, [
            'type' => 'receivable_receipt', 'from_account_id' => $primula->id, 'to_account_id' => $cash->id,
            'amount' => '500', 'notes' => 'اقتراض',
        ])->assertCreated();

        // Act + Assert — counted at 200 owed to us, then at 300 owed by us
        $this->operation($headers, [
            'type' => 'adjustment', 'to_account_id' => $primula->id, 'counted_balance' => '200',
            'balance_side' => 'owed_to_us', 'notes' => 'مطابقة كشف بريمولا',
        ])->assertCreated();
        $this->assertSame('200.00', $this->balance($primula));

        $this->operation($headers, [
            'type' => 'adjustment', 'to_account_id' => $primula->id, 'counted_balance' => '300',
            'balance_side' => 'we_owe', 'notes' => 'مطابقة كشف بريمولا',
        ])->assertCreated();
        $this->assertSame('-300.00', $this->balance($primula));
    }

    public function test_an_unknown_balance_side_is_refused(): void
    {
        // Arrange
        $headers = $this->manager();
        $hope = $this->party($headers, 'محل الأمل');

        // Act
        $response = $this->operation($headers, [
            'type' => 'opening', 'to_account_id' => $hope->id, 'amount' => '1500', 'balance_side' => 'sideways',
        ]);

        // Assert
        $response->assertUnprocessable()->assertJsonValidationErrors('balance_side');
        $this->assertSame('0.00', $this->balance($hope));
    }
}
