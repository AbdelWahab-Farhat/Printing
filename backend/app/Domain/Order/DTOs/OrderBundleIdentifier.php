<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

/**
 * A reserved primary key together with the bundle code derived from it.
 *
 * The two travel as one value because they must agree: a bundle whose id is 12 has the code G12.
 */
final readonly class OrderBundleIdentifier
{
    public function __construct(
        public int $id,
        public string $code,
    ) {}
}
