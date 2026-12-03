<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Enums;

/**
 * Where one detected difference stands. Only `Pending` waits for a person.
 */
enum NawrisGeographyChangeStatus: string
{
    /** Written to our rows by the sync itself. */
    case Applied = 'applied';

    /** Waiting for an admin. */
    case Pending = 'pending';

    /** An admin said yes and the change was carried out. */
    case Approved = 'approved';

    case Rejected = 'rejected';

    /** A later run found the situation different, so this proposal no longer describes it. */
    case Superseded = 'superseded';

    public function label(): string
    {
        return match ($this) {
            self::Applied => 'طُبّق تلقائياً',
            self::Pending => 'بانتظار القرار',
            self::Approved => 'اعتُمد',
            self::Rejected => 'رُفض',
            self::Superseded => 'حلّ محلّه تغيير أحدث',
        };
    }
}
