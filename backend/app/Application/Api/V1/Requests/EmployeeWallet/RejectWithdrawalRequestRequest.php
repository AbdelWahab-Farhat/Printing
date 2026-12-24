<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\EmployeeWallet;

use Illuminate\Foundation\Http\FormRequest;

/** Refusing a request. The employee reads the reason, so there has to be one. */
class RejectWithdrawalRequestRequest extends FormRequest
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
            'reason' => ['required', 'string', 'max:500'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'reason.required' => 'سبب الرفض مطلوب — يقرؤه الموظف',
            'reason.max' => 'السبب طويل جداً',
        ];
    }
}
