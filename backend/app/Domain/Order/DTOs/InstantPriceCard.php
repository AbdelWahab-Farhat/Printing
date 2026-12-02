<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Catalog\Enums\PricingUnit;

/**
 * One product on the home screen's «البيع الفوري» section, as one employee sees it
 * (INSTANT-PRICES-HANDOVER.md §4.5).
 */
final readonly class InstantPriceCard
{
    /**
     * @param  array{min: string, max: string}  $price
     * @param  array{min: string, max: string}|null  $previous  only when a price changed
     * @param  list<InstantPriceCardSize>  $sizes
     */
    public function __construct(
        public int $productId,
        public string $name,
        public PricingUnit $unit,
        public int $revisionId,
        public bool $isNew,
        public array $price,
        public ?array $previous,
        public ?string $alert,
        public bool $needsAcknowledgement,
        public array $sizes,
    ) {}
}
