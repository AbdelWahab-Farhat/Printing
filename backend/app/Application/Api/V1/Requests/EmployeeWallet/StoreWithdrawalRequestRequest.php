<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\EmployeeWallet;

use App\Domain\EmployeeWallet\Enums\EmployeeWalletMethod;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/** An employee asking for money from their own wallet, in cash or by transfer. */
class StoreWithdrawalRequestRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'amount' => ['required', 'decimal:0,2', 'min:0.01', 'max:9999999999'],

            // Two of the office's four: a card and Libyana are for finance to choose.
            'method' => ['required', Rule::enum(EmployeeWalletMethod::class)->only(EmployeeWalletMethod::requestable())],

            // Where a transfer goes. Cash names no bank.
            'bank_name' => ['required_if:method,bank_transfer', 'prohibited_if:method,cash', 'nullable', 'string', 'max:100'],
            'account_name' => ['required_if:method,bank_transfer', 'prohibited_if:method,cash', 'nullable', 'string', 'max:150'],
            // An IBAN or the bank's own number: a one-off account may have either.
            'account_number' => ['required_if:method,bank_transfer', 'prohibited_if:method,cash', 'nullable', 'string', 'max:50'],

            'note' => ['nullable', 'string', 'max:500'],

            // Made by the app before it sends, so a second tap does not ask twice.
            'client_token' => ['nullable', 'string', 'max:64'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'amount.required' => 'المبلغ مطلوب',
            'amount.decimal' => 'المبلغ بخانتين عشريتين على الأكثر',
            'amount.min' => 'المبلغ يجب أن يكون أكبر من صفر',
            'amount.max' => 'المبلغ أكبر من الحد المسموح',
            'method.required' => 'طريقة الاستلام مطلوبة',
            'method.enum' => 'الاستلام كاش أو حوالة فقط',
            'bank_name.required_if' => 'اسم المصرف مطلوب للحوالة',
            'bank_name.prohibited_if' => 'الاستلام كاش لا يحتاج مصرفاً',
            'bank_name.max' => 'اسم المصرف طويل جداً',
            'account_name.required_if' => 'اسم صاحب الحساب مطلوب للحوالة',
            'account_name.prohibited_if' => 'الاستلام كاش لا يحتاج صاحب حساب',
            'account_name.max' => 'اسم صاحب الحساب طويل جداً',
            'account_number.required_if' => 'رقم الحساب مطلوب للحوالة',
            'account_number.prohibited_if' => 'الاستلام كاش لا يحتاج رقم حساب',
            'account_number.max' => 'رقم الحساب طويل جداً',
            'note.max' => 'الملاحظة طويلة جداً',
            'client_token.max' => 'رمز الإرسال طويل جداً',
        ];
    }
}
