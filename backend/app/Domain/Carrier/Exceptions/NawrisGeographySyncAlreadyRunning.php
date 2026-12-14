<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * Another geography sync is still running, so this one is refused instead of queued behind it.
 *
 * Two syncs at once would read the same lists and raise the same changes twice.
 */
final class NawrisGeographySyncAlreadyRunning extends DomainException
{
    public static function make(): self
    {
        return new self('مزامنة مناطق نورس جارية الآن');
    }
}
