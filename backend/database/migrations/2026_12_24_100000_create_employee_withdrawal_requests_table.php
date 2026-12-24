<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * An employee asking for money from their wallet —
 * Docs/superpowers/specs/2026-12-24-employee-wallet-requests-design.md.
 *
 * Beside the ledger, never inside it: `employee_wallet_entries` holds only money that moved, and
 * asking moves none. An open request reserves its amount, which is read from here and stored
 * nowhere; paying it writes an ordinary withdrawal, and `entry_id` points at it.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('employee_withdrawal_requests', function (Blueprint $table) {
            $table->id();

            $table->foreignId('user_id')->constrained('users')->restrictOnDelete();

            $table->decimal('amount', 14, 2);

            $table->string('method', 20);

            // The request's own copy: editing the saved account later never changes where an
            // earlier request asked for its money to go.
            $table->string('bank_name', 100)->nullable();
            $table->string('account_name', 150)->nullable();
            $table->string('account_number', 50)->nullable();

            $table->string('note', 500)->nullable();

            $table->string('status', 20)->default('pending');

            $table->foreignId('decided_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('decided_at')->nullable();
            $table->string('rejection_reason', 500)->nullable();

            // The withdrawal that paid it.
            $table->foreignId('entry_id')->nullable()->unique()
                ->constrained('employee_wallet_entries')->restrictOnDelete();

            // Made by the app before it sends, so a second tap writes nothing: one for asking, one
            // for approving.
            $table->string('client_token', 64)->nullable();
            $table->string('decision_token', 64)->nullable();

            $table->timestamps();
            // Here because every model soft-deletes; the model itself refuses to use it.
            $table->softDeletes()->index();

            $table->index(['user_id', 'id']);
            $table->index(['status', 'id']);
        });

        DB::statement(<<<'SQL'
            ALTER TABLE employee_withdrawal_requests
            ADD CONSTRAINT employee_withdrawal_requests_amount_positive CHECK (amount > 0)
        SQL);

        // Cash or a transfer, nothing else, and only a transfer says where to.
        DB::statement(<<<'SQL'
            ALTER TABLE employee_withdrawal_requests
            ADD CONSTRAINT employee_withdrawal_requests_bank_details CHECK (
                (method = 'cash'
                    AND bank_name IS NULL AND account_name IS NULL AND account_number IS NULL)
                OR (method = 'bank_transfer'
                    AND bank_name IS NOT NULL AND account_name IS NOT NULL AND account_number IS NOT NULL)
            )
        SQL);

        // `decided_by` is left out: it goes null with a deleted account, and the decision stands.
        DB::statement(<<<'SQL'
            ALTER TABLE employee_withdrawal_requests
            ADD CONSTRAINT employee_withdrawal_requests_decision CHECK (
                (status IN ('pending', 'cancelled')
                    AND decided_at IS NULL AND rejection_reason IS NULL AND entry_id IS NULL)
                OR (status = 'approved'
                    AND decided_at IS NOT NULL AND rejection_reason IS NULL AND entry_id IS NOT NULL)
                OR (status = 'rejected'
                    AND decided_at IS NOT NULL AND rejection_reason IS NOT NULL AND entry_id IS NULL)
            )
        SQL);

        DB::statement(<<<'SQL'
            CREATE UNIQUE INDEX employee_withdrawal_requests_one_pending
            ON employee_withdrawal_requests (user_id)
            WHERE status = 'pending' AND deleted_at IS NULL
        SQL);

        DB::statement(<<<'SQL'
            CREATE UNIQUE INDEX employee_withdrawal_requests_client_token_unique
            ON employee_withdrawal_requests (user_id, client_token)
            WHERE client_token IS NOT NULL AND deleted_at IS NULL
        SQL);
    }

    public function down(): void
    {
        Schema::dropIfExists('employee_withdrawal_requests');
    }
};
