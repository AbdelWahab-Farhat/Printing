<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Audit\Contracts\HasAuditTrail;
use Database\Factories\ExpenseCategoryFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * What an expense was for — rent, salaries, what Nawris kept.
 *
 * A table rather than an enum because the owner adds to it. The ones code relies on carry a
 * `code` (`carrier_fee`, `advance`) and are found by it, never by a name somebody can retype.
 *
 * وله تاريخُه على بابه — `GET /treasury/expense-categories/{category}/logs`: من غيّر الاسم ومن
 * أطفأه.
 */
#[UseFactory(ExpenseCategoryFactory::class)]
#[Fillable(['name', 'requires_employee', 'is_active', 'sort_order', 'counts_in_profit'])]
class ExpenseCategory extends Model implements HasAuditTrail
{
    /** @use HasFactory<ExpenseCategoryFactory> */
    use Auditable, HasFactory, SoftDeletes;

    public const CARRIER_FEE = 'carrier_fee';

    public const ADVANCE = 'advance';

    /** «عمولة الدفع الإلكتروني» — what EzonePay kept of a top-up, or of a payout. CUSTOMER-WALLET §٥. */
    public const ONLINE_PAYMENT_FEE = 'online_payment_fee';

    /** «رواتب» — اختيارُها على «مستحق» يقترح راتب الموظف. EMPLOYEE-WALLET-DESIGN §٩ س٣. */
    public const SALARY = 'salary';

    /** «أجرة المصمم» — ما يدخل محفظة المصمم عند اعتماد تذكرته. SERVICE-PAY-DESIGN §٤. */
    public const DESIGN_PAY = 'design_pay';

    /**
     * «إيرادات وتعويضات أخرى» — the income category «تسجيل دين لنا» names when no other party takes
     * the other side. TREASURY-DESIGN §٢٦.
     */
    public const OTHER_INCOME = 'other_income';

    /** What every category was until §٢٦, and what an expense must name. */
    public const KIND_EXPENSE = 'expense';

    /** What «تسجيل دين لنا» names: the party owes us, and the shop earned it. */
    public const KIND_INCOME = 'income';

    /**
     * The categories that never come off net profit: courier fees are already in gross profit as
     * the delivery cost, and an advance is a loan. The switch stays off on them.
     */
    public const NEVER_IN_PROFIT = [self::CARRIER_FEE, self::ADVANCE];

    /** التصنيفان النظاميان اللذان يُكتب بهما مستحقٌّ في محفظة موظف. */
    public const FOR_EMPLOYEE_WALLETS = [self::SALARY, self::DESIGN_PAY];

    protected $table = 'treasury_expense_categories';

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'requires_employee' => 'boolean',
            'is_active' => 'boolean',
            'sort_order' => 'integer',
            // A running cost that comes off net profit on the profit report.
            'counts_in_profit' => 'boolean',
        ];
    }

    public function isIncome(): bool
    {
        return $this->kind === self::KIND_INCOME;
    }

    /** Whether the profit-report switch must stay off on this category. */
    public function isNeverInProfit(): bool
    {
        return in_array($this->code, self::NEVER_IN_PROFIT, true);
    }

    public function isSystem(): bool
    {
        return $this->code !== null;
    }
}
