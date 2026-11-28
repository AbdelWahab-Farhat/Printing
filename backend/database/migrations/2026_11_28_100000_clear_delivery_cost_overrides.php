<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * Clears every delivery cost typed through the removed full order edit.
 *
 * The full edit (`orders.edit_fully`, 2026-11-24) wrote `delivery_cost_override`, and
 * RecalculateDeliveryCost preferred it over the derived cost. The owner removed the full edit on
 * 2026-11-28, and with it the read: nothing writes the column and nothing reads it any more. A
 * figure left in it would be a number nobody can see, change or clear.
 *
 * **Only the column is cleared; `delivery_cost` is left as it stands.** On an order whose
 * override was applied, `delivery_cost` still holds the typed figure until the next action that
 * re-derives it (an edit, a status move, a change of payer, settling). Re-deriving it here would
 * move the profit, and the investors' share, of orders already delivered or settled without
 * anybody deciding to — so that is left to the ordinary flow.
 *
 * **The column itself stays for now.** Dropping it in the same release as the code that stopped
 * reading it would break the old code still serving requests between the migration and the PHP
 * reload; a later migration can drop it once this release is live.
 *
 * Each cleared value is written to the application log first, so a figure somebody typed on
 * purpose can be found again.
 */
return new class extends Migration
{
    public function up(): void
    {
        $overrides = DB::table('orders')
            ->whereNotNull('delivery_cost_override')
            ->pluck('delivery_cost_override', 'id');

        if ($overrides->isEmpty()) {
            return;
        }

        Log::info('Clearing delivery cost overrides left by the removed full order edit.', [
            'overrides' => $overrides->all(),
        ]);

        DB::table('orders')
            ->whereNotNull('delivery_cost_override')
            ->update(['delivery_cost_override' => null]);
    }

    /**
     * Nothing to put back: the values are in the log, and nothing reads the column any more.
     */
    public function down(): void {}
};
