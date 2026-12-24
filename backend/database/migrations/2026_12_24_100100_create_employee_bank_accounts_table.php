<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Where an employee wants their transfers sent, so they type it once. One each, written by its
 * owner alone. A withdrawal request copies it rather than pointing here.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('employee_bank_accounts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->restrictOnDelete();
            $table->string('account_name', 150);
            $table->string('bank_name', 100);
            $table->string('iban', 34);
            $table->timestamps();
            $table->softDeletes()->index();
        });

        DB::statement(<<<'SQL'
            CREATE UNIQUE INDEX employee_bank_accounts_one_per_employee
            ON employee_bank_accounts (user_id)
            WHERE deleted_at IS NULL
        SQL);
    }

    public function down(): void
    {
        Schema::dropIfExists('employee_bank_accounts');
    }
};
