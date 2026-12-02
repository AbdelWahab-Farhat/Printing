<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use Carbon\CarbonInterface;

/**
 * One employee against a product's latest instant-sale price change:
 *
 * - `seen` — confirmed reading it, at `seenAt`;
 * - `not_seen` — it is waiting on their home screen;
 * - `not_required` — nothing in it is new to them (they joined after it, say).
 */
final readonly class InstantPriceReader
{
    public const SEEN = 'seen';

    public const NOT_SEEN = 'not_seen';

    public const NOT_REQUIRED = 'not_required';

    public function __construct(
        public int $id,
        public string $name,
        public string $status,
        public ?CarbonInterface $seenAt,
    ) {}
}
