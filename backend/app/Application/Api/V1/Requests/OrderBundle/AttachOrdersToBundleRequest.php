<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\OrderBundle;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class AttachOrdersToBundleRequest extends FormRequest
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
            'order_ids' => ['required', 'array', 'min:1', 'max:50'],
            'order_ids.*' => ['required', 'integer', 'distinct', Rule::exists('orders', 'id')->whereNull('deleted_at')],
            // The yes to joining orders moving from «استلام مكتب» to «إعادة إرسال» with the
            // bundle's address. Asked only when one would; see BundleResendNeedsConfirmation.
            'confirm_bundle_resend' => ['sometimes', 'boolean'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return ['order_ids' => 'الطلبيات', 'order_ids.*' => 'الطلبية'];
    }
}
