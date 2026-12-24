<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Exceptions;

use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Support\Exceptions\DomainException;

/**
 * Somebody got there first. 409 rather than 422: what was sent is sound, the request it was sent
 * about has moved on, and the screen has to read it again.
 */
final class WithdrawalRequestAlreadyDecided extends DomainException
{
    public static function make(WithdrawalRequestStatus $status): self
    {
        return new self(match ($status) {
            WithdrawalRequestStatus::Approved => 'صُرف هذا الطلب من قبل',
            WithdrawalRequestStatus::Rejected => 'رُفض هذا الطلب من قبل',
            WithdrawalRequestStatus::Cancelled => 'ألغى الموظف هذا الطلب',
            WithdrawalRequestStatus::Pending => 'تغيّر هذا الطلب — أعد تحميله',
        });
    }

    public function httpStatus(): int
    {
        return 409;
    }
}
