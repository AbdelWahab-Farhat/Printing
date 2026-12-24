<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\EmployeeWallet;

use App\Application\Rules\LibyanIbanNumber;
use App\Domain\EmployeeWallet\Support\LibyanIban;
use Illuminate\Foundation\Http\FormRequest;

/** The account an employee keeps for their transfers. */
class SaveBankAccountRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /** Cleaned here, so what is checked is what is stored. */
    protected function prepareForValidation(): void
    {
        if (is_string($iban = $this->input('iban'))) {
            $this->merge(['iban' => LibyanIban::normalize($iban)]);
        }
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'account_name' => ['required', 'string', 'max:150'],
            'bank_name' => ['required', 'string', 'max:100'],
            'iban' => ['required', 'string', new LibyanIbanNumber],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'account_name.required' => 'اسم صاحب الحساب مطلوب',
            'account_name.max' => 'اسم صاحب الحساب طويل جداً',
            'bank_name.required' => 'اسم المصرف مطلوب',
            'bank_name.max' => 'اسم المصرف طويل جداً',
            'iban.required' => 'رقم الآيبان مطلوب',
        ];
    }
}
