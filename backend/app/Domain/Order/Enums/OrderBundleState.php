<?php

declare(strict_types=1);

namespace App\Domain\Order\Enums;

use App\Domain\Order\Support\OrderBundleReadiness;

/**
 * How ready a bundle is, read from its orders by {@see OrderBundleReadiness} and never stored.
 */
enum OrderBundleState: string
{
    case Empty = 'empty';

    /** It has orders, and every one of them is cancelled or a rejected request. */
    case AllCancelled = 'all_cancelled';

    case NotReady = 'not_ready';
    case PartiallyReady = 'partially_ready';
    case Ready = 'ready';
    case Delivered = 'delivered';
}
