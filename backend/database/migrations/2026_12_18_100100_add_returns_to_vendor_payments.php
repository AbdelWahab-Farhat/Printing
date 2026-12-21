<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Two new `vendor_payments` types — Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md §9.
 *
 * - `return` — «مرتجع للمورد»: written by a purchase return, lowers what is owed, no money moves.
 *   It names its return and no drawer.
 * - `refund` — «استرداد من المورد»: the vendor's cash coming back into a drawer. It names an order
 *   and a drawer.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('vendor_payments', function (Blueprint $table) {
            $table->foreignId('purchase_order_return_id')->nullable()
                ->after('purchase_order_id')->constrained('purchase_order_returns');
        });

        DB::statement('ALTER TABLE vendor_payments DROP CONSTRAINT vendor_payments_shape');
        DB::statement("ALTER TABLE vendor_payments ADD CONSTRAINT vendor_payments_shape CHECK (
            (type = 'payment' AND method IS NOT NULL AND treasury_account_id IS NOT NULL AND reverses_payment_id IS NULL)
            OR (type = 'reversal' AND reverses_payment_id IS NOT NULL)
            OR (type IN ('opening_debt', 'credit') AND method IS NULL AND treasury_account_id IS NULL
                AND reverses_payment_id IS NULL)
            OR (type = 'return' AND method IS NULL AND treasury_account_id IS NULL
                AND reverses_payment_id IS NULL AND purchase_order_return_id IS NOT NULL)
            OR (type = 'refund' AND method IS NOT NULL AND treasury_account_id IS NOT NULL
                AND reverses_payment_id IS NULL AND purchase_order_id IS NOT NULL)
        )");

        // One `return` row per return: the database holds what PurchaseOrderReturn::vendorPayment() assumes.
        DB::statement("CREATE UNIQUE INDEX vendor_payments_one_per_return
            ON vendor_payments (purchase_order_return_id)
            WHERE type = 'return' AND deleted_at IS NULL");
    }

    /**
     * Refused while a return or a refund row exists: the old shape forbids them.
     */
    public function down(): void
    {
        if (DB::table('vendor_payments')->whereIn('type', ['return', 'refund'])->exists()) {
            throw new RuntimeException('مرتجعات الموردين مستعملة — لا يُرجَع هذا الترحيل وفيها حركات.');
        }

        DB::statement('DROP INDEX IF EXISTS vendor_payments_one_per_return');

        DB::statement('ALTER TABLE vendor_payments DROP CONSTRAINT vendor_payments_shape');
        DB::statement("ALTER TABLE vendor_payments ADD CONSTRAINT vendor_payments_shape CHECK (
            (type = 'payment' AND method IS NOT NULL AND treasury_account_id IS NOT NULL AND reverses_payment_id IS NULL)
            OR (type = 'reversal' AND reverses_payment_id IS NOT NULL)
            OR (type IN ('opening_debt', 'credit') AND method IS NULL AND treasury_account_id IS NULL
                AND reverses_payment_id IS NULL)
        )");

        Schema::table('vendor_payments', function (Blueprint $table) {
            $table->dropConstrainedForeignId('purchase_order_return_id');
        });
    }
};
