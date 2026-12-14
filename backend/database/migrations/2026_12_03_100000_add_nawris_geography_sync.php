<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Keeping our cities and regions in step with Nawris's own lists.
 *
 * **The remote id is stored next to the name, not instead of it.** `nawris_government_id` and
 * `nawris_area_id` hold the *name* dispatch must send, and that name is what Nawris renames. Their
 * number is the one thing that survives a rename, so it is what lets a nightly run tell "renamed"
 * from "gone, and something else appeared".
 *
 * **Runs are a plain log; changes are a review queue.** A change is soft-deleted rather than
 * removed, and only one *pending* change per fingerprint may exist. Decided rows are history and
 * may share a fingerprint; the sync itself never raises a rejected fingerprint again, so Nawris
 * disagreeing night after night does not bring a rejected proposal back.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('cities', function (Blueprint $table) {
            $table->string('nawris_government_remote_id', 40)->nullable()->after('nawris_government_id');
        });

        Schema::table('regions', function (Blueprint $table) {
            $table->string('nawris_area_remote_id', 40)->nullable()->after('nawris_area_id');
        });

        Schema::create('nawris_geography_runs', function (Blueprint $table) {
            $table->id();
            $table->string('trigger', 16);
            $table->boolean('dry_run')->default(false);
            $table->foreignId('user_id')->nullable()->constrained('users');
            $table->string('status', 16);
            $table->json('report')->nullable();
            $table->string('error', 500)->nullable();
            $table->timestamp('started_at');
            $table->timestamp('finished_at')->nullable();
            $table->timestamps();

            $table->index(['dry_run', 'status', 'id']);
        });

        Schema::create('nawris_geography_changes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('run_id')->constrained('nawris_geography_runs');
            $table->string('kind', 32);
            $table->string('status', 16);
            $table->foreignId('city_id')->nullable()->constrained('cities');
            $table->foreignId('region_id')->nullable()->constrained('regions');
            $table->string('old_name')->nullable();
            $table->string('new_name')->nullable();
            $table->string('old_remote_id', 40)->nullable();
            $table->string('new_remote_id', 40)->nullable();
            // Orders still editable and not yet sent that use the disappeared city or region.
            $table->unsignedInteger('affected_orders')->default(0);
            $table->string('fingerprint', 64);
            $table->foreignId('decided_by')->nullable()->constrained('users');
            $table->timestamp('decided_at')->nullable();
            $table->timestamps();
            $table->softDeletes()->index();

            $table->index(['status', 'id']);
        });

        // Partial, like every unique index in this schema. Only a change still waiting for a
        // decision is unique: decided ones are history and may repeat.
        DB::statement(
            "CREATE UNIQUE INDEX nawris_geography_changes_pending_fingerprint_unique ON nawris_geography_changes (fingerprint) WHERE status = 'pending' AND deleted_at IS NULL"
        );
    }

    public function down(): void
    {
        Schema::dropIfExists('nawris_geography_changes');
        Schema::dropIfExists('nawris_geography_runs');

        Schema::table('regions', function (Blueprint $table) {
            $table->dropColumn('nawris_area_remote_id');
        });

        Schema::table('cities', function (Blueprint $table) {
            $table->dropColumn('nawris_government_remote_id');
        });
    }
};
