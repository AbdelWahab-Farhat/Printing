<?php

declare(strict_types=1);

namespace App\Domain\Inventory\Exceptions;

use App\Domain\Inventory\Actions\DrawArrivalStockBatches;
use App\Support\Exceptions\DomainException;

/**
 * The cost layers one arrival opened, in one warehouse, hold less than a purchase return asks for.
 *
 * @see DrawArrivalStockBatches
 */
final class NotEnoughOnArrivalLayers extends DomainException
{
    public function __construct(string $message, private readonly string $field = 'quantity')
    {
        parent::__construct($message);
    }

    public static function make(string $left): self
    {
        return new self("المتبقي من هذه الشحنة في المخزن هو {$left} — لا يكفي للكمية المرتجعة", 'quantity');
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return [$this->field => [$this->getMessage()]];
    }
}
