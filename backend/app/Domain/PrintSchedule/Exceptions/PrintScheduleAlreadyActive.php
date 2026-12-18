<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * Only one schedule is active at a time; a second is refused, whether the check or the unique
 * index caught it.
 */
final class PrintScheduleAlreadyActive extends DomainException
{
    public static function make(): self
    {
        return new self('يوجد جدول طباعة نشط بالفعل — أضف إليه أو أنشئ جدولاً جديداً مع ترحيل المتبقي');
    }
}
