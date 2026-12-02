<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Instant-sale prices on the home screen (INSTANT-PRICES-HANDOVER.md §4.1).
 *
 * `instant_price_revisions` — one row each time what the counter sells a product at changes:
 * the sizes, their first-tier prices and the unit, frozen as a snapshot. A product save deletes
 * and recreates every price tier even when nothing moved, so the tiers' own audit trail is too
 * noisy to compare against; this table only gains a row when the snapshot really differs.
 *
 * `instant_price_acknowledgements` — «تم الاطلاع على السعر الجديد»: which revision of which
 * product an employee confirmed reading, and when. Per employee, never per branch or device.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('instant_price_revisions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('product_id')->constrained('products');
            $table->jsonb('snapshot');

            // The first revision of a product in a history rebuilt from the tiers on the first
            // run. Everyone hired before it compares against it; a product with no initial
            // revision was switched on later and is «صنف جديد» to whoever predates it.
            $table->boolean('is_initial')->default(false);

            // Null when nobody signed in made the change, or nobody can be named for it.
            $table->foreignId('changed_by')->nullable()->constrained('users')->nullOnDelete();

            $table->timestamps();
            $table->softDeletes()->index();

            // A product's history, oldest first, and its latest revision.
            $table->index(['product_id', 'id']);
        });

        Schema::create('instant_price_acknowledgements', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users');
            $table->foreignId('product_id')->constrained('products');
            $table->foreignId('instant_price_revision_id')->constrained('instant_price_revisions');
            $table->timestamp('acknowledged_at');
            $table->timestamps();
            $table->softDeletes()->index();

            // What one employee has read, product by product.
            $table->index(['user_id', 'product_id']);
        });

        // One acknowledgement per employee and revision — a double tap must not write two.
        // Partial, like every unique index here (RULES.md §10).
        DB::statement(
            'CREATE UNIQUE INDEX instant_price_acknowledgements_user_revision_unique '
            .'ON instant_price_acknowledgements (user_id, instant_price_revision_id) WHERE deleted_at IS NULL'
        );
    }

    public function down(): void
    {
        Schema::dropIfExists('instant_price_acknowledgements');
        Schema::dropIfExists('instant_price_revisions');
    }
};
