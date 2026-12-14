<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\Treasury;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * «ترتيب الحسابات»: every account id, in the order the page should list them. Behind
 * `treasury.manage` in the route.
 */
class ReorderTreasuryAccountsRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'account_ids' => ['required', 'array', 'min:1', 'max:1000'],
            'account_ids.*' => [
                'integer',
                'distinct',
                Rule::exists('treasury_accounts', 'id')->whereNull('deleted_at'),
            ],
        ];
    }

    public function messages(): array
    {
        return [
            'account_ids.required' => 'الحسابات مطلوبة',
            'account_ids.array' => 'الحسابات قائمة',
            'account_ids.*.integer' => 'رقم الحساب غير صحيح',
            'account_ids.*.distinct' => 'الحساب مكرَّر في الترتيب',
            'account_ids.*.exists' => 'الحساب غير موجود',
        ];
    }
}
