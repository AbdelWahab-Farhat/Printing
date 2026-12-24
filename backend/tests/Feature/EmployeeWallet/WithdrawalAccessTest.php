<?php

declare(strict_types=1);

namespace Tests\Feature\EmployeeWallet;

use App\Domain\Audit\Models\ActivityLog;
use App\Domain\EmployeeWallet\Models\EmployeeBankAccount;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use Illuminate\Support\Facades\DB;
use PHPUnit\Framework\Attributes\DataProvider;

/**
 * Who reads the queue, who decides, and who sees a whole account number. Arrange - Act - Assert.
 */
class WithdrawalAccessTest extends EmployeeWalletTestCase
{
    private const IBAN = 'LY83002048000020100120361';

    private const MASKED = 'LY83 •••• 0361';

    // ── Who decides ──────────────────────────────────────────────────────────────────────

    /**
     * @param  list<PermissionName>  $permissions
     */
    #[DataProvider('thoseWhoMayNotDecide')]
    public function test_only_the_new_permission_decides(array $permissions): void
    {
        // Arrange
        $id = $this->openRequest($this->employeeWith('1000'), '400');
        $headers = $this->auth($permissions);

        // Act & Assert
        $this->approve($headers, $id)->assertForbidden();
        $this->reject($headers, $id)->assertForbidden();
        $this->assertSame('pending', EmployeeWithdrawalRequest::query()->findOrFail($id)->status->value);
    }

    /**
     * @return array<string, array{list<PermissionName>}>
     */
    public static function thoseWhoMayNotDecide(): array
    {
        return [
            'nothing' => [[]],
            'who may read' => [[PermissionName::ViewEmployeeWallets]],
            'who withdraws directly' => [[PermissionName::WithdrawFromEmployeeWallets]],
            'every older wallet permission' => [[
                ...self::ALL_GRANTS,
                PermissionName::TakeEmployeeWalletsBelowZero,
            ]],
        ];
    }

    public function test_nobody_decides_their_own_request_but_an_administrator(): void
    {
        // Arrange
        $approver = $this->employeeWith('1000');
        $headers = $this->headersFor($approver, [PermissionName::ApproveEmployeeWithdrawals]);
        $own = $this->askFor($headers, '400')->json('data.request.id');
        $admin = $this->admin();
        $this->deposit($this->manager(), $admin, ['amount' => '1000'])->assertCreated();
        $adminHeaders = $this->headersFor($admin);
        $adminOwn = $this->askFor($adminHeaders, '400')->json('data.request.id');

        // Act & Assert
        $this->approve($headers, $own)->assertForbidden();
        $this->reject($headers, $own)->assertForbidden();
        $queue = $this->read($headers, "employee-withdrawal-requests?user_id={$approver->id}");
        $queue->assertJsonPath('data.0.can_decide', false);
        $this->approve($adminHeaders, $adminOwn)->assertOk();
        $this->assertSame('1000.00', $this->balance($approver));
    }

    // ── Who reads ────────────────────────────────────────────────────────────────────────

    public function test_the_queue_opens_for_those_who_decide_and_those_who_read_wallets(): void
    {
        $this->read($this->auth(), 'employee-withdrawal-requests')->assertForbidden();
        $this->read($this->auth([PermissionName::WithdrawFromEmployeeWallets]), 'employee-withdrawal-requests')
            ->assertForbidden();
        $this->read($this->auth([PermissionName::ViewEmployeeWallets]), 'employee-withdrawal-requests')->assertOk();
        $this->read($this->approver(), 'employee-withdrawal-requests')->assertOk();
        $this->read($this->headersFor($this->admin()), 'employee-withdrawal-requests')->assertOk();
    }

    public function test_the_whole_number_is_for_whoever_pays(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        EmployeeBankAccount::factory()->for($employee, 'employee')->create(['iban' => self::IBAN]);
        EmployeeWithdrawalRequest::factory()->for($employee, 'employee')->transfer(self::IBAN)->create();
        $view = PermissionName::ViewEmployeeWallets;

        // Act & Assert
        $this->read($this->auth([$view]), 'employee-withdrawal-requests')
            ->assertJsonPath('data.0.account_number', self::MASKED);
        $this->read($this->approver(), 'employee-withdrawal-requests')
            ->assertJsonPath('data.0.account_number', self::IBAN);

        foreach ([
            [[$view], self::MASKED],
            [[$view, PermissionName::DepositToEmployeeWallets], self::MASKED],
            [[$view, PermissionName::WithdrawFromEmployeeWallets], self::IBAN],
            [[$view, PermissionName::ApproveEmployeeWithdrawals], self::IBAN],
        ] as [$permissions, $number]) {
            $this->read($this->auth($permissions), "users/{$employee->id}/wallet")
                ->assertOk()
                ->assertJsonPath('data.bank_account.iban', $number)
                ->assertJsonPath('data.pending_request.account_number', $number);
        }

        $this->read($this->headersFor($employee), 'my-wallet')
            ->assertJsonPath('data.bank_account.iban', self::IBAN)
            ->assertJsonPath('data.pending_request.account_number', self::IBAN);
    }

