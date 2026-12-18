<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * The sent order is not a permutation of the schedule's entries, so it was built from a list that
 * has since changed.
 */
final class PrintScheduleSequenceMismatch extends DomainException
{
    public static function make(): self
    {
        return new self('الترتيب المرسل لا يطابق طلبيات الجدول — حدّث الجدول وأعد المحاولة');
    }
}
