<?php

declare(strict_types=1);

namespace Tests\Feature\EmployeeWallet;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Notification\Enums\NotificationType;
use App\Domain\Notification\Models\Notification;
use Illuminate\Support\Collection;

/**
 * Who hears about a withdrawal request, and what a locked screen shows. Arrange - Act - Assert.
 */
class WithdrawalNotificationTest extends EmployeeWalletTestCase
{
    public function test_a_new_request_reaches_whoever_can_decide_it(): void
    {
        // Arrange — the employee holds the permission too, and still does not hear of their own.
        $employee = $this->employeeWith('1000');
        $approver = User::factory()->create();
        $approver->givePermissionTo(PermissionName::ApproveEmployeeWithdrawals->value);
        $admin = $this->admin();
        $reader = User::factory()->create();
        $reader->givePermissionTo(PermissionName::ViewEmployeeWallets->value);
        $headers = $this->headersFor($employee, [PermissionName::ApproveEmployeeWithdrawals]);
        $this->forgetNotifications();

        // Act
        $this->askFor($headers, '400', ['client_token' => 'tap'])->assertCreated();
        $this->askFor($headers, '400', ['client_token' => 'tap'])->assertOk();

        // Assert
        $notification = $this->sent()->sole();
        $this->assertSame(NotificationType::EmployeeWithdrawalRequested, $notification->type);
        $this->assertEqualsCanonicalizing(
            [$approver->id, $admin->id],
            $notification->recipients()->pluck('user_id')->all(),
        );
        $rendered = app($notification->type->definition())->render($notification->payload);
        $this->assertSame('/wallet-transactions?tab=withdrawals', $rendered->route);
        $this->assertStringContainsString((string) $employee->name, $rendered->title.$rendered->body);
    }

    public function test_paying_sends_one_notification_and_not_two(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');
        $headers = $this->approver();
        $this->forgetNotifications();

        // Act — the second is the same tap whose answer was lost.
        $this->approve($headers, $id, ['client_token' => 'pay'])->assertOk();
        $this->approve($headers, $id, ['client_token' => 'pay'])->assertOk();

        // Assert
        $notification = $this->sent()->sole();
        $this->assertSame(NotificationType::EmployeeWithdrawalApproved, $notification->type);
        $this->assertSame([$employee->id], $notification->recipients()->pluck('user_id')->all());
        $this->assertSame('/my-wallet', app($notification->type->definition())->render($notification->payload)->route);
    }

    public function test_refusing_tells_the_employee_without_the_reason(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');
        $this->forgetNotifications();

        // Act
        $this->reject($this->approver(), $id, 'عليك عهدة لم تُسلَّم')->assertOk();

        // Assert
        $notification = $this->sent()->sole();
        $this->assertSame(NotificationType::EmployeeWithdrawalRejected, $notification->type);
        $this->assertSame([$employee->id], $notification->recipients()->pluck('user_id')->all());
        $this->assertSame('/my-wallet', app($notification->type->definition())->render($notification->payload)->route);
        $this->assertStringNotContainsString('عهدة', $this->everythingSent());
    }

    public function test_taking_a_request_back_tells_nobody(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $id = $this->openRequest($employee, '400');
        $this->forgetNotifications();

        // Act
        $this->cancelRequest($this->headersFor($employee), $id)->assertOk();

        // Assert
        $this->assertCount(0, $this->sent());
    }

    public function test_no_notification_holds_an_amount_or_an_account(): void
    {
        // Arrange
        $employee = $this->employeeWith('1000');
        $headers = $this->headersFor($employee);
        User::factory()->create()->givePermissionTo(PermissionName::ApproveEmployeeWithdrawals->value);
        $this->forgetNotifications();

        // Act
        $id = $this->askFor($headers, '437.25', [
            'method' => 'bank_transfer',
            'bank_name' => 'مصرف الجمهورية',
            'account_name' => 'سالم الفيتوري',
            'account_number' => 'LY83002048000020100120361',
        ])->assertCreated()->json('data.request.id');
        $this->reject($this->approver(), $id)->assertOk();
        $paid = $this->askFor($headers, '437.25')->assertCreated()->json('data.request.id');
        $this->approve($this->approver(), $paid)->assertOk();

        // Assert
        $this->assertCount(4, $this->sent());
        $everything = $this->everythingSent();

        foreach (['437', 'LY83', '0361', 'الجمهورية', 'الفيتوري'] as $private) {
            $this->assertStringNotContainsString($private, $everything);
        }
    }

    /** What was sent while the test was being arranged is not what it is about. */
    private function forgetNotifications(): void
    {
        $this->travel(1)->seconds();
        $this->since = (int) Notification::query()->max('id');
    }

    private int $since = 0;

    /**
     * @return Collection<int, Notification>
     */
    private function sent(): Collection
    {
        return Notification::query()->where('id', '>', $this->since)->get();
    }

    /** Payloads and texts alike: a payload reaches the phone too. */
    private function everythingSent(): string
    {
        return $this->sent()
            ->map(function (Notification $n): string {
                $rendered = app($n->type->definition())->render($n->payload);

                return json_encode($n->payload, JSON_UNESCAPED_UNICODE).$rendered->title.$rendered->body.$rendered->route;
            })
            ->implode("\n");
    }
}
