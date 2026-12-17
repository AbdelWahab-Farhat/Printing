<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * Only an order on the press road, and not archived, may be scheduled.
 */
final class OrderNotSchedulable extends DomainException
{
    public static function wrongStatus(string $code, string $label): self
    {
        return new self("الطلبية {$code} حالتها «{$label}» — لا يُجدول إلا ما هو «جاهزة للطباعة» أو «قيد الطباعة»");
    }

    public static function archived(string $code): self
    {
        return new self("الطلبية {$code} محذوفة");
    }
}
