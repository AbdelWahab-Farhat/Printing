<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Actions;

use App\Domain\Treasury\Models\TreasuryAccount;
use Illuminate\Support\Facades\DB;

/**
 * «ترتيب الحسابات» — TREASURY-DESIGN §٢٦.
 *
 * Each account takes its position in the list as its `sort_order`. The list may span kinds: the
 * page groups by kind first, so the numbers only order accounts within one. The default of each
 * kind is shown first whatever its number, and an account left out keeps its place.
 */
final class ReorderAccounts
{
    /**
     * @param  list<int>  $accountIds
     */
    public function __invoke(array $accountIds): void
    {
        DB::transaction(function () use ($accountIds): void {
            foreach (array_values($accountIds) as $position => $id) {
                TreasuryAccount::query()->whereKey($id)->update(['sort_order' => $position + 1]);
            }
        });
    }
}
