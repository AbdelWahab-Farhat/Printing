<?php

declare(strict_types=1);

namespace App\Domain\Order\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * An order joining a bundle whose delivery details it cannot take, so it would travel with the
 * bundle under another address. The whole attach is refused.
 */
final class OrderCannotTakeBundleDelivery extends DomainException
{
    public static function make(string $orderCode, string $reason): self
    {
        return new self("لا يمكن ضمّ الطلبية {$orderCode} لأنها لا تأخذ عنوان المجموعة: {$reason}");
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return ['order_ids' => [$this->getMessage()]];
    }
}
