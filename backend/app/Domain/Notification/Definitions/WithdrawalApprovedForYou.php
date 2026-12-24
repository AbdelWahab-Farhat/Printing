<?php

declare(strict_types=1);

namespace App\Domain\Notification\Definitions;

use App\Domain\Notification\Audience\NotificationAudience;
use App\Domain\Notification\Contracts\NotificationDefinition;
use App\Domain\Notification\DTOs\RenderedNotification;

/**
 * Your withdrawal request was paid — for the one who asked.
 *
 * Sent instead of {@see EmployeeWalletMovedForYou}, not beside it: one payment, one notification.
 * No amount, for the reason that one gives.
 */
final readonly class WithdrawalApprovedForYou implements NotificationDefinition
{
    /**
     * @param  array<string, mixed>  $payload
     */
    public function audience(array $payload): NotificationAudience
    {
        return NotificationAudience::user((int) ($payload['employee_id'] ?? 0));
    }

    /**
     * @param  array<string, mixed>  $payload
     */
    public function render(array $payload): RenderedNotification
    {
        return new RenderedNotification(
            title: 'تم صرف طلب السحب',
            body: 'اضغط لعرض محفظتك',
            route: '/my-wallet',
        );
    }

    /** An administrator who paid their own request does not need telling. */
    public function notifiesCauser(): bool
    {
        return false;
    }
}
