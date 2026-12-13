<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * An order joins its own customer's bundle and nobody else's.
 */
final class BundleBelongsToAnotherCustomer extends DomainException
{
    public static function make(string $bundleCode): self
    {
        return new self("المجموعة {$bundleCode} لزبون آخر — الطلبية تنضمّ لمجموعة زبونها فقط");
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return ['order_bundle_id' => [$this->getMessage()]];
    }
}
