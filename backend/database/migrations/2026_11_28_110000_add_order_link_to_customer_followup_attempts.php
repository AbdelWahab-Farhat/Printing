<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * «متابعة العملاء» Part B — CUSTOMER-FOLLOWUP-PLAN.md D11–D13.
 *
 * - `customer_followup_attempts.order_id`: the order a «تم إنشاء طلب» names — the **direct** link.
 *   Kept on the attempt rather than on the order, so the orders table and its creation stay
 *   untouched. One order is linked once at most — a partial unique index says so (D13).
 * - `company_settings.followup_order_window_days`: how long after a contact an order still counts
 *   as «after contact», and how far back the order picker looks (D11, D12).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('customer_followup_attempts', function (Blueprint $table): void {
            $table->foreignId('order_id')->nullable()->constrained('orders');
        });

        DB::statement('CREATE UNIQUE INDEX customer_followup_attempts_one_link_per_order ON customer_followup_attempts (order_id) WHERE order_id IS NOT NULL AND deleted_at IS NULL');

        Schema::table('company_settings', function (Blueprint $table): void {
            $table->unsignedSmallInteger('followup_order_window_days')->default(14);
        });

        DB::statement('ALTER TABLE company_settings ADD CONSTRAINT company_settings_followup_order_window_days_check CHECK (followup_order_window_days >= 1)');
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE company_settings DROP CONSTRAINT IF EXISTS company_settings_followup_order_window_days_check');

        Schema::table('company_settings', function (Blueprint $table): void {
            $table->dropColumn('followup_order_window_days');
        });

        DB::statement('DROP INDEX IF EXISTS customer_followup_attempts_one_link_per_order');

        Schema::table('customer_followup_attempts', function (Blueprint $table): void {
            $table->dropConstrainedForeignId('order_id');
        });
    }
};
