<?php

declare(strict_types=1);

namespace App\Domain\Investor\Listeners;

use App\Domain\Investor\InvestorService;
use App\Domain\Order\Events\OrderScrapReversed;

/**
 * The mirror of {@see PostPurchaseWhenScrapIsDrawn}: a scrap taken back takes back what it paid.
 *
 * Synchronous, inside the transaction that put the bags back on their layers.
 */
final class ReversePurchaseWhenScrapIsReversed
{
    public function __construct(private readonly InvestorService $investors) {}

    public function handle(OrderScrapReversed $event): void
    {
        $this->investors->reverseStockPurchaseForMovement($event->stockMovementId);
    }
}
