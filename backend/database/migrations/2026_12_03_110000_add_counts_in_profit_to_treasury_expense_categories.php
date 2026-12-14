<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Whether an expense category is a running cost that comes off net profit on the profit report.
 *
 * On by default, so a category the owner adds later counts. Off for the four that are not
 * running costs (owner's decision, 2026-12-03):
 *
 * - courier fees: already in gross profit as the order's delivery cost (DELIVERY-PAYER.md);
 * - employee advance: a loan the employee pays back, not a cost;
 * - owner drawings: profit taken out, not a cost of earning it;
 * - shipping & customs: part of what the goods cost.
 *
 * The first two are found by their code. The last two have none, so they are found by the name
 * the treasury migration seeded them with; a row the owner has renamed keeps counting, and the
 * category screen can switch it off.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('treasury_expense_categories', function (Blueprint $table): void {
            $table->boolean('counts_in_profit')->default(true)->after('kind');
        });

        DB::table('treasury_expense_categories')
            ->whereIn('code', ['carrier_fee', 'advance'])
            ->update(['counts_in_profit' => false, 'updated_at' => now()]);

        DB::table('treasury_expense_categories')
            ->whereNull('code')
            ->whereIn('name', ['مسحوبات المالك', 'شحن وجمارك'])
            ->update(['counts_in_profit' => false, 'updated_at' => now()]);
    }

    public function down(): void
    {
        Schema::table('treasury_expense_categories', function (Blueprint $table): void {
            $table->dropColumn('counts_in_profit');
        });
    }
};
