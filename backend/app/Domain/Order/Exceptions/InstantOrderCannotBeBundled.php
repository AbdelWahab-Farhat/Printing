<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * An instant sale is handed over at the counter, so it never waits for a bundle.
 */
final class InstantOrderCannotBeBundled extends DomainException
{
    public static function make(string $orderCode): self
    {
        return new self("الطلبية {$orderCode} بيع فوري، ولا تنضمّ إلى مجموعة");
    }
}
