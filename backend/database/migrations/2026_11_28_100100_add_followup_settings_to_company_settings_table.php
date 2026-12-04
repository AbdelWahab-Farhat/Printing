<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * The follow-up numbers the admin edits on «إعدادات المتابعة», and the admin's wording of the three
 * follow-up messages (null = the built-in text in `CustomerMessage::defaultBody()`).
 *
 * Defaults are the plan's (CUSTOMER-FOLLOWUP-PLAN.md §3). A change takes effect from the next
 * morning's run; tasks already made are left alone.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('company_settings', function (Blueprint $table): void {
            $table->unsignedSmallInteger('followup_daily_quota')->default(5);
            $table->unsignedSmallInteger('followup_lapsed_days')->default(60);
            $table->unsignedSmallInteger('followup_delivered_after_days')->default(2);
            $table->unsignedSmallInteger('followup_lapsed_cooldown_days')->default(30);
            $table->unsignedSmallInteger('followup_not_interested_cooldown_days')->default(90);
            $table->unsignedSmallInteger('followup_delivered_cooldown_days')->default(3);
            $table->unsignedSmallInteger('followup_no_answer_tries')->default(3);
            $table->unsignedSmallInteger('followup_owner_days')->default(90);
            // ISO weekdays (1 = Monday … 7 = Sunday) with no tasks. Friday by default.
            $table->json('followup_off_days')->default('[5]');

            $table->text('followup_lapsed_message')->nullable();
            $table->text('followup_delivered_message')->nullable();
            $table->text('followup_callback_message')->nullable();
        });

        DB::statement('ALTER TABLE company_settings ADD CONSTRAINT company_settings_followup_no_answer_tries_check CHECK (followup_no_answer_tries >= 1)');
        DB::statement('ALTER TABLE company_settings ADD CONSTRAINT company_settings_followup_lapsed_days_check CHECK (followup_lapsed_days >= 1)');
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE company_settings DROP CONSTRAINT IF EXISTS company_settings_followup_no_answer_tries_check');
        DB::statement('ALTER TABLE company_settings DROP CONSTRAINT IF EXISTS company_settings_followup_lapsed_days_check');

        Schema::table('company_settings', function (Blueprint $table): void {
            $table->dropColumn([
                'followup_daily_quota',
                'followup_lapsed_days',
                'followup_delivered_after_days',
                'followup_lapsed_cooldown_days',
                'followup_not_interested_cooldown_days',
                'followup_delivered_cooldown_days',
                'followup_no_answer_tries',
                'followup_owner_days',
                'followup_off_days',
                'followup_lapsed_message',
                'followup_delivered_message',
                'followup_callback_message',
            ]);
        });
    }
};
