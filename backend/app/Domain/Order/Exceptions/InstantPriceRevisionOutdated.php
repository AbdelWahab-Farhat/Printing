<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * The prices the employee confirmed reading are no longer the product's latest — they changed
 * again while the screen was open (spec §6, test 22). Nothing is recorded: an employee is never
 * taken to have read prices they were not shown. The app fetches the prices again.
 */
final class InstantPriceRevisionOutdated extends DomainException
{
    public static function make(): self
    {
        return new self('تغيّرت الأسعار مرة أخرى — راجع السعر الجديد ثم أكّد الاطلاع');
    }

    public function httpStatus(): int
    {
        return 409;
    }
}
