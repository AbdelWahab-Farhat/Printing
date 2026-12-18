<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Enums;

/**
 * Where a print schedule is in its life. At most one is active at any time; the database
 * enforces it with a partial unique index.
 */
enum PrintScheduleStatus: string
{
    case Active = 'active';
    case Closed = 'closed';

    public function label(): string
    {
        return match ($this) {
            self::Active => 'نشط',
            self::Closed => 'مغلق',
        };
    }
}
