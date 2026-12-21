<?php

declare(strict_types=1);

namespace App\Domain\Investor\Queries;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Investor\Enums\CashEntryType;
use App\Domain\Investor\Models\InvestmentCashEntry;
use App\Domain\Investor\Models\InvestorDealExpense;
use Illuminate\Support\Facades\DB;

/**
 * Which came first on a purchase order: goods handed back to the vendor, or an expense that landed
 * on its goods. Each blocks the undoing of the other when it came later.
 *
 * A landed expense raises the unit cost of the fund's layers, so the two are ordered by the draw
 * ledger: an expense remembers the last draw before it (`landed_through_consumption_id`), and a
 * return is a draw of its own.
 *
 * Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md, "Fund lines".
 */
final class ReturnsAndGoodsExpenses
{
    /**
     * Did an expense land on the order's goods after this return, and is it still standing?
     *
     * The returned units went out without it. Put back now they would carry it, and the fund's
     * shelf would be worth more than was ever spent on it.
     */
    public function expenseLandedAfter(int $returnId): bool
    {
        $lastDraw = $this->lastDrawOf($returnId);

        if ($lastDraw === null) {
            return false;
        }

        return InvestorDealExpense::query()
            ->where('purchase_order_id', DB::table('purchase_order_returns')->where('id', $returnId)->value('purchase_order_id'))
            ->whereNull('reverses_expense_id')
            ->where('landed_through_consumption_id', '>=', $lastDraw)
            ->whereNotExists(fn ($reversal) => $reversal->select(DB::raw(1))
                ->from('investor_deal_expenses as r')
                ->whereColumn('r.reverses_expense_id', 'investor_deal_expenses.id')
                ->whereNull('r.deleted_at'))
            ->exists();
    }

    /**
     * Did goods carrying this expense go back afterwards with the company paying the loss?
     *
     * What the company paid holds the returned units' share of the expense. Reversing the expense
     * returns that share once more, so the fund would have it twice.
     */
    public function companyPaidForItSince(InvestorDealExpense $expense): bool
    {
        if ($expense->purchase_order_id === null || $expense->landed_through_consumption_id === null) {
            return false;
        }

        $returnIds = InvestmentCashEntry::query()
            ->where('type', CashEntryType::ReturnLossByCompany->value)
            ->where('source_type', AuditSubject::PurchaseOrderReturn->value)
            ->whereIn('source_id', DB::table('purchase_order_returns')
                ->where('purchase_order_id', $expense->purchase_order_id)
                ->select('id'))
            ->whereDoesntHave('reversedBy')
            ->pluck('source_id');

        foreach ($returnIds as $returnId) {
            if ((int) $this->lastDrawOf((int) $returnId) > (int) $expense->landed_through_consumption_id) {
                return true;
            }
        }

        return false;
    }

    /** The last draw the return took off the shelf. */
    private function lastDrawOf(int $returnId): ?int
    {
        $id = DB::table('stock_batch_consumptions as c')
            ->join('purchase_order_return_items as i', 'i.stock_movement_id', '=', 'c.stock_movement_id')
            ->where('i.purchase_order_return_id', $returnId)
            ->whereNull('i.deleted_at')
            ->whereNull('c.deleted_at')
            ->max('c.id');

        return $id === null ? null : (int) $id;
    }
}
