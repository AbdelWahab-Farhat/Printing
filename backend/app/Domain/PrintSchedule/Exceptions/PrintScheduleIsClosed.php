<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * A closed schedule is history and takes no more writes.
 */
final class PrintScheduleIsClosed extends DomainException
{
    public static function make(): self
    {
        return new self('هذا الجدول مغلق ولا يمكن تعديله');
    }
}
