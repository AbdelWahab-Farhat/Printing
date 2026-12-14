<?php

declare(strict_types=1);

namespace Tests\Feature\Treasury;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Models\ExpenseCategory;
use App\Domain\Treasury\Models\TreasuryAccount;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * «ترحيل حسابات الالتزام إلى ذمم مالية» — TREASURY-DESIGN §٢٦, acceptance test of §١٠.
 *
 * The liability accounts are taken back to the schema before the receivables migration, read,
 * and carried forward again: every id, date, movement and balance must come out as it went in,
 * and the sign must already say «علينا» for what we owe. Arrange - Act - Assert.
 */
class ReceivableMigrationTest extends TestCase
{
    use RefreshDatabase;

    private const MIGRATION = 'migrations/2026_12_02_100000_add_receivables_to_treasury.php';

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    public function test_liability_accounts_carry_over_with_their_ids_dates_movements_and_balances(): void
    {
        // Arrange — two liabilities with a history: a loan we owe, and one repaid past zero
        $headers = $this->manager();
        $cash = TreasuryAccount::query()->where('kind', AccountKind::Cash->value)->where('is_default', true)->firstOrFail();
        $rent = ExpenseCategory::query()->where('name', 'إيجار')->firstOrFail();
        $lender = $this->liability($headers, 'قرض المالك');
        $shop = $this->liability($headers, 'محل الأمل');

        $this->record($headers, ['type' => 'opening', 'to_account_id' => $lender->id, 'amount' => '2000']);
        $this->record($headers, ['type' => 'transfer', 'from_account_id' => $lender->id, 'to_account_id' => $cash->id, 'amount' => '3000']);
        $this->record($headers, ['type' => 'transfer', 'from_account_id' => $cash->id, 'to_account_id' => $lender->id, 'amount' => '1200']);
        $this->record($headers, [
            'type' => 'expense', 'from_account_id' => $shop->id, 'category_id' => $rent->id, 'amount' => '700',
        ]);
        $this->record($headers, ['type' => 'transfer', 'from_account_id' => $cash->id, 'to_account_id' => $shop->id, 'amount' => '900']);

        $migration = $this->migration();
        $migration->down();
        $before = $this->snapshot();

        // Act
        $migration->up();
        $after = $this->snapshot();

        // Assert — nothing moved, and the sign already reads «لنا» / «علينا»
        $this->assertSame($before, $after);
        $this->assertSame('-3800.00', $after['balances'][$lender->id]);
        $this->assertSame('200.00', $after['balances'][$shop->id]);
        $this->assertSame('-3600.00', $after['total']);
        $this->getJson("/api/v1/treasury/accounts/{$lender->id}", $headers)
            ->assertOk()
            ->assertJsonPath('data.account.kind_label', 'ذمة مالية')
            ->assertJsonPath('data.account.is_receivable', true);
    }

    /**
     * @return array{accounts: list<array<string, mixed>>, movements: list<array<string, mixed>>, balances: array<int, string>, total: string}
     */
    private function snapshot(): array
    {
        $accounts = DB::table('treasury_accounts')
            ->where('kind', AccountKind::Payable->value)
            ->orderBy('id')
            ->get(['id', 'name', 'kind', 'is_active', 'is_default', 'vendor_id', 'system_code', 'created_at', 'updated_at'])
            ->map(fn (object $row) => (array) $row)
            ->all();

        $ids = array_column($accounts, 'id');

        $movements = DB::table('treasury_movements')
            ->whereIn('account_id', $ids)
            ->orderBy('id')
            ->get(['id', 'account_id', 'operation_id', 'direction', 'kind', 'amount', 'occurred_at', 'created_at'])
            ->map(fn (object $row) => (array) $row)
            ->all();

        $balances = DB::table('treasury_movements')
            ->whereIn('account_id', $ids)
            ->groupBy('account_id')
            ->selectRaw("account_id, SUM(CASE WHEN direction = 'in' THEN amount ELSE -amount END)::numeric(14,2)::text AS balance")
            ->pluck('balance', 'account_id')
            ->map(fn ($balance) => (string) $balance)
            ->all();
        ksort($balances);

        $total = '0.00';

        foreach ($balances as $balance) {
            $total = bcadd($total, $balance, 2);
        }

        return ['accounts' => $accounts, 'movements' => $movements, 'balances' => $balances, 'total' => $total];
    }

    private function migration(): Migration
    {
        return require database_path(self::MIGRATION);
    }

    /**
     * @return array<string, string>
     */
    private function manager(): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo([
            PermissionName::ViewTreasury->value,
            PermissionName::RecordTreasuryOperations->value,
            PermissionName::ManageTreasury->value,
            PermissionName::ManageReceivables->value,
        ]);

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /**
     * @param  array<string, string>  $headers
     */
    private function liability(array $headers, string $name): TreasuryAccount
    {
        $id = $this->postJson('/api/v1/treasury/accounts', ['name' => $name, 'kind' => 'payable'], $headers)
            ->assertCreated()
            ->json('data.id');

        return TreasuryAccount::query()->findOrFail($id);
    }

    /**
     * @param  array<string, string>  $headers
     * @param  array<string, mixed>  $body
     */
    private function record(array $headers, array $body): void
    {
        $this->postJson('/api/v1/treasury/operations', $body, $headers)->assertCreated();
    }
}
