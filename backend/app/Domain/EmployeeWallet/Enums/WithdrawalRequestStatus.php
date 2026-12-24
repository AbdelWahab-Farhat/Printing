<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Enums;

/** Where a withdrawal request stands. Everything after `pending` is final. */
enum WithdrawalRequestStatus: string
{
    case Pending = 'pending';
    case Approved = 'approved';
    case Rejected = 'rejected';
    case Cancelled = 'cancelled';

    public function label(): string
    {
        return match ($this) {
            self::Pending => 'قيد المراجعة',
            self::Approved => 'تم الصرف',
            self::Rejected => 'مرفوض',
            self::Cancelled => 'ملغى',
        };
    }
}
