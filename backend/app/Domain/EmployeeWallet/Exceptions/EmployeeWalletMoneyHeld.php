<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Exceptions;

use App\Support\Exceptions\DomainException;

/** The amount reaches into money reserved for an open withdrawal request. */
final class EmployeeWalletMoneyHeld extends DomainException
{
    public static function make(string $held, string $available): self
    {
        return new self("في المحفظة {$held} محجوزة لطلب سحب معلّق، والمتاح {$available} — اعتمد الطلب أو ارفضه أولاً");
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return ['amount' => [$this->getMessage()]];
    }
}
