<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * A printed order is a fixed point of the schedule: it is neither removed nor moved.
 */
final class PrintScheduleEntryIsCompleted extends DomainException
{
    public static function make(string $code): self
    {
        return new self("الطلبية {$code} مكتملة الطباعة — لا تُزال ولا يتغيّر ترتيبها");
    }
}
