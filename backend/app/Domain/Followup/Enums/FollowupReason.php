<?php

declare(strict_types=1);

namespace App\Domain\Followup\Enums;

use App\Domain\Order\Enums\CustomerMessage;

/**
 * Why a customer is on somebody's list today — CUSTOMER-FOLLOWUP-PLAN.md D1, D2, and callbacks.
 */
enum FollowupReason: string
{
    /** No real order for `followup_lapsed_days` (D1). */
    case Lapsed = 'lapsed';

    /** An order was delivered `followup_delivered_after_days` ago (D2). */
    case Delivered = 'delivered';

    /** A date agreed with the customer on an earlier contact. */
    case Callback = 'callback';

    public function label(): string
    {
        return match ($this) {
            self::Lapsed => 'عميل منقطع',
            self::Delivered => 'بعد الاستلام',
            self::Callback => 'موعد متفق عليه',
        };
    }

    /**
     * Higher comes first on the list, and wins when two reasons fall on one customer (D6):
     * the customer chose a callback; a delivery is owed; a lapsed call is ours to make.
     */
    public function priority(): int
    {
        return match ($this) {
            self::Callback => 3,
            self::Delivered => 2,
            self::Lapsed => 1,
        };
    }

    /** The suggested text for this reason, edited on «نصوص الرسائل». */
    public function message(): CustomerMessage
    {
        return match ($this) {
            self::Lapsed => CustomerMessage::FollowupLapsed,
            self::Delivered => CustomerMessage::FollowupDelivered,
            self::Callback => CustomerMessage::FollowupCallback,
        };
    }
}
