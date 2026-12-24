<?php

declare(strict_types=1);

namespace App\Domain\Notification\Definitions;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Notification\Audience\NotificationAudience;
use App\Domain\Notification\Contracts\GroupNotification;
use App\Domain\Notification\Contracts\NotificationDefinition;
use App\Domain\Notification\Definitions\Concerns\OneSwitch;
use App\Domain\Notification\DTOs\RenderedNotification;

/**
 * An employee asked for money from their wallet — for whoever can pay or refuse it.
 *
 * Only them, not everybody who reads the wallets: this is work that arrived, and somebody who
 * cannot do it is not woken for it. It names the employee and **no amount**: a push is read on a
 * locked screen.
 */
final readonly class WithdrawalRequestAwaitsYou implements GroupNotification, NotificationDefinition
{
    use OneSwitch;

    public function groupPermission(): PermissionName
    {
        return PermissionName::ApproveEmployeeWithdrawals;
    }

    /**
     * @param  array<string, mixed>  $payload
     */
    public function audience(array $payload): NotificationAudience
    {
        return NotificationAudience::permission($this->groupPermission());
    }

    /**
     * @param  array<string, mixed>  $payload
     */
    public function render(array $payload): RenderedNotification
    {
        $employee = (string) ($payload['employee_name'] ?? '');

        return new RenderedNotification(
            title: 'طلب سحب جديد من محفظة موظف',
            body: $employee !== '' ? "{$employee} بانتظار الموافقة" : 'بانتظار الموافقة',
            route: '/wallet-transactions?tab=withdrawals',
        );
    }

    /** Somebody who holds the permission and asks for their own money knows that they did. */
    public function notifiesCauser(): bool
    {
        return false;
    }
}
