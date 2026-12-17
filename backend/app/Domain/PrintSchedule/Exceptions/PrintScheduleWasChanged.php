<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * The caller wrote against a version of the schedule that another session has since moved on
 * from. Nothing is written; the app reloads and retries.
 */
final class PrintScheduleWasChanged extends DomainException
{
    public static function make(): self
    {
        return new self('تغيّر الجدول من جلسة أخرى — حدّث الجدول وأعد المحاولة');
    }

    public function httpStatus(): int
    {
        return 409;
    }
}
