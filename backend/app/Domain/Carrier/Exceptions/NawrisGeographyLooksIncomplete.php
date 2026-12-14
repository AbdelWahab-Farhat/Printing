<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * Their government list came back too short to be believed, so the sync stops before writing.
 *
 * **An outage looks exactly like a mass disappearance.** A 200 with an empty or cut-short list
 * would otherwise flag every linked city as gone and bury the review queue in false alarms — and
 * one careless approval there unlinks a city that dispatch then refuses. Refusing the whole run is
 * cheap by comparison: tomorrow night simply tries again.
 */
final class NawrisGeographyLooksIncomplete extends DomainException
{
    public static function emptyList(): self
    {
        return new self('قائمة نورس وصلت ناقصة — لم يُغيَّر شيء');
    }

    /**
     * More than a third of the cities we link would be missing; a real carrier does not drop that
     * many towns overnight.
     */
    public static function tooManyMissing(int $missing, int $linked): self
    {
        return new self("قائمة نورس وصلت ناقصة — {$missing} من {$linked} مدينة مربوطة غير موجودة فيها، لم يُغيَّر شيء");
    }
}
