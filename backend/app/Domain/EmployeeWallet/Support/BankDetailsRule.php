<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Support;

use App\Domain\EmployeeWallet\Enums\EmployeeWalletEntryType;
use App\Domain\EmployeeWallet\Models\EmployeeWalletEntry;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;

/**
 * Who reads a whole account number: its owner, and whoever could pay into it. Everybody else who
 * may open the wallet sees enough to recognise the account and no more.
 */
final class BankDetailsRule
{
    public static function readsInFull(?User $reader, int $walletUserId): bool
    {
        return $reader !== null && (
            (int) $reader->getKey() === $walletUserId
            || $reader->canAny([
                PermissionName::ApproveEmployeeWithdrawals->value,
                PermissionName::WithdrawFromEmployeeWallets->value,
            ])
        );
    }

    /**
     * The receipt of what was paid out, for the same readers: a bank receipt prints the whole
     * number. Any other entry's receipt is for everybody who reads the wallet.
     */
    public static function receiptOf(?EmployeeWalletEntry $entry, ?User $reader): ?EmployeeWalletEntry
    {
        if ($entry === null || ! $entry->hasReceipt()) {
            return null;
        }

        return $entry->type !== EmployeeWalletEntryType::Withdrawal || self::readsInFull($reader, (int) $entry->user_id)
            ? $entry
            : null;
    }

    public static function shown(?User $reader, int $walletUserId, ?string $number): ?string
    {
        return $number === null || self::readsInFull($reader, $walletUserId)
            ? $number
            : LibyanIban::mask($number);
    }
}
