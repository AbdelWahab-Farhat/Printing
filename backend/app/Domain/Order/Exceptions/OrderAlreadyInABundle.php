<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * An order is in at most one bundle; moving it means taking it out first.
 */
final class OrderAlreadyInABundle extends DomainException
{
    public static function make(string $orderCode, string $bundleCode): self
    {
        return new self("الطلبية {$orderCode} في المجموعة {$bundleCode} بالفعل — أزلها منها أولاً");
    }
}
