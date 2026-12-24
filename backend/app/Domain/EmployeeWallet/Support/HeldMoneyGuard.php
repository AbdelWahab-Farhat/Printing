<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Support;

use App\Domain\EmployeeWallet\Exceptions\EmployeeWalletMoneyHeld;
use App\Domain\EmployeeWallet\Queries\EmployeeWalletBalances;
use App\Domain\EmployeeWallet\Queries\EmployeeWalletHolds;

/**
 * Money an employee asked for cannot leave by another door while the request is open.
 *
 * Every action that lowers a balance asks this first, **under the employee lock** — a direct
 * withdrawal, a downward adjustment, and undoing money that came in. `users.wallet.below_zero`
 * does not pass it: that permission lends the company's money, not what is promised already.
 *
 * With nothing held it says nothing, and each action's own rule about the balance follows as before.
 */
final class HeldMoneyGuard
{
    public function __construct(
        private readonly EmployeeWalletHolds $holds,
        private readonly EmployeeWalletBalances $balances,
    ) {}

    /**
     * @param  ?int  $exceptRequestId  the request this money is paying
     */
    public function assertFree(int $userId, string $amount, ?int $exceptRequestId = null): void
    {
        $held = $this->holds->of($userId, $exceptRequestId);

        if (! Money::isPositive($held)) {
            return;
        }

        $available = bcsub($this->balances->of($userId), $held, Money::SCALE);

        if (bccomp($amount, $available, Money::SCALE) > 0) {
            throw EmployeeWalletMoneyHeld::make($held, $available);
        }
    }
}
