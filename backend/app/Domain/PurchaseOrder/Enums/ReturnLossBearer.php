<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Enums;

/**
 * Who takes the loss when the vendor gives back less than the fund's goods cost.
 *
 * Asked about the fund's lines only: a loss on the company's own goods is always the company's.
 */
enum ReturnLossBearer: string
{
    case Fund = 'fund';
    case Company = 'company';

    public function label(): string
    {
        return match ($this) {
            self::Fund => 'الصندوق',
            self::Company => 'الشركة',
        };
    }
}
