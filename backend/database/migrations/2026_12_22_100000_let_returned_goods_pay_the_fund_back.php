<?php

declare(strict_types=1);

use App\Domain\Investor\Enums\CashEntryType;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Goods the fund paid for can go back to the vendor, and their money goes back to the fund.
 *
 * The fund's cash ledger learns two types: {@see CashEntryType::VendorReturn}, the refund on the
 * fund's lines, and {@see CashEntryType::ReturnLossByCompany}, what the company adds when the
 * person recording the return puts the loss on it. See Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md.
 */
return new class extends Migration
{
    private const CASH = "'deposit', 'purchase', 'expense', 'sale_proceeds', 'profit_payout', 'company_payout', 'capital_return', 'stock_sold_to_press', 'legacy_transfer', 'write_off_covered_by_company', 'expense_covered_by_company', 'profit_capitalised', 'compensation_by_company'";

    public function up(): void
    {
        $this->cashShapeWith(self::CASH.", 'vendor_return', 'return_loss_by_company'");
    }

    public function down(): void
    {
        // Soft-deleted rather than erased, as the earlier reshapes do: the old constraint does
        // not know the types.
        DB::table('investment_cash_entries')
            ->whereIn('type', ['vendor_return', 'return_loss_by_company'])
            ->whereNull('deleted_at')
            ->update(['deleted_at' => now()]);

        $this->cashShapeWith(self::CASH);
    }

    private function cashShapeWith(string $types): void
    {
        DB::statement('ALTER TABLE investment_cash_entries DROP CONSTRAINT IF EXISTS investment_cash_entries_shape');

        DB::statement(<<<SQL
            ALTER TABLE investment_cash_entries
            ADD CONSTRAINT investment_cash_entries_shape CHECK (
                (type IN ({$types})
                    AND source_type IS NOT NULL AND source_id IS NOT NULL
                    AND reverses_entry_id IS NULL)
                OR (type = 'reversal'
                    AND source_type IS NULL AND source_id IS NULL
                    AND reverses_entry_id IS NOT NULL)
            )
        SQL);
    }
};
