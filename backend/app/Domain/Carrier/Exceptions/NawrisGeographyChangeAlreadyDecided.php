<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Exceptions;

use App\Support\Exceptions\DomainException;

/** Somebody else approved or rejected this change first, or a later run replaced it. */
final class NawrisGeographyChangeAlreadyDecided extends DomainException
{
    public static function make(): self
    {
        return new self('هذا التغيير حُسم من قبل');
    }
}
