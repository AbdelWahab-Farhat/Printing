<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * What the fund's goods lost in a return, and who takes it: the fund or the company.
 *
 * Both null when the return holds none of the fund's goods, which is every return recorded before now.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('purchase_order_returns', function (Blueprint $table) {
            $table->string('loss_borne_by', 10)->nullable()->after('lost_value');
            // Dinars; below zero when the refund came to more than the goods cost.
            $table->decimal('fund_lost_value', 14, 2)->nullable()->after('loss_borne_by');
        });

        DB::statement("ALTER TABLE purchase_order_returns
            ADD CONSTRAINT purchase_order_returns_loss_borne_by_check
            CHECK (loss_borne_by IN ('fund', 'company'))");
    }

    public function down(): void
    {
        Schema::table('purchase_order_returns', function (Blueprint $table) {
            $table->dropColumn(['loss_borne_by', 'fund_lost_value']);
        });
    }
};
