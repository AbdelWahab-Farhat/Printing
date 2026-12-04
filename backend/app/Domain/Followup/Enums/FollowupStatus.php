<?php

declare(strict_types=1);

namespace App\Domain\Followup\Enums;

enum FollowupStatus: string
{
    /** On somebody's list. At most one per customer — a partial unique index says so. */
    case Open = 'open';

    /** Closed by an employee's outcome. */
    case Done = 'done';

    /** Closed by the system — see {@see FollowupCancelReason}. */
    case Cancelled = 'cancelled';

    public function label(): string
    {
        return match ($this) {
            self::Open => 'مفتوحة',
            self::Done => 'منجزة',
            self::Cancelled => 'ملغاة',
        };
    }
}
