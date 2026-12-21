<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\PurchaseOrder;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\PaymentMethod;
use App\Domain\PurchaseOrder\Enums\ReturnLossBearer;
use App\Domain\PurchaseOrder\Enums\ReturnRefundMode;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * Handing received goods back to the vendor. What each line may be, and what the money comes to,
 * are the domain's to say — see `CreatePurchaseReturn`; this checks the shape alone.
 */
class CreatePurchaseReturnRequest extends FormRequest
{
    /** Taking the vendor's cash in with the return is a vendor payment, so it needs that grant too. */
    public function authorize(): bool
    {
        return ! $this->has('cash_refund')
            || (bool) $this->user()?->can(PermissionName::RecordVendorPayments->value);
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'warehouse_id' => ['required', 'integer', 'exists:warehouses,id'],
            'lines' => ['required', 'array', 'min:1'],
            'lines.*.purchase_order_item_id' => ['required', 'integer'],
            'lines.*.quantity' => ['required', 'numeric', 'decimal:0,3', 'min:0', 'max:1000000000'],
            'refund_mode' => ['required', Rule::enum(ReturnRefundMode::class)],
            'amount' => ['nullable', 'required_if:refund_mode,custom', 'numeric', 'decimal:0,2', 'min:0.01', 'max:1000000000'],
            // Who takes the loss on the fund's goods. Absent: the fund.
            'loss_borne_by' => ['nullable', Rule::enum(ReturnLossBearer::class)],
            'reason' => ['required', 'string', 'min:3', 'max:500'],
            'returned_at' => ['nullable', 'date', 'before_or_equal:today'],
            'client_token' => ['nullable', 'string', 'max:64'],
            // The vendor's cash in the same step. Absent: it is recorded later, if at all.
            'cash_refund' => ['nullable', 'array:method,treasury_account_id,amount,reference'],
            // A vendor never refunds into a customer's wallet.
            'cash_refund.method' => ['required_with:cash_refund', Rule::enum(PaymentMethod::class)->except(PaymentMethod::Wallet)],
            'cash_refund.treasury_account_id' => [
                'required_with:cash_refund',
                'integer',
                Rule::exists('treasury_accounts', 'id')->whereNull('deleted_at'),
            ],
            'cash_refund.amount' => ['required_with:cash_refund', 'numeric', 'decimal:0,2', 'min:0.01', 'max:1000000000'],
            'cash_refund.reference' => ['nullable', 'string', 'max:100'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'warehouse_id.required' => 'المخزن مطلوب',
            'warehouse_id.exists' => 'المخزن غير موجود',
            'lines.required' => 'اختر كمية للإرجاع من بند واحد على الأقل',
            'lines.min' => 'اختر كمية للإرجاع من بند واحد على الأقل',
            'lines.*.quantity.required' => 'الكمية مطلوبة',
            'lines.*.quantity.numeric' => 'الكمية غير صحيحة',
            'lines.*.quantity.decimal' => 'الكمية غير صحيحة',
            'amount.decimal' => 'المبلغ غير صحيح',
            'lines.*.quantity.min' => 'الكمية لا تكون أقل من صفر',
            'refund_mode.required' => 'طريقة احتساب المبلغ مطلوبة',
            'amount.required_if' => 'المبلغ مطلوب',
            'amount.numeric' => 'المبلغ غير صحيح',
            'amount.min' => 'المبلغ يجب أن يكون أكبر من صفر',
            'loss_borne_by.enum' => 'الخسارة على الصندوق أو على الشركة فقط',
            'reason.required' => 'سبب الإرجاع مطلوب',
            'reason.min' => 'سبب الإرجاع قصير جداً',
            'reason.max' => 'سبب الإرجاع طويل جداً',
            'returned_at.before_or_equal' => 'لا يمكن تسجيل مرتجع بتاريخ مستقبلي',
            'cash_refund.method.required_with' => 'طريقة الاسترداد مطلوبة',
            'cash_refund.method.enum' => 'طريقة الاسترداد غير معروفة',
            'cash_refund.treasury_account_id.required_with' => 'اختر الدرج الذي دخل إليه المبلغ',
            'cash_refund.treasury_account_id.exists' => 'الدرج غير موجود',
            'cash_refund.amount.required_with' => 'المبلغ المسترد مطلوب',
            'cash_refund.amount.numeric' => 'المبلغ المسترد غير صحيح',
            'cash_refund.amount.decimal' => 'المبلغ المسترد غير صحيح',
            'cash_refund.amount.min' => 'المبلغ المسترد يجب أن يكون أكبر من صفر',
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return [
            'warehouse_id' => 'المخزن',
            'lines' => 'البنود',
            'refund_mode' => 'طريقة الاحتساب',
            'amount' => 'المبلغ',
            'loss_borne_by' => 'من يتحمّل الخسارة',
            'reason' => 'سبب الإرجاع',
            'returned_at' => 'تاريخ الإرجاع',
        ];
    }
}
