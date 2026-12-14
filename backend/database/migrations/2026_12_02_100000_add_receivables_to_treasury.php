<?php

declare(strict_types=1);

use App\Domain\Identity\Enums\PermissionName;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Spatie\Permission\Models\Permission;
use Spatie\Permission\PermissionRegistrar;

/**
 * Receivables («الذمم المالية») and the order of the accounts — TREASURY-DESIGN §٢٦.
 *
 * **No account changes kind.** A `payable` account already runs both ways (−500 is 500 we owe,
 * +500 is 500 owed to us), so turning «التزام» into «ذمة مالية» is a new label and new rules, not
 * a data move: ids, movements, dates and balances stay exactly as they were.
 *
 * - `treasury_accounts.sort_order`: the hand order inside a kind. The default of each kind still
 *   comes first whatever its number. Backfilled default-first, then by name — today's order.
 * - `treasury_operations.corrects_movement_id`: the movement a «تصحيح حركة مالية» moves off.
 * - `treasury_expense_categories.kind`: `expense` or `income`. «تسجيل دين لنا» names an income
 *   category; every category so far is an expense. One income category is seeded.
 * - The operation shape CHECK takes the five receivable types.
 * - `treasury.receivables`, registered and granted to nobody.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('treasury_accounts', function ($table) {
            $table->unsignedInteger('sort_order')->default(0)->after('is_active');
        });

        DB::statement('UPDATE treasury_accounts SET sort_order = ranked.position
            FROM (
                SELECT id, ROW_NUMBER() OVER (PARTITION BY kind ORDER BY is_default DESC, name, id) AS position
                FROM treasury_accounts
            ) AS ranked
            WHERE treasury_accounts.id = ranked.id');

        Schema::table('treasury_operations', function ($table) {
            $table->foreignId('corrects_movement_id')->nullable()->after('reverses_operation_id')
                ->constrained('treasury_movements');
        });

        Schema::table('treasury_expense_categories', function ($table) {
            $table->string('kind', 10)->default('expense')->after('code');
        });

        DB::statement("ALTER TABLE treasury_expense_categories ADD CONSTRAINT treasury_expense_categories_kind_check
            CHECK (kind IN ('expense', 'income'))");

        DB::table('treasury_expense_categories')->insert([
            'name' => 'إيرادات وتعويضات أخرى',
            'code' => 'other_income',
            'kind' => 'income',
            'requires_employee' => false,
            'is_active' => true,
            'sort_order' => 1,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        DB::statement('ALTER TABLE treasury_operations DROP CONSTRAINT treasury_operations_shape');
        DB::statement("ALTER TABLE treasury_operations ADD CONSTRAINT treasury_operations_shape CHECK (
            {$this->shape()}
            OR (type IN ('receivable_receipt', 'receivable_payment', 'reclassification')
                AND from_account_id IS NOT NULL AND to_account_id IS NOT NULL
                AND from_account_id <> to_account_id)
            OR (type = 'receivable_charge' AND to_account_id IS NOT NULL
                AND ((from_account_id IS NOT NULL AND from_account_id <> to_account_id AND category_id IS NULL)
                    OR (from_account_id IS NULL AND category_id IS NOT NULL)))
            OR (type = 'receivable_credit' AND from_account_id IS NOT NULL
                AND ((to_account_id IS NOT NULL AND to_account_id <> from_account_id AND category_id IS NULL)
                    OR (to_account_id IS NULL AND category_id IS NOT NULL)))
        )");

        DB::statement("ALTER TABLE treasury_operations ADD CONSTRAINT treasury_operations_correction_shape
            CHECK (corrects_movement_id IS NULL OR type = 'reclassification')");

        Permission::findOrCreate(PermissionName::ManageReceivables->value, 'web');
        app(PermissionRegistrar::class)->forgetCachedPermissions();
    }

    public function down(): void
    {
        if (DB::table('treasury_operations')->whereIn('type', [
            'receivable_receipt', 'receivable_payment', 'receivable_charge', 'receivable_credit', 'reclassification',
        ])->exists()) {
            throw new RuntimeException('Receivable operations exist; reverse them before rolling back.');
        }

        Permission::query()
            ->where('name', PermissionName::ManageReceivables->value)
            ->where('guard_name', 'web')
            ->delete();
        app(PermissionRegistrar::class)->forgetCachedPermissions();

        DB::statement('ALTER TABLE treasury_operations DROP CONSTRAINT treasury_operations_correction_shape');
        DB::statement('ALTER TABLE treasury_operations DROP CONSTRAINT treasury_operations_shape');
        DB::statement("ALTER TABLE treasury_operations ADD CONSTRAINT treasury_operations_shape CHECK ({$this->shape()})");

        DB::table('treasury_expense_categories')->where('code', 'other_income')->delete();
        DB::statement('ALTER TABLE treasury_expense_categories DROP CONSTRAINT treasury_expense_categories_kind_check');

        Schema::table('treasury_expense_categories', function ($table) {
            $table->dropColumn('kind');
        });

        Schema::table('treasury_operations', function ($table) {
            $table->dropConstrainedForeignId('corrects_movement_id');
        });

        Schema::table('treasury_accounts', function ($table) {
            $table->dropColumn('sort_order');
        });
    }

    /** The shape CHECK as `2026_11_09_100000_open_treasury_accounts_to_dollars` left it. */
    private function shape(): string
    {
        return "(type = 'opening' AND (from_account_id IS NULL) <> (to_account_id IS NULL))
            OR (type = 'deposit' AND to_account_id IS NOT NULL AND from_account_id IS NULL)
            OR (type = 'withdrawal' AND from_account_id IS NOT NULL AND to_account_id IS NULL)
            OR (type IN ('expense', 'wallet_expense') AND from_account_id IS NOT NULL AND to_account_id IS NULL
                AND category_id IS NOT NULL)
            OR (type = 'transfer' AND from_account_id IS NOT NULL AND to_account_id IS NOT NULL
                AND from_account_id <> to_account_id)
            OR (type = 'exchange' AND from_account_id IS NOT NULL AND to_account_id IS NOT NULL
                AND from_account_id <> to_account_id AND counter_amount IS NOT NULL AND rate IS NOT NULL)
            OR (type = 'adjustment' AND (from_account_id IS NULL) <> (to_account_id IS NULL)
                AND system_balance IS NOT NULL AND counted_balance IS NOT NULL)
            OR (type = 'settlement' AND to_account_id IS NOT NULL AND order_id IS NOT NULL)";
    }
};
