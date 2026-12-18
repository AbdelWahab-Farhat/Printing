<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * An order sits once in a schedule; the message names the place it already has.
 */
final class OrderAlreadyScheduled extends DomainException
{
    public static function make(string $code, int $position): self
    {
        return new self("الطلبية {$code} في الجدول بالفعل (#{$position})");
    }
}
