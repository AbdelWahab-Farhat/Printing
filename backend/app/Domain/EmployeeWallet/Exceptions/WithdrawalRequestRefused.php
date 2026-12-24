<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Exceptions;

use App\Support\Exceptions\DomainException;

/** An employee asked for something the wallet cannot promise. */
final class WithdrawalRequestRefused extends DomainException
{
    private function __construct(string $message, private readonly ?string $field = null)
    {
        parent::__construct($message);
    }

    public static function alreadyOpen(): self
    {
        return new self('لديك طلب سحب معلّق — ألغِه أو انتظر البتّ فيه قبل طلبٍ جديد');
    }

    public static function walletInDebt(string $balance): self
    {
        return new self('على المحفظة دَين ('.ltrim($balance, '-').')، فلا يمكن طلب سحب', 'amount');
    }

    public static function moreThanAvailable(string $amount, string $available): self
    {
        return new self("المتاح في المحفظة ({$available}) أقل من المبلغ المطلوب ({$amount})", 'amount');
    }

    /**
     * @return array<string, array<int, string>>
     */
    public function fieldErrors(): array
    {
        return $this->field === null ? [] : [$this->field => [$this->getMessage()]];
    }
}
