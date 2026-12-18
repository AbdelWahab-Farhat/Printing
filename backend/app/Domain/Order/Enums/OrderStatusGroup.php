<?php

declare(strict_types=1);

namespace App\Domain\Order\Enums;

/**
 * The four sections the home board splits the statuses into.
 *
 * **A reading aid, not part of the state machine.** Nothing here decides what may follow what;
 * it only says under which heading a status is drawn. Each status answers for its own section in
 * {@see OrderStatus::boardGroup()}, whose `match` has no default, so a status added later cannot
 * reach the board without being placed in one.
 *
 * The cases are in the order the board reads them, top to bottom.
 */
enum OrderStatusGroup: string
{
    /** From the request at the door to the deposit decision. */
    case Review = 'review';

    /** The artwork, the warehouse, the press and the vendor, up to «جاهزة». */
    case Production = 'production';

    /** Leaving the building, and every way a parcel can come back. */
    case Delivery = 'delivery';

    /** The three endings: written off, handed over, settled. */
    case Closing = 'closing';

    public function label(): string
    {
        return match ($this) {
            self::Review => 'المراجعة والحجز',
            self::Production => 'التصميم والإنتاج',
            self::Delivery => 'التسليم والتوصيل',
            self::Closing => 'الإغلاق والتسوية',
        };
    }
}
