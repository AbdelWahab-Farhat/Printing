<?php

declare(strict_types=1);

namespace App\Domain\Order\Enums;

/**
 * The delivery details every order of a bundle keeps the same (ORDER-BUNDLES-DESIGN.md §11).
 *
 * **The address is one field, not three.** City, region and street move together: a street
 * copied onto an order whose city could not change would describe a place in another town.
 */
enum BundleDeliveryField: string
{
    /** City, region (and so office pickup or delivery) and street. */
    case Address = 'address';

    case RecipientPhone = 'recipient_phone';

    case RecipientName = 'recipient_name';

    /** «التوصيل على». Moves through its own endpoint, never through the order edit. */
    case DeliveryPayer = 'delivery_paid_by';

    /**
     * The fields the order edit form can move.
     *
     * @return list<self>
     */
    public static function editable(): array
    {
        return [self::Address, self::RecipientPhone, self::RecipientName];
    }
}
