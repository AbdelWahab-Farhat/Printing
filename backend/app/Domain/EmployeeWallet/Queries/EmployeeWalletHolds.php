<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Queries;

use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\EmployeeWallet\Support\Money;

/**
 * What each wallet has promised to an open withdrawal request — read from the request, never stored,
 * so it cannot disagree with it.
 */
final class EmployeeWalletHolds
{
    public function __construct(private readonly EmployeeWalletBalances $balances) {}

    /**
     * @param  ?int  $exceptRequestId  the request being paid: its own money is not in its own way
     */
    public function of(int $userId, ?int $exceptRequestId = null): string
    {
        $held = EmployeeWithdrawalRequest::query()
            ->where('user_id', $userId)
            ->where('status', WithdrawalRequestStatus::Pending)
            ->when($exceptRequestId !== null, fn ($q) => $q->whereKeyNot($exceptRequestId))
            ->sum('amount');

        return Money::round((string) $held);
    }

    /**
     * The wallets holding less than was asked from them — nothing in the app makes one. For
     * `wallets:check`.
     *
     * @return array<int, array{balance: string, held: string}> employee id => the two figures
     */
    public function uncovered(): array
    {
        $held = EmployeeWithdrawalRequest::query()
            ->where('status', WithdrawalRequestStatus::Pending)
            ->groupBy('user_id')
            ->selectRaw('user_id, SUM(amount) AS held')
            ->toBase()
            ->pluck('held', 'user_id');

        $balances = $this->balances->forUsers(array_map(intval(...), $held->keys()->all()));

        return $held
            ->map(fn ($amount, $userId): array => [
                'balance' => $balances[(int) $userId],
                'held' => Money::round((string) $amount),
            ])
            ->filter(fn (array $wallet): bool => bccomp($wallet['balance'], $wallet['held'], Money::SCALE) < 0)
            ->all();
    }
}