    public function test_the_employee_is_not_told_who_decided(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');
        $this->reject($this->approver(), $id)->assertOk();

        // Act
        $mine = $this->read($this->headersFor($employee), 'my-wallet/withdrawal-requests');
        $theirs = $this->read($this->approver(), 'employee-withdrawal-requests');

        // Assert
        $this->assertArrayNotHasKey('decider', (array) $mine->json('data.0'));
        $this->assertNotNull($theirs->json('data.0.decider.name'));
    }

    public function test_an_employees_wallet_shows_what_is_reserved(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $this->openRequest($employee, '400');
        $reader = $this->auth([PermissionName::ViewEmployeeWallets, PermissionName::ApproveEmployeeWithdrawals]);

        // Act
        $response = $this->read($reader, "users/{$employee->id}/wallet");

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.balance', '1000.00')
            ->assertJsonPath('data.held', '400.00')
            ->assertJsonPath('data.available', '600.00')
            ->assertJsonPath('data.pending_request.can_decide', true)
            ->assertJsonPath('data.pending_request.can_cancel', false)
            ->assertJsonPath('data.bank_account', null);
    }

    public function test_a_direct_movement_answers_with_what_is_still_available(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $this->openRequest($employee, '400');

        // Act
        $response = $this->withdraw($this->manager(), $employee, ['amount' => '100']);

        // Assert
        $response->assertCreated()
            ->assertJsonPath('data.balance', '900.00')
            ->assertJsonPath('data.held', '400.00')
            ->assertJsonPath('data.available', '500.00');
    }

    // ── The queue ────────────────────────────────────────────────────────────────────────

    public function test_the_longest_waiting_is_first_and_the_rest_are_newest_first(): void
    {
        // Arrange
        $open = [$this->requestBy('أول'), $this->requestBy('ثانٍ')];
        $refused = [
            EmployeeWithdrawalRequest::factory()->rejected()->create()->id,
            EmployeeWithdrawalRequest::factory()->rejected()->create()->id,
        ];

        // Act
        $pending = $this->read($this->approver(), 'employee-withdrawal-requests?status=pending');
        $rejected = $this->read($this->approver(), 'employee-withdrawal-requests?status=rejected');

        // Assert
        $this->assertSame($open, array_column((array) $pending->json('data'), 'id'));
        $this->assertSame(array_reverse($refused), array_column((array) $rejected->json('data'), 'id'));
        $rejected->assertJsonPath('meta.pending_count', 2);
    }

    public function test_it_is_searched_by_the_employee(): void
    {
        // Arrange
        $employee = User::factory()->create(['name' => 'مروان الككلي', 'phone' => '0925551234']);
        $wanted = EmployeeWithdrawalRequest::factory()->for($employee, 'employee')->create()->id;
        $this->requestBy('هدى');

        // Act & Assert
        foreach (['الككلي', '5551234', (string) $employee->employee_code] as $term) {
            $found = $this->read($this->approver(), 'employee-withdrawal-requests?q='.urlencode($term));
            $this->assertSame([$wanted], array_column((array) $found->json('data'), 'id'), $term);
        }

        $this->read($this->approver(), "employee-withdrawal-requests?user_id={$employee->id}")
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.employee.name', 'مروان الككلي');
    }

    public function test_a_long_queue_costs_no_more_queries_than_a_short_one(): void
    {
        // Arrange
        $this->freezeTime();
        $headers = $this->approver();
        EmployeeWithdrawalRequest::factory()->count(2)->rejected()->create();
        $count = function () use ($headers): int {
            DB::flushQueryLog();
            DB::enableQueryLog();
            $this->read($headers, 'employee-withdrawal-requests?per_page=50')->assertOk();
            DB::disableQueryLog();

            return count(DB::getQueryLog());
        };
        $count();

        // Act
        $short = $count();
        EmployeeWithdrawalRequest::factory()->count(18)->rejected()->create();
        $long = $count();

        // Assert
        $this->assertSame($short, $long);
    }

    // ── The trail ────────────────────────────────────────────────────────────────────────

    public function test_the_history_is_behind_its_own_permission_and_masks_the_number(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->askFor($this->headersFor($employee), '400', [
            'method' => 'bank_transfer',
            'bank_name' => 'مصرف الجمهورية',
            'account_name' => 'سالم الفيتوري',
            'account_number' => self::IBAN,
        ])->assertCreated()->json('data.request.id');
        $this->reject($this->approver(), $id)->assertOk();
        $path = "employee-withdrawal-requests/{$id}/logs";

        // Act
        $refused = $this->read($this->manager(), $path);
        $history = $this->read($this->auth([PermissionName::ViewActivityLogs]), $path);

        // Assert
        $refused->assertForbidden();
        $history->assertOk()->assertJsonCount(2, 'data');
        $this->assertStringNotContainsString(self::IBAN, (string) $history->getContent());
        $this->assertStringNotContainsString(
            self::IBAN,
            (string) json_encode(ActivityLog::query()->get()->toArray(), JSON_UNESCAPED_UNICODE),
        );
    }

    private function requestBy(string $name): int
    {
        return (int) EmployeeWithdrawalRequest::factory()
            ->for(User::factory()->create(['name' => $name]), 'employee')
            ->create()->id;
    }
}
