<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\DTOs;

use App\Domain\EmployeeWallet\Support\Money;

/** One wallet's three figures, read together: what it holds, what is promised, what is left. */
final readonly class WalletFigures
{
    public string $available;

    public function __construct(
        /** The sum of the ledger. */
        public string $balance,
        /** The open withdrawal request's amount, or zero. */
        public string $held,
    ) {
        $this->available = bcsub($balance, $held, Money::SCALE);
    }
}
