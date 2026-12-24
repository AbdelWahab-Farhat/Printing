<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\EmployeeWallet;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * Paying a request. The amount and the method are the request's own, so they are not accepted here;
 * whether a receipt is needed depends on that method, so the withdrawal itself asks for it.
 */
class ApproveWithdrawalRequestRequest extends FormRequest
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
            'treasury_account_id' => [
                'nullable',
                'integer',
                Rule::exists('treasury_accounts', 'id')->whereNull('deleted_at'),
            ],

            'reference' => ['nullable', 'string', 'max:100'],

            'receipt' => [
                'nullable',
                'file',
                'mimetypes:'.implode(',', (array) config('media.payment_receipts.mimetypes')),
                'mimes:'.implode(',', (array) config('media.payment_receipts.mimes')),
                'max:'.config('media.payment_receipts.max_kilobytes'),
            ],

            'client_token' => ['nullable', 'string', 'max:64'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'treasury_account_id.exists' => 'الحساب غير موجود',
            'reference.max' => 'رقم المرجع طويل جداً',
            'receipt.file' => 'الواصل يجب أن يكون ملفاً',
            'receipt.mimetypes' => 'الواصل يجب أن يكون ملف PDF أو صورة',
            'receipt.mimes' => 'الواصل يجب أن يكون بصيغة PDF أو JPG أو PNG أو WEBP',
            'receipt.max' => 'حجم الواصل يجب ألا يتجاوز '.
                (int) (config('media.payment_receipts.max_kilobytes') / 1024).' ميجابايت',
            'client_token.max' => 'رمز الإرسال طويل جداً',
        ];
    }
}
