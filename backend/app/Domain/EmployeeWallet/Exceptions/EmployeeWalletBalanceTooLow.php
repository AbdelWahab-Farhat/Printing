<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * More asked of a wallet than it holds — the refusal every debit meets, read under the lock on
 * the employee. A debit adjustment or a withdrawal by someone holding `users.wallet.below_zero`
 * passes it; such a wallet then owes, and this refusal says so rather than quoting a negative
 * balance.
 */
final class EmployeeWalletBalanceTooLow extends DomainException
{
    public static function make(string $amount, string $balance): self
    {
        return new self(bccomp($balance, '0', 2) < 0
            ? 'على المحفظة دَين ('.ltrim($balance, '-').')، فلا يُخصم منها شيء'
            : "رصيد المحفظة ({$balance}) أقل من المبلغ المطلوب ({$amount})");
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return ['amount' => [$this->getMessage()]];
    }
}
