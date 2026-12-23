<?php

declare(strict_types=1);

namespace App\Domain\Order\Enums;

/**
 * What the bundles list can be narrowed to. {@see NotReady} and {@see Ready} together make up
 * exactly {@see Open}; empty, fully cancelled and fully delivered bundles are in none of them.
 */
enum OrderBundleListState: string
{
    /** At least one order that counts is not delivered yet. */
    case Open = 'open';

    /** At least one order that counts is not ready yet. */
    case NotReady = 'not_ready';

    /** Every order that counts is ready, and at least one is not delivered yet. */
    case Ready = 'ready';
}
