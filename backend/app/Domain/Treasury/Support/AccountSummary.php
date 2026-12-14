<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Support;

use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Models\TreasuryAccount;
use Illuminate\Support\Collection;

/**
 * «التفاصيل المالية» on the accounts page — TREASURY-DESIGN §٢٦.
 *
 * - **Liquidity** («السيولة المتاحة») = cash + bank + wallets: money the shop can spend today.
 *   Custody is not in it — the money is still in a carrier's or a driver's hand.
 * - **Owed to us / we owe** («لنا» / «علينا») are added per receivable, never netted: a party that
 *   owes us 600 and another we owe 600 are two figures, not zero.
 * - **Net** («الصافي») = liquidity + custody + owed to us − we owe. Not profit and not what the
 *   company is worth: stock, for one, is not in it.
 *
 * Inactive accounts are left out, as in the total beside them. A dollar balance counts at «سعر
 * النظام»; with no rate it stays out of every figure here, said beside them in dollars instead.
 */
final class AccountSummary
{
    /**
     * @param  Collection<int, TreasuryAccount>  $accounts  each carrying its `balance`
     * @return array{liquidity: string, custody: string, owed_to_us: string, we_owe: string, net: string}
     */
    public static function of(Collection $accounts, ?string $usdRate): array
    {
        $liquidity = '0';
        $custody = '0';
        $owedToUs = '0';
        $weOwe = '0';

        foreach ($accounts->where('is_active', true) as $account) {
            $balance = self::inDinars((string) $account->getAttribute('balance'), $account, $usdRate);

            if ($balance === null) {
                continue;
            }

            match ($account->kind) {
                AccountKind::Cash, AccountKind::Bank, AccountKind::Wallet => $liquidity = bcadd($liquidity, $balance, 2),
                AccountKind::Custody => $custody = bcadd($custody, $balance, 2),
                AccountKind::Payable => bccomp($balance, '0', 2) >= 0
                    ? $owedToUs = bcadd($owedToUs, $balance, 2)
                    : $weOwe = bcsub($weOwe, $balance, 2),
            };
        }

        return [
            'liquidity' => bcadd($liquidity, '0', 2),
            'custody' => bcadd($custody, '0', 2),
            'owed_to_us' => bcadd($owedToUs, '0', 2),
            'we_owe' => bcadd($weOwe, '0', 2),
            'net' => bcsub(bcadd(bcadd($liquidity, $custody, 2), $owedToUs, 2), $weOwe, 2),
        ];
    }

    private static function inDinars(string $balance, TreasuryAccount $account, ?string $usdRate): ?string
    {
        if (! $account->isDollar()) {
            return $balance;
        }

        return $usdRate === null ? null : Money::round(bcmul($balance, $usdRate, 8));
    }
}
