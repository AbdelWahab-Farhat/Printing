<?php

declare(strict_types=1);

namespace App\Domain\Followup\Enums;

/**
 * Why the system closed a task nobody finished (CUSTOMER-FOLLOWUP-PLAN.md D2, D4, D5).
 */
enum FollowupCancelReason: string
{
    /** A lapsed customer placed an order on their own. */
    case OrderedOnTheirOwn = 'ordered_on_their_own';

    /** The delivery a post-delivery task was about was undone. */
    case DeliveryUndone = 'delivery_undone';

    /** «لا يرغب بالتواصل» was recorded for the customer. */
    case OptedOut = 'opted_out';

    /** The customer's account was switched off. */
    case CustomerDeactivated = 'customer_deactivated';

    public function label(): string
    {
        return match ($this) {
            self::OrderedOnTheirOwn => 'طلب من نفسه',
            self::DeliveryUndone => 'تراجع عن التسليم',
            self::OptedOut => 'لا يرغب بالتواصل',
            self::CustomerDeactivated => 'العميل موقوف',
        };
    }
}
