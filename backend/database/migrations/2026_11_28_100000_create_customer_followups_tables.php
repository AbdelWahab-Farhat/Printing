<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * «متابعة العملاء» — Docs/customers/CUSTOMER-FOLLOWUP-PLAN.md.
 *
 * - `customer_followups` is a task: one customer, one reason, one employee, one due day.
 * - `customer_followup_attempts` is one contact attempt and its outcome. It is the customer's
 *   follow-up log, kept apart from the notes (`comments`), which stay as they are.
 * - `customers.marketing_opt_out_at` is «لا يرغب بالتواصل»: no follow-up task, ever, until it is
 *   switched off.
 *
 * **One open task per customer** is a partial unique index, not a check in code: two runs, or two
 * employees, can never hold the same customer at once (D6).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('customer_followups', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('customer_id')->constrained('customers');
            // lapsed | delivered | callback — FollowupReason.
            $table->string('reason', 20);
            $table->foreignId('assignee_id')->constrained('users');
            // The business day (Tripoli) the task shows on. A «لم يرد» moves it to the next one.
            $table->date('due_on');
            // A callback's day as agreed with the customer, when an off day moved `due_on`.
            $table->date('agreed_on')->nullable();
            // open | done | cancelled — FollowupStatus.
            $table->string('status', 20)->default('open');
            // The outcome that closed it (done), or why the system closed it (cancelled).
            $table->string('outcome', 30)->nullable();
            $table->string('cancel_reason', 30)->nullable();
            $table->unsignedSmallInteger('no_answer_count')->default(0);
            // The delivered order a post-delivery task is about.
            $table->foreignId('order_id')->nullable()->constrained('orders');
            $table->timestamp('closed_at')->nullable();
            $table->foreignId('closed_by')->nullable()->constrained('users');
            $table->timestamps();
            $table->softDeletes();

            $table->index(['assignee_id', 'status', 'due_on']);
            $table->index(['customer_id', 'created_at']);
            $table->index(['reason', 'created_at']);
        });

        DB::statement("CREATE UNIQUE INDEX customer_followups_one_open_per_customer ON customer_followups (customer_id) WHERE status = 'open' AND deleted_at IS NULL");
        DB::statement("ALTER TABLE customer_followups ADD CONSTRAINT customer_followups_reason_check CHECK (reason IN ('lapsed', 'delivered', 'callback'))");
        DB::statement("ALTER TABLE customer_followups ADD CONSTRAINT customer_followups_status_check CHECK (status IN ('open', 'done', 'cancelled'))");

        Schema::create('customer_followup_attempts', function (Blueprint $table): void {
            $table->id();
            $table->foreignId('customer_id')->constrained('customers');
            // Null when it was recorded from the customer page with no open task.
            $table->foreignId('followup_id')->nullable()->constrained('customer_followups');
            // The task's reason, copied so the log reads without the task. Null = from the page.
            $table->string('reason', 20)->nullable();
            $table->foreignId('user_id')->constrained('users');
            $table->string('outcome', 30);
            $table->text('note')->nullable();
            // The next contact agreed with the customer, when one was.
            $table->date('callback_on')->nullable();
            $table->timestamp('contacted_at');
            $table->timestamps();
            $table->softDeletes();

            $table->index(['customer_id', 'contacted_at']);
            $table->index(['user_id', 'contacted_at']);
        });

        Schema::table('customers', function (Blueprint $table): void {
            $table->timestamp('marketing_opt_out_at')->nullable();
            $table->foreignId('marketing_opt_out_by')->nullable()->constrained('users');
        });
    }

    public function down(): void
    {
        Schema::table('customers', function (Blueprint $table): void {
            $table->dropConstrainedForeignId('marketing_opt_out_by');
            $table->dropColumn('marketing_opt_out_at');
        });

        Schema::dropIfExists('customer_followup_attempts');
        Schema::dropIfExists('customer_followups');
    }
};
