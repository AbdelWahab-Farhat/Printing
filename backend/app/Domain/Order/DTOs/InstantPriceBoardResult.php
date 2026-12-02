<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

/**
 * The home screen's instant-sale prices, and the branch and warehouse whose stock they were
 * checked against — both null when the employee has no branch to sell from.
 */
final readonly class InstantPriceBoardResult
{
    /**
     * @param  list<InstantPriceCard>  $cards
     */
    public function __construct(
        public array $cards,
        public ?int $branchId,
        public ?string $branchName,
        public ?int $warehouseId,
        public ?string $warehouseName,
    ) {}
}
