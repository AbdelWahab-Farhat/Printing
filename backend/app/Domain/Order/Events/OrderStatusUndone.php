<?php

declare(strict_types=1);

namespace App\Domain\Order\Events;

use App\Domain\Order\Enums\OrderStatus;
use Illuminate\Foundation\Events\Dispatchable;

/**
 * «تراجع عن الحالة» took an order one step back — ORDER-STATUS-UNDO.md.
 *
 * **Not {@see OrderStatusChanged}**, on purpose: that event is heard by the customer's push and by
 * the listeners that act on a status being *reached*, and an undo reaches nothing. Staff are told
 * (owner's decision ٤); the customer is not.
 */
final readonly class OrderStatusUndone
{
    use Dispatchable;

    public function __construct(
        public int $orderId,
        public OrderStatus $from,
        public OrderStatus $to,
        public ?int $actorId,
        public string $reason,
    ) {}
}
