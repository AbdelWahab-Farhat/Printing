<?php

declare(strict_types=1);

namespace Tests\Feature\Treasury;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Treasury\Models\TreasurySetting;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * «ترتيب الحسابات» and «التفاصيل المالية» on the accounts page — TREASURY-DESIGN §٢٦.
 * Arrange - Act - Assert throughout.
 */
class AccountOrderAndSummaryTest extends TestCase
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
     * @param  list<PermissionName>  $grants
     * @return array<string, string>
     */
    private function headers(array $grants): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, $grants));

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /**
     * @return array<string, string>
     */
    private function owner(): array
    {
        return $this->headers([
            PermissionName::ViewTreasury,
            PermissionName::RecordTreasuryOperations,
            PermissionName::ManageTreasury,
            PermissionName::ManageReceivables,
        ]);
    }

    /**
     * @param  array<string, string>  $headers
     */
    private function account(array $headers, string $name, string $kind): int
    {
        return (int) $this->postJson('/api/v1/treasury/accounts', ['name' => $name, 'kind' => $kind], $headers)
            ->assertCreated()
            ->json('data.id');
    }

    /**
     * @param  array<string, string>  $headers
     * @return list<int>
     */
    private function cashOrder(array $headers): array
    {
        $accounts = $this->getJson('/api/v1/treasury/accounts', $headers)->assertOk()->json('data.accounts');

        return array_values(array_map(
            fn (array $a) => (int) $a['id'],
            array_filter($accounts, fn (array $a) => $a['kind'] === 'cash'),
        ));
    }

    private function defaultCash(): int
    {
        return (int) TreasuryAccount::query()->where('kind', 'cash')->where('is_default', true)->value('id');
    }

    public function test_a_new_account_goes_to_the_end_of_its_kind(): void
    {
        // Arrange
        $headers = $this->owner();

        // Act
        $first = $this->account($headers, 'ألف', 'cash');
        $second = $this->account($headers, 'باء', 'cash');

        // Assert
        $order = $this->cashOrder($headers);
        $this->assertSame($this->defaultCash(), $order[0]);
        $this->assertSame([$first, $second], array_slice($order, -2));
    }

    public function test_the_order_set_by_hand_is_kept_and_the_default_stays_first(): void
    {
        // Arrange
        $headers = $this->owner();
        $first = $this->account($headers, 'ألف', 'cash');
        $second = $this->account($headers, 'باء', 'cash');
        $others = array_values(array_diff($this->cashOrder($headers), [$first, $second, $this->defaultCash()]));

        // Act — the default sent last, and the two new boxes swapped
        $response = $this->putJson('/api/v1/treasury/account-order', [
            'account_ids' => [$second, $first, ...$others, $this->defaultCash()],
        ], $headers);

        // Assert
        $response->assertOk();
        $this->assertSame([$this->defaultCash(), $second, $first, ...$others], $this->cashOrder($headers));
    }

    public function test_only_a_manager_orders_the_accounts(): void
    {
        // Arrange
        $viewer = $this->headers([PermissionName::ViewTreasury]);

        // Act
        $response = $this->putJson('/api/v1/treasury/account-order', ['account_ids' => [$this->defaultCash()]], $viewer);

        // Assert
        $response->assertForbidden();
    }

    public function test_the_summary_keeps_owed_to_us_and_we_owe_apart_and_leaves_custody_out_of_liquidity(): void
    {
        // Arrange — 1,000 cash, 300 in Nawris, a party owing us 400 and another we owe 250
        $headers = $this->owner();
        $cash = TreasuryAccount::query()->where('kind', AccountKind::Cash->value)->where('is_default', true)->firstOrFail();
        $nawris = TreasuryAccount::query()->where('system_code', TreasuryAccount::NAWRIS)->firstOrFail();
        $primula = $this->account($headers, 'بريمولا', 'payable');
        $lender = $this->account($headers, 'قرض المالك', 'payable');
        $this->postJson('/api/v1/treasury/operations', ['type' => 'deposit', 'to_account_id' => $cash->id, 'amount' => '1400'], $headers)->assertCreated();
        $this->postJson('/api/v1/treasury/operations', ['type' => 'opening', 'to_account_id' => $nawris->id, 'amount' => '300'], $headers)->assertCreated();
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'receivable_payment', 'from_account_id' => $cash->id, 'to_account_id' => $primula,
            'amount' => '400', 'notes' => 'سلفة',
        ], $headers)->assertCreated();
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'receivable_charge', 'from_account_id' => $lender, 'to_account_id' => $primula,
            'amount' => '250', 'notes' => 'حوالة',
        ], $headers)->assertCreated();
        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'receivable_receipt', 'from_account_id' => $primula, 'to_account_id' => $cash->id,
            'amount' => '250', 'notes' => 'استرداد',
        ], $headers)->assertCreated();

        // Act
        $response = $this->getJson('/api/v1/treasury/accounts', $headers);

        // Assert — Primula +400, the lender −250, cash 1,250
        $response->assertOk()
            ->assertJsonPath('data.summary.liquidity', '1250.00')
            ->assertJsonPath('data.summary.custody', '300.00')
            ->assertJsonPath('data.summary.owed_to_us', '400.00')
            ->assertJsonPath('data.summary.we_owe', '250.00')
            ->assertJsonPath('data.summary.net', '1700.00');
    }

    public function test_dollars_count_in_liquidity_at_the_system_rate(): void
    {
        // Arrange
        $headers = $this->owner();
        TreasurySetting::current()->forceFill(['usd_rate' => '7'])->save();
        $dollars = (int) $this->postJson('/api/v1/treasury/accounts', ['name' => 'خزنة الدولار', 'kind' => 'cash', 'currency' => 'USD'], $headers)
            ->assertCreated()->json('data.id');
        $this->postJson('/api/v1/treasury/operations', ['type' => 'deposit', 'to_account_id' => $dollars, 'amount' => '100'], $headers)->assertCreated();

        // Act
        $response = $this->getJson('/api/v1/treasury/accounts', $headers);

        // Assert
        $response->assertOk()->assertJsonPath('data.summary.liquidity', '700.00');
    }
}
