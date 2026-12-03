<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * «متابعة العملاء» — two records the plan's decisions need (Docs/customers/CUSTOMER-FOLLOWUP-PLAN.md).
 *
 * - `customer_followup_days` — one row per working day the tasks were made: the settings that
 *   day's run used and the workers it covered. A later run the same day (a worker granted at noon,
 *   a missed morning) reuses those settings, so a quota raised at noon waits for tomorrow (D7,
 *   D14). It replaces a cache entry that a cache clear could lose.
 * - `customer_followup_moves` — every time a task changed hands, and whether it was already late
 *   then, so the board keeps a moved late task as the late work of the one it sat with (D9).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('customer_followup_days', function (Blueprint $table): void {
            $table->id();
            // The Tripoli business day.
            $table->date('day')->unique();
            // FollowupPolicy::toArray() as the day's first run read it.
            $table->json('policy');
            // The workers a run of this day has handed tasks to.
            $table->json('worker_ids');
            $table->timestamps();
        });

        Schema::create('customer_followup_moves', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('followup_id')->constrained('customer_followups');
            $table->foreignId('from_user_id')->constrained('users');
            $table->foreignId('to_user_id')->constrained('users');
            // Null when the system moved it (its holder lost the work grant).
            $table->foreignId('moved_by')->nullable()->constrained('users');
            // The task's due day, and the Tripoli day it moved: due before that day = it was
            // already late with the one it left.
            $table->date('due_on');
            $table->date('moved_on');
            $table->timestamp('moved_at');
            $table->timestamps();

            $table->index(['from_user_id', 'moved_on']);
            $table->index('followup_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('customer_followup_moves');
        Schema::dropIfExists('customer_followup_days');
    }
};
