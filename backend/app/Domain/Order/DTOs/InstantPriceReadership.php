<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Order\Models\InstantPriceRevision;
use App\Domain\Order\Support\InstantPriceComparison;

/**
 * Who has read a product's latest instant-sale price change (owner's decision 5): the change
 * itself, and every employee who sells at the counter with where they stand on it.
 *
 * Null `revision` means the product has never been on instant sale.
 */
final readonly class InstantPriceReadership
{
    /**
     * @param  list<InstantPriceReader>  $readers
     */
    public function __construct(
        public ?InstantPriceRevision $revision,
        public ?InstantPriceComparison $change,
        public ?string $summary,
        public array $readers,
    ) {}

    public function count(string $status): int
    {
        return count(array_filter($this->readers, fn (InstantPriceReader $reader): bool => $reader->status === $status));
    }
}
