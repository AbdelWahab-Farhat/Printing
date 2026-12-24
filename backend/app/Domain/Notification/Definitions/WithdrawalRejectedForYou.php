<?php

declare(strict_types=1);

namespace App\Domain\Notification\Definitions;

use App\Domain\Notification\Audience\NotificationAudience;
use App\Domain\Notification\Contracts\NotificationDefinition;
use App\Domain\Notification\DTOs\RenderedNotification;

/**
 * Your withdrawal request was refused — for the one who asked.
 *
 * The reason is not here: it may be personal, and this is read on a locked screen. It waits on the
 * request in «محفظتي».
 */
final readonly class WithdrawalRejectedForYou implements NotificationDefinition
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
            title: 'لم يُقبل طلب السحب',
            body: 'اضغط لقراءة السبب في محفظتك',
            route: '/my-wallet',
        );
    }

    public function notifiesCauser(): bool
    {
        return false;
    }
}
