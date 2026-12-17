<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Print schedules (Docs/print-schedule/PRINT-SCHEDULE-DESIGN.md): one active run of orders the
 * press works through, plus the closed ones as history.
 *
 * The totals on `print_schedules` and the `*_at_close` columns on entries are null while a
 * schedule is active (figures are computed live) and written once, at close. `version` is the
 * optimistic-lock counter every write checks. The partial unique index is what guarantees a
 * single active schedule even when two requests race.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('print_schedules', function (Blueprint $table) {
            $table->id();
            $table->unsignedInteger('number');
            $table->string('status', 10);
            $table->unsignedInteger('version')->default(1);
            $table->foreignId('opened_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('opened_at');
            $table->foreignId('closed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('closed_at')->nullable();
            $table->unsignedInteger('orders_total')->nullable();
            $table->unsignedInteger('orders_completed')->nullable();
            $table->unsignedInteger('carried_over_count')->nullable();
            $table->decimal('bags_total', 14, 3)->nullable();
            $table->decimal('bags_printed', 14, 3)->nullable();
            $table->decimal('kilos_total', 14, 3)->nullable();
            $table->decimal('kilos_printed', 14, 3)->nullable();
            $table->timestamps();
            $table->softDeletes()->index();
        });

        // Partial, like every unique index here (RULES.md section 10).
        DB::statement(
            'CREATE UNIQUE INDEX print_schedules_number_unique ON print_schedules (number) WHERE deleted_at IS NULL'
        );
        DB::statement(
            "CREATE UNIQUE INDEX print_schedules_one_active ON print_schedules ((status)) WHERE status = 'active' AND deleted_at IS NULL"
        );

        Schema::create('print_schedule_entries', function (Blueprint $table) {
            $table->id();
            $table->foreignId('print_schedule_id')->constrained('print_schedules')->cascadeOnDelete();
            $table->foreignId('order_id')->constrained('orders')->restrictOnDelete();
            // No unique here: a reorder rewrites positions in place, so two rows briefly share one.
            $table->unsignedInteger('position');
            $table->foreignId('carried_from_entry_id')->nullable()
                ->constrained('print_schedule_entries')->nullOnDelete();
            $table->foreignId('added_by')->nullable()->constrained('users')->nullOnDelete();
            $table->string('status_at_close', 30)->nullable();
            $table->boolean('completed_at_close')->nullable();
            $table->decimal('bags_at_close', 14, 3)->nullable();
            $table->decimal('kilos_at_close', 14, 3)->nullable();
            $table->boolean('carried_over')->default(false);
            $table->timestamps();
            $table->softDeletes()->index();

            $table->index('order_id');
        });

        DB::statement(
            'CREATE UNIQUE INDEX print_schedule_entries_schedule_order_unique '
            .'ON print_schedule_entries (print_schedule_id, order_id) WHERE deleted_at IS NULL'
        );
    }

    public function down(): void
    {
        Schema::dropIfExists('print_schedule_entries');
        Schema::dropIfExists('print_schedules');
    }
};
