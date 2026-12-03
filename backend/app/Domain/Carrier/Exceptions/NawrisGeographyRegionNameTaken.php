<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * Approving a new Nawris area would create a region under a name the city already uses.
 *
 * Refused before the insert, so the admin reads which name to change instead of a server error
 * from the unique index. The change stays pending, ready to approve under another name.
 */
final class NawrisGeographyRegionNameTaken extends DomainException
{
    public static function make(): self
    {
        return new self('توجد منطقة بهذا الاسم في المدينة — اكتب اسماً آخر');
    }
}
