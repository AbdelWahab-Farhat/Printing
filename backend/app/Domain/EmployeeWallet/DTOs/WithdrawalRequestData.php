<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\DTOs;

use App\Domain\EmployeeWallet\Enums\EmployeeWalletMethod;
use App\Domain\EmployeeWallet\Support\LibyanIban;
use App\Domain\EmployeeWallet\Support\Money;

/**
 * What an employee asks for. Whose wallet is absent: it is the signed-in employee's, set at the door.
 */
final readonly class WithdrawalRequestData
{
    public function __construct(
        /** Always positive, two decimals. */
        public string $amount,
        public EmployeeWalletMethod $method,
        /** The three bank details: all of them for a transfer, none for cash. */
        public ?string $bankName = null,
        public ?string $accountName = null,
        public ?string $accountNumber = null,
        public ?string $note = null,
        public ?string $clientToken = null,
    ) {}

    /**
     * @param  array<string, mixed>  $validated
     */
    public static function fromArray(array $validated): self
    {
        return new self(
            amount: Money::normalize($validated['amount']),
            method: EmployeeWalletMethod::from((string) $validated['method']),
            bankName: self::textOrNull($validated['bank_name'] ?? null),
            accountName: self::textOrNull($validated['account_name'] ?? null),
            accountNumber: self::accountNumber($validated['account_number'] ?? null),
            note: self::textOrNull($validated['note'] ?? null),
            clientToken: self::textOrNull($validated['client_token'] ?? null),
        );
    }

    /**
     * An IBAN is kept the way the saved account keeps it. Any other number is kept as written,
     * because nobody here knows how that bank writes its own.
     */
    private static function accountNumber(mixed $value): ?string
    {
        $written = self::textOrNull($value);

        if ($written === null) {
            return null;
        }

        $iban = LibyanIban::normalize($written);

        return LibyanIban::isValid($iban) ? $iban : $written;
    }

    private static function textOrNull(mixed $value): ?string
    {
        $text = trim((string) ($value ?? ''));

        return $text !== '' ? $text : null;
    }
}
