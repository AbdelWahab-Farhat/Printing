<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\DTOs;

/** The account an employee keeps for their transfers. The IBAN arrives cleaned and checked. */
final readonly class BankAccountData
{
    public function __construct(
        public string $accountName,
        public string $bankName,
        public string $iban,
    ) {}

    /**
     * @param  array<string, mixed>  $validated
     */
    public static function fromArray(array $validated): self
    {
        return new self(
            accountName: trim((string) $validated['account_name']),
            bankName: trim((string) $validated['bank_name']),
            iban: (string) $validated['iban'],
        );
    }
}
