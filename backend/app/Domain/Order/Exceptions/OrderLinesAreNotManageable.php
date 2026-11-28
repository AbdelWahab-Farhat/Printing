<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Domain\Order\Support\ManageLineFields;
use App\Support\Exceptions\DomainException;

/**
 * "Manage order lines" is shut on this order — the reason {@see ManageLineFields} gave, asked again
 * on the locked row so a delivery or a cancellation that landed while the screen was open is
 * refused rather than edited around.
 */
final class OrderLinesAreNotManageable extends DomainException
{
    public static function make(string $reason): self
    {
        return new self($reason);
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return ['lines' => [$this->getMessage()]];
    }
}
