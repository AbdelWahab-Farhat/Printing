<?php

declare(strict_types=1);

namespace App\Domain\Notification\Listeners;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\EmployeeWallet\Events\WithdrawalRequested;
use App\Domain\Notification\DTOs\PendingNotification;
use App\Domain\Notification\Enums\NotificationType;
use App\Domain\Notification\NotificationService;
use Illuminate\Contracts\Queue\ShouldQueue;

/**
 * Tells whoever can decide that an employee asked for money.
 *
 * Queued and after commit, like its neighbours: news of a transaction that rolled back cannot be
 * taken back.
 */
final class NotifyWhenWithdrawalRequested implements ShouldQueue
{
    public bool $afterCommit = true;

    public function __construct(private readonly NotificationService $notifications) {}

    public function handle(WithdrawalRequested $event): void
    {
        $this->notifications->publish(new PendingNotification(
            type: NotificationType::EmployeeWithdrawalRequested,
            payload: [
                'request_id' => $event->requestId,
                'employee_id' => $event->employeeId,
                'employee_name' => $event->employeeName,
            ],
            subjectType: AuditSubject::EmployeeWithdrawalRequest->value,
            subjectId: $event->requestId,
            causerId: $event->employeeId,
        ));
    }
}
