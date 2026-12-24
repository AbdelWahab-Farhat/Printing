<?php

declare(strict_types=1);

namespace App\Domain\Notification\Listeners;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\EmployeeWallet\Events\WithdrawalDecided;
use App\Domain\Notification\DTOs\PendingNotification;
use App\Domain\Notification\Enums\NotificationType;
use App\Domain\Notification\NotificationService;
use Illuminate\Contracts\Queue\ShouldQueue;

/** Tells an employee that their withdrawal request was paid, or refused. */
final class NotifyEmployeeWhenWithdrawalDecided implements ShouldQueue
{
    public bool $afterCommit = true;

    public function __construct(private readonly NotificationService $notifications) {}

    public function handle(WithdrawalDecided $event): void
    {
        $this->notifications->publish(new PendingNotification(
            type: $event->approved
                ? NotificationType::EmployeeWithdrawalApproved
                : NotificationType::EmployeeWithdrawalRejected,
            payload: [
                'request_id' => $event->requestId,
                'employee_id' => $event->employeeId,
            ],
            subjectType: AuditSubject::EmployeeWithdrawalRequest->value,
            subjectId: $event->requestId,
            causerId: $event->actorId,
        ));
    }
}
