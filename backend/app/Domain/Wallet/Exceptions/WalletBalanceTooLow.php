<?php

declare(strict_types=1);

namespace App\Domain\Wallet\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * More asked of a wallet than it holds — the refusal every debit meets, read under the lock on
 * the customer. Only a debit adjustment by someone holding `customers.wallet.below_zero` passes
 * it; such a wallet then owes, and this refusal says so rather than quoting a negative balance.
 */
final class WalletBalanceTooLow extends DomainException
{
    private string $field = 'amount';

    public static function make(string $amount, string $balance, string $field = 'amount'): self
    {
        $exception = new self(bccomp($balance, '0', 2) < 0
            ? 'على المحفظة دَين ('.ltrim($balance, '-').')، فلا يُخصم منها شيء'
            : "رصيد المحفظة ({$balance}) أقل من المبلغ المطلوب ({$amount})");
        $exception->field = $field;

        return $exception;
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return [$this->field => [$this->getMessage()]];
    }
}
