<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * A compensation order is made on its own, never inside a bundle.
 */
final class CompensationOrderCannotBeBundled extends DomainException
{
    public static function make(): self
    {
        return new self('طلبية التعويض تُنشأ وحدها، لا داخل مجموعة');
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return ['is_compensation' => [$this->getMessage()]];
    }
}
