<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\Treasury;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Treasury\DTOs\OperationData;
use App\Domain\Treasury\Enums\OperationType;
use App\Domain\Treasury\Models\TreasuryAccount;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * One hand operation. Which fields it needs depends on its type, and so does who may send it:
 *
 * | type | needs | grant |
 * | --- | --- | --- |
 * | opening | to_account_id, amount, balance_side? (a receivable) | treasury.manage |
 * | deposit | to_account_id, amount | treasury.record |
 * | withdrawal | from_account_id, amount, notes | treasury.record |
 * | expense | from_account_id, amount, category_id (employee_id for «سلفة») | treasury.record |
 * | transfer | from_account_id, to_account_id, amount | treasury.record |
 * | exchange | from_account_id, to_account_id, two of amount · counter_amount · rate | treasury.record |
 * | adjustment | to_account_id (the account counted), counted_balance, notes, balance_side? (a receivable) | treasury.adjust |
 * | receivable_receipt | from_account_id (the party), to_account_id (money), amount, notes | treasury.receivables |
 * | receivable_payment | from_account_id (money), to_account_id (the party), amount, notes | treasury.receivables |
 * | receivable_charge | to_account_id (the party), from_account_id (another party) or category_id (income), amount, notes | treasury.receivables |
 * | receivable_credit | from_account_id (the party), to_account_id (another party) or category_id (expense), amount, notes | treasury.receivables |
 * | reclassification | from_account_id (money), to_account_id (the party), amount, notes, corrects_movement_id? | treasury.receivables |
 *
 * **And any older type that touches a hand-kept receivable** needs `treasury.receivables` on top
 * of its own grant: the receivable is the party's statement, and the grant is what guards it
 * (TREASURY-DESIGN §٢٦).
 */
class StoreTreasuryOperationRequest extends FormRequest
{
    /**
     * The grant turns on the body, so it is checked here rather than in route middleware — the
     * `ChangeOrderStatusRequest` arrangement. An unknown type is left to `rules()` to refuse.
     */
    public function authorize(): bool
    {
        $type = OperationType::tryFrom((string) $this->input('type'));

        $permission = match (true) {
            $type === null => null,
            $type->isReceivable() => PermissionName::ManageReceivables,
            $type === OperationType::Opening => PermissionName::ManageTreasury,
            $type === OperationType::Adjustment => PermissionName::AdjustTreasuryBalances,
            default => PermissionName::RecordTreasuryOperations,
        };

        if ($permission !== null && ! $this->user()?->can($permission->value)) {
            return false;
        }

        return ! $this->touchesReceivable() || (bool) $this->user()?->can(PermissionName::ManageReceivables->value);
    }

    /** Whether either account sent is a hand-kept receivable. Unknown ids are `rules()`'s to refuse. */
    private function touchesReceivable(): bool
    {
        $ids = array_values(array_filter(
            [$this->input('from_account_id'), $this->input('to_account_id')],
            fn (mixed $id) => is_numeric($id),
        ));

        return $ids !== [] && TreasuryAccount::query()
            ->whereKey(array_map('intval', $ids))
            ->get()
            ->contains(fn (TreasuryAccount $account) => $account->isReceivable());
    }

    public function rules(): array
    {
        $account = Rule::exists('treasury_accounts', 'id')->whereNull('deleted_at');

        return [
            'type' => ['required', Rule::in(array_map(
                fn (OperationType $type) => $type->value,
                OperationType::recordable(),
            ))],

            // خانتان عشريتان على الأكثر ودرهمٌ على الأقل: 0.001 كان يمرّ من `gt:0` ثم يُقرَّب إلى
            // صفر فيصطدم بقيد القاعدة ويخرج 500 بدل رسالة.
            // «صرف عملة» takes any two of amount · counter_amount · rate; that two arrived is the
            // Action's to check, once it knows which side is dollars.
            'amount' => [
                'exclude_if:type,adjustment',
                'required_unless:type,exchange',
                'nullable',
                'decimal:0,2',
                'min:0.01',
                'max:9999999999',
            ],
            'counter_amount' => [
                'exclude_unless:type,exchange',
                'nullable',
                'decimal:0,2',
                'min:0.01',
                'max:9999999999',
            ],
            // «صرف عملة», and an expense out of a dollar account: dinars per dollar, what it is
            // counted at in «المصاريف» (USD-ACCOUNTS §٨). Ignored on a dinar expense.
            'rate' => [
                'exclude_unless:type,exchange,expense',
                'nullable',
                'decimal:0,4',
                'min:0.0001',
                'max:99999999',
            ],

            // «تسجيل دين لنا» names another party here, or an income category instead.
            'from_account_id' => [
                'exclude_unless:type,withdrawal,expense,transfer,exchange,receivable_receipt,receivable_payment,receivable_charge,receivable_credit,reclassification',
                'required_unless:type,receivable_charge',
                'nullable',
                'integer',
                $account,
            ],
            // And «تسجيل دين علينا» another party here, or an expense category instead.
            'to_account_id' => [
                'exclude_unless:type,opening,deposit,transfer,exchange,adjustment,receivable_receipt,receivable_payment,receivable_charge,receivable_credit,reclassification',
                'required_unless:type,receivable_credit',
                'nullable',
                'integer',
                'different:from_account_id',
                $account,
            ],

            // Optional on the two receivable debts, where another party may take the other side;
            // that one of the two arrived is the Action's to check.
            'category_id' => [
                'exclude_unless:type,expense,receivable_charge,receivable_credit',
                'required_if:type,expense',
                'nullable',
                'integer',
                Rule::exists('treasury_expense_categories', 'id')->whereNull('deleted_at'),
            ],
            // موظّفٌ حُذف لا تُكتب له سلفة — صفُّه باقٍ في الجدول، فالحذفُ الناعم يُستثنى صراحة.
            'employee_id' => [
                'exclude_unless:type,expense',
                'nullable',
                'integer',
                Rule::exists('users', 'id')->whereNull('deleted_at'),
            ],

            // What was actually counted. Zero is a real answer — an empty drawer.
            'counted_balance' => [
                'exclude_unless:type,adjustment',
                'required',
                'decimal:0,2',
                'min:0',
                'max:9999999999',
            ],

            'occurred_at' => ['nullable', 'date', 'before_or_equal:now'],

            // An expense dated before the account's latest count is warned about, not refused;
            // the second send says the person read the warning and records it anyway.
            'confirm_before_count' => ['exclude_unless:type,expense', 'nullable', 'boolean'],

            // A count always says why. A withdrawal does too unless the owner switched that off in
            // «إعدادات المالية» — so that half is the Action's, which reads the setting.
            // Every receivable operation says why, too: the reason is what its statement is read for.
            'notes' => [
                'required_if:type,adjustment,receivable_receipt,receivable_payment,receivable_charge,receivable_credit,reclassification',
                'nullable',
                'string',
                'max:1000',
            ],

            // «تصحيح حركة مالية»: the line whose money really reached the party, when known.
            'corrects_movement_id' => [
                'exclude_unless:type,reclassification',
                'nullable',
                'integer',
                Rule::exists('treasury_movements', 'id')->whereNull('deleted_at'),
            ],

            // A receivable's opening or count: which way the figure runs — owed to us or by us.
            // Absent means we owe, as every payable's opening meant before §٢٦.
            'balance_side' => [
                'exclude_unless:type,opening,adjustment',
                'nullable',
                Rule::in([OperationData::OWED_TO_US, OperationData::WE_OWE]),
            ],

            // يولّده التطبيق قبل الإرسال: الضغطةُ الثانية بالرمز نفسه تُرجع العمليةَ الأولى.
            'client_token' => ['nullable', 'uuid'],
        ];
    }

