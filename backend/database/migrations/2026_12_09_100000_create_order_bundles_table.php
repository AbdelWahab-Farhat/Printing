<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Order bundles (Docs/order-bundles/ORDER-BUNDLES-DESIGN.md §4): one customer's orders that are
 * placed, followed and shipped together. A bundle stores no status and no money; both are
 * derived from its orders.
 *
 * `code` is 'G' + id, allocated before the insert like customer and product codes.
 * `client_token` makes a resent create return the first bundle instead of a second set of orders.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('order_bundles', function (Blueprint $table) {
            $table->id();
            $table->string('code', 20);
            $table->foreignId('customer_id')->constrained('customers')->restrictOnDelete();
            $table->text('notes')->nullable();
            $table->string('client_token', 64)->nullable();
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamps();
            $table->softDeletes()->index();

            // A customer's bundles are listed and filtered by customer; the token index below is
            // partial, so it does not serve that read.
            $table->index('customer_id');
        });

        // Partial, like every unique index here (RULES.md §10).
        DB::statement(
            'CREATE UNIQUE INDEX order_bundles_code_unique '
            .'ON order_bundles (code) WHERE deleted_at IS NULL'
        );
        DB::statement(
            'CREATE UNIQUE INDEX order_bundles_customer_client_token_unique '
            .'ON order_bundles (customer_id, client_token) '
            .'WHERE client_token IS NOT NULL AND deleted_at IS NULL'
        );
    }

    public function down(): void
    {
        Schema::dropIfExists('order_bundles');
    }
};
