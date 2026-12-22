<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * «مرتجع للمورد» — Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md §9.
 *
 * One return document per hand-back of received goods, and one line per order item returned.
 * The stock leaves through a `purchase_return` movement drawn on the arrival's own cost layers;
 * the money side is two `vendor_payments` types (see the next migration).
 * `reversed_at` set means the return was itself a mistake and no longer counts.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('purchase_order_returns', function (Blueprint $table) {
            $table->id();
            $table->foreignId('purchase_order_id')->constrained('purchase_orders');
            // The warehouse the goods left.
            $table->foreignId('warehouse_id')->constrained('warehouses');
            $table->char('currency', 3)->default('LYD');
            $table->string('refund_mode', 20);
            // In the order's currency.
            $table->decimal('refund_amount', 14, 2);
            // Dinars: what left the shelf at layer cost, and what the return lost against it.
            $table->decimal('stock_value', 14, 2);
            $table->decimal('lost_value', 14, 2);
            // The rate used for a dollar order.
            $table->decimal('rate', 12, 4)->nullable();
            $table->string('reason', 500);
            $table->timestamp('returned_at');
            $table->foreignId('recorded_by')->nullable()->constrained('users')->nullOnDelete();
            // A double tap is the same return.
            $table->string('client_token', 64)->nullable();
            $table->timestamp('reversed_at')->nullable();
            $table->foreignId('reversed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->string('reversal_reason', 500)->nullable();
            $table->timestamps();
            $table->softDeletes();
        });

        DB::statement("ALTER TABLE purchase_order_returns
            ADD CONSTRAINT purchase_order_returns_currency_check CHECK (currency IN ('LYD', 'USD'))");
        DB::statement('ALTER TABLE purchase_order_returns
            ADD CONSTRAINT purchase_order_returns_refund_not_negative CHECK (refund_amount >= 0)');
        DB::statement('ALTER TABLE purchase_order_returns
            ADD CONSTRAINT purchase_order_returns_reversal_is_whole
            CHECK ((reversed_at IS NULL) = (reversal_reason IS NULL))');
        DB::statement('CREATE UNIQUE INDEX purchase_order_returns_token_once
            ON purchase_order_returns (purchase_order_id, client_token)
            WHERE client_token IS NOT NULL');

        Schema::create('purchase_order_return_items', function (Blueprint $table) {
            $table->id();
            $table->foreignId('purchase_order_return_id')
                ->constrained('purchase_order_returns')->cascadeOnDelete();
            $table->foreignId('purchase_order_item_id')->constrained('purchase_order_items');
            $table->foreignId('stock_item_id')->constrained('stock_items');
            $table->decimal('quantity', 14, 3);
            // What the server computed, frozen.
            $table->decimal('unit_price', 14, 4);
            $table->decimal('unit_cost_share', 14, 4);
            // This line's part of the refund.
            $table->decimal('refund_amount', 14, 2);
            // Dinars.
            $table->decimal('stock_value', 14, 2);
            // The `purchase_arrival` movement whose layers were drawn on.
            $table->foreignId('arrival_movement_id')->constrained('stock_movements');
            // The `purchase_return` movement; empty until it is written.
            $table->foreignId('stock_movement_id')->nullable()->constrained('stock_movements');
            $table->timestamps();
            $table->softDeletes();
        });

        DB::statement('ALTER TABLE purchase_order_return_items
            ADD CONSTRAINT purchase_order_return_items_quantity_positive CHECK (quantity > 0)');
    }

    public function down(): void
    {
        Schema::dropIfExists('purchase_order_return_items');
        Schema::dropIfExists('purchase_order_returns');
    }
};
