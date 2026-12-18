<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\OrderBundle;

use Illuminate\Foundation\Http\FormRequest;

class UpdateOrderBundleRequest extends FormRequest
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
            'notes' => ['present', 'nullable', 'string', 'max:2000'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return ['notes' => 'الملاحظات'];
    }
}
