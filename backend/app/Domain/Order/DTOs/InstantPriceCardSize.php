<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

/**
 * One size inside a product card: its price now, the price the employee last saw when it
 * differs, and whether the branch's warehouse holds any (null when there is no branch to ask).
 */
final readonly class InstantPriceCardSize
{
    public function __construct(
        public int $id,
        public string $label,
        public ?int $widthCm,
        public ?int $heightCm,
        public string $price,
        public bool $tiered,
        public ?string $previousPrice,
        public bool $isNew,
        public ?string $availableQuantity,
        public ?bool $isAvailable,
    ) {}
}