    public function messages(): array
    {
        return [
            'type.required' => 'نوع العملية مطلوب',
            'type.in' => 'نوع العملية غير معروف',
            'amount.required_unless' => 'المبلغ مطلوب',
            'amount.decimal' => 'المبلغ رقمٌ بخانتين عشريتين على الأكثر',
            'amount.min' => 'المبلغ يجب أن يكون 0.01 على الأقل',
            'amount.max' => 'المبلغ أكبر من الحد المسموح',
            'counter_amount.decimal' => 'المبلغ رقمٌ بخانتين عشريتين على الأكثر',
            'counter_amount.min' => 'المبلغ يجب أن يكون 0.01 على الأقل',
            'counter_amount.max' => 'المبلغ أكبر من الحد المسموح',
            'rate.decimal' => 'السعر رقمٌ بأربع خانات عشرية على الأكثر',
            'rate.min' => 'السعر يجب أن يكون أكبر من صفر',
            'rate.max' => 'السعر أكبر من الحد المسموح',
            'from_account_id.required' => 'الحساب المسحوب منه مطلوب',
            'from_account_id.exists' => 'الحساب غير موجود',
            'to_account_id.required' => 'الحساب مطلوب',
            'to_account_id.exists' => 'الحساب غير موجود',
            'to_account_id.different' => 'لا يُحوَّل من حساب إلى نفسه',
            'category_id.required' => 'تصنيف المصروف مطلوب',
            'category_id.exists' => 'التصنيف غير موجود',
            'employee_id.exists' => 'الموظف غير موجود',
            'counted_balance.required' => 'الرصيد المعدود مطلوب',
            'counted_balance.decimal' => 'الرصيد المعدود رقمٌ بخانتين عشريتين على الأكثر',
            'counted_balance.min' => 'الرصيد المعدود لا يكون سالباً',
            'occurred_at.date' => 'التاريخ غير صحيح',
            'occurred_at.before_or_equal' => 'التاريخ لا يكون في المستقبل',
            'confirm_before_count.boolean' => 'قيمة التأكيد غير صحيحة',
            'notes.required_if' => 'السبب مطلوب لهذه العملية',
            'client_token.uuid' => 'رمز الإرسال غير صالح',
            'from_account_id.required_unless' => 'الحساب المسحوب منه مطلوب',
            'to_account_id.required_unless' => 'الحساب مطلوب',
            'category_id.required_if' => 'تصنيف المصروف مطلوب',
            'corrects_movement_id.exists' => 'الحركة المصحَّحة غير موجودة',
            'balance_side.in' => 'اتجاه الرصيد غير معروف',
        ];
    }

    public function attributes(): array
    {
        return [
            'type' => 'نوع العملية',
            'amount' => 'المبلغ',
            'counter_amount' => 'المبلغ المستلم',
            'rate' => 'السعر',
            'from_account_id' => 'من حساب',
            'to_account_id' => 'إلى حساب',
            'category_id' => 'تصنيف المصروف',
            'employee_id' => 'الموظف',
            'counted_balance' => 'الرصيد المعدود',
            'occurred_at' => 'التاريخ',
            'notes' => 'الملاحظات',
            'client_token' => 'رمز الإرسال',
            'corrects_movement_id' => 'الحركة المصحَّحة',
            'balance_side' => 'اتجاه الرصيد',
        ];
    }
}
