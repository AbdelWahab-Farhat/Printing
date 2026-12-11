<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * An order that is finished, or out with the carrier, keeps the bundle membership it has.
 */
final class OrderBundleMembershipIsFixed extends DomainException
{
    public static function closed(string $orderCode): self
    {
        return new self("الطلبية {$orderCode} مغلقة، فلا تُضاف إلى مجموعة ولا تُزال منها");
    }

    public static function inParcel(string $orderCode, string $parcelCode): self
    {
        return new self("الطلبية {$orderCode} في الطرد {$parcelCode} عند النورس، فلا تُضاف إلى مجموعة ولا تُزال منها");
    }
}
