<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Models\ExpenseCategory;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Treasury\Models\TreasuryOperation;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * Net profit: gross profit less the running costs recorded in the treasury over the period.
 *
 * Only categories marked `counts_in_profit` come off. Courier fees are already in gross profit as
 * the delivery cost, an employee advance is a loan, and owner drawings and shipping & customs
 * are not running costs — so all four are out. Purchase-order costs and deal expenses carry no
 * category and are already inside the cost of the goods.
 *
 * Arrange - Act - Assert throughout.
 */
class ProfitAndLossExpensesTest extends TestCase
{
    use RefreshDatabase;

    /** @var array<string, string> */
    private array $headers;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }

        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, [
            PermissionName::ViewProfitAndLossReport,
            PermissionName::ViewTreasury,
            PermissionName::RecordTreasuryOperations,
            PermissionName::ReverseTreasuryOperations,
            PermissionName::ManageTreasury,
        ]));
        $this->headers = ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];

        $this->postJson('/api/v1/treasury/operations', [
            'type' => 'deposit',
            'to_account_id' => $this->cash()->id,
            'amount' => '100000',
            'occurred_at' => '2026-01-01',
        ], $this->headers)->assertCreated();

        // One delivered order in March: 350 revenue, 120 cost, so 230 gross profit.
        Order::factory()->status(OrderStatus::Delivered)->create([
            'items_total' => '350.00',
            'grand_total' => '350.00',
            'total_cogs' => '120.00',
            'delivered_at' => '2026-03-15 10:00:00',
        ]);
    }

    private function cash(): TreasuryAccount
    {
        return TreasuryAccount::query()
            ->where('kind', AccountKind::Cash->value)
            ->where('is_default', true)
            ->firstOrFail();
    }

    private function seeded(string $name): ExpenseCategory
    {
        return ExpenseCategory::query()->where('name', $name)->firstOrFail();
    }

    private function expense(ExpenseCategory $category, string $amount, string $on): TreasuryOperation
    {
        $response = $this->postJson('/api/v1/treasury/operations', [
            'type' => 'expense',
            'from_account_id' => $this->cash()->id,
            'amount' => $amount,
            'category_id' => $category->id,
            'occurred_at' => $on,
        ], $this->headers)->assertCreated();

        return TreasuryOperation::query()->findOrFail($response->json('data.id'));
    }

    private function march(): TestResponse
    {
        return $this->withHeaders($this->headers)
            ->getJson('/api/v1/reports/profit-loss?from=2026-03-01&to=2026-03-31');
    }

    public function test_running_costs_come_off_gross_profit_by_category_largest_first(): void
    {
        // Arrange
        $rent = ExpenseCategory::factory()->create(['name' => 'إيجار المحل']);
        $power = ExpenseCategory::factory()->create(['name' => 'كهرباء']);
        $this->expense($rent, '60', '2026-03-05');
        $this->expense($power, '25', '2026-03-10');
        $this->expense($rent, '15', '2026-03-20');

        // Act
        $response = $this->march();

        // Assert — 230 - 100 = 130, on 350 of revenue
        $response->assertOk();
        $this->assertSame('230.00', $response->json('data.gross_profit'));
        $this->assertSame('100.00', $response->json('data.operating_expenses.total'));
        $this->assertSame([
            ['category_id' => $rent->id, 'name' => 'إيجار المحل', 'amount' => '75.00'],
            ['category_id' => $power->id, 'name' => 'كهرباء', 'amount' => '25.00'],
        ], $response->json('data.operating_expenses.lines'));
        $this->assertSame('130.00', $response->json('data.net_profit'));
        $this->assertSame('37.1', $response->json('data.ratios.net_margin'));
    }

    public function test_owner_drawings_and_shipping_and_customs_are_not_running_costs(): void
    {
        // Arrange
        $this->expense($this->seeded('مسحوبات المالك'), '500', '2026-03-05');
        $this->expense($this->seeded('شحن وجمارك'), '80', '2026-03-06');

        // Act
        $response = $this->march();

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.operating_expenses.total', '0.00')
            ->assertJsonPath('data.operating_expenses.lines', [])
            ->assertJsonPath('data.net_profit', '230.00');
    }

    public function test_salaries_count(): void
    {
        // Arrange — the seeded «رواتب» row, found by its code
        $salaries = ExpenseCategory::query()->where('code', ExpenseCategory::SALARY)->firstOrFail();
        $this->expense($salaries, '200', '2026-03-28');

        // Act
        $response = $this->march();

        // Assert
        $response->assertOk()->assertJsonPath('data.net_profit', '30.00');
    }

    public function test_a_reversed_expense_and_one_outside_the_period_are_left_out(): void
    {
        // Arrange
        $rent = ExpenseCategory::factory()->create(['name' => 'إيجار المحل']);
        $mistake = $this->expense($rent, '90', '2026-03-05');
        $this->postJson("/api/v1/treasury/operations/{$mistake->id}/reverse", ['reason' => 'خطأ'], $this->headers)
            ->assertSuccessful();
        $this->expense($rent, '40', '2026-04-01');

        // Act
        $response = $this->march();

        // Assert
        $response->assertOk()->assertJsonPath('data.operating_expenses.total', '0.00');
    }

    public function test_the_previous_period_carries_its_own_expenses(): void
    {
        // Arrange — 30 of rent in February, nothing in February's orders
        $rent = ExpenseCategory::factory()->create(['name' => 'إيجار المحل']);
        $this->expense($rent, '30', '2026-02-10');

        // Act
        $response = $this->march();

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.previous.operating_expenses_total', '30.00')
            ->assertJsonPath('data.previous.net_profit', '-30.00')
            // From -30 to 230: up 260, which is 866.7% of 30.
            ->assertJsonPath('data.changes.net_profit', '866.7');
    }

    public function test_a_category_can_be_taken_out_of_net_profit_and_put_back(): void
    {
        // Arrange
        $gifts = ExpenseCategory::factory()->create(['name' => 'هدايا']);
        $this->expense($gifts, '50', '2026-03-05');

        // Act
        $this->putJson("/api/v1/treasury/expense-categories/{$gifts->id}", ['counts_in_profit' => false], $this->headers)
            ->assertOk()
            ->assertJsonPath('data.counts_in_profit', false);
        $without = $this->march()->json('data.net_profit');

        $this->putJson("/api/v1/treasury/expense-categories/{$gifts->id}", ['counts_in_profit' => true], $this->headers)
            ->assertOk();
        $with = $this->march()->json('data.net_profit');

        // Assert
        $this->assertSame('230.00', $without);
        $this->assertSame('180.00', $with);
    }

    public function test_courier_fees_cannot_be_put_into_net_profit(): void
    {
        // Arrange — they are already in gross profit as the delivery cost
        $fees = ExpenseCategory::query()->where('code', ExpenseCategory::CARRIER_FEE)->firstOrFail();

        // Act
        $response = $this->putJson(
            "/api/v1/treasury/expense-categories/{$fees->id}",
            ['counts_in_profit' => true],
            $this->headers,
        );

        // Assert — refused out loud, the way switching a system category off is
        $response->assertStatus(422)->assertJsonValidationErrors(['counts_in_profit']);
        $this->assertFalse((bool) $fees->fresh()->counts_in_profit);
    }
}
