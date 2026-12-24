<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\DTOs;

use Illuminate\Http\UploadedFile;

/**
 * How finance pays a request. The amount and the method are absent on purpose: they are the
 * request's, and nothing sent with an approval can change them.
 */
final readonly class WithdrawalApprovalData
{
    public function __construct(
        /** The account the payer chose, or null for the treasury to decide. */
        public ?int $treasuryAccountId = null,
        public ?string $reference = null,
        /** A transfer cannot be paid without one. */
        public ?UploadedFile $receipt = null,
        public ?string $clientToken = null,
    ) {}

    /**
     * @param  array<string, mixed>  $validated
     */
    public static function fromArray(array $validated): self
    {
        $account = $validated['treasury_account_id'] ?? null;
        $receipt = $validated['receipt'] ?? null;

        return new self(
            treasuryAccountId: $account === null || $account === '' ? null : (int) $account,
            reference: self::textOrNull($validated['reference'] ?? null),
            receipt: $receipt instanceof UploadedFile ? $receipt : null,
            clientToken: self::textOrNull($validated['client_token'] ?? null),
        );
    }

    private static function textOrNull(mixed $value): ?string
    {
        $text = trim((string) ($value ?? ''));

        return $text !== '' ? $text : null;
    }
}
