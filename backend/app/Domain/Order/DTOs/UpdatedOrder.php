<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Order\Models\Order;

/**
 * An order after a change, and what the change did to the rest of its bundle (null when the order
 * is in none, or nothing had to follow).
 */
final readonly class UpdatedOrder
{
    public function __construct(
        public Order $order,
        public ?BundleSyncResult $bundleSync = null,
    ) {}
}
