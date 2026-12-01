<?php

declare(strict_types=1);

namespace App\Domain\Order\Events;

use Illuminate\Foundation\Events\Dispatchable;

/**
 * A scrap entered by mistake was taken back: the spoiled bags are on their layers again.
 *
 * The mirror of {@see OrderScrapDrawn}. Orders does not know investors exist, so it announces the
 * fact and Investment reverses what the scrap paid the deals. Dispatched inside the transaction
 * that put the stock back, and heard synchronously, so both stand or fall together.
 */
final readonly class OrderScrapReversed
{
    use Dispatchable;

    public function __construct(public int $orderId, public int $stockMovementId) {}
}
