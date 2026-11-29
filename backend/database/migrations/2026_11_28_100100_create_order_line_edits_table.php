<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * One row per line changed through "Manage order lines" — who changed it, in which status, and
 * every figure that moved with it, before and after.
 *
 * **Append-only.** A row is written once, in the transaction that made the change, and never
 * updated; the screen and the order's history read it as it was written. It still soft deletes
 * because every model here does (RULES §10).
 *
 * **The figures are copies, not references.** The line's quantity and price, and the order's
 * total, move again later — the next edit, a partial delivery — and a row that pointed at them
 * would describe today instead of the day it was written.
 *
 * The stock quantities are null on a line that has nothing off the shelf (before the draw, or an
 * outsourced line), because there was no figure to record.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('order_line_edits', function (Blueprint $table) {
            $table->id();

            $table->foreignId('order_id')->constrained('orders')->cascadeOnDelete();
            $table->foreignId('order_item_id')->constrained('order_items')->cascadeOnDelete();

            // Nullable for the reason every actor column here is: a console command may act
            // without inventing a user. Everything through the API carries the signed-in one.
            $table->foreignId('user_id')->nullable()->constrained('users');

            // The status the order stood in when the line was changed — "Printing" says the
            // press had run, which is half of what the row means.
            $table->string('order_status', 30);

            $table->decimal('old_quantity', 12, 3);
            $table->decimal('new_quantity', 12, 3);
            $table->decimal('old_stock_quantity', 12, 3)->nullable();
            $table->decimal('new_stock_quantity', 12, 3)->nullable();
            $table->decimal('old_unit_price', 12, 3)->nullable();
            $table->decimal('new_unit_price', 12, 3)->nullable();
            $table->decimal('old_line_total', 14, 2)->nullable();
            $table->decimal('new_line_total', 14, 2)->nullable();
            $table->decimal('old_grand_total', 12, 2);
            $table->decimal('new_grand_total', 12, 2);

            $table->timestamps();
            $table->softDeletes()->index();

            // The order's own list of edits, newest first.
            $table->index(['order_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('order_line_edits');
    }
};
