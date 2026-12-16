<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\PreviewMockup;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * The order the items should now appear in — the whole list, in one call. `distinct` matters:
 * the same id twice would leave the second write deciding the row's position.
 */
class ReorderPreviewMockupsRequest extends FormRequest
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
            'ids' => ['required', 'array', 'min:1', 'max:200'],
            'ids.*' => [
                'required', 'integer', 'distinct',
                Rule::exists('preview_mockups', 'id')->whereNull('deleted_at'),
            ],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'ids.required' => 'أرسل ترتيب الأصناف',
            'ids.*.distinct' => 'تكرّر صنف في الترتيب المُرسَل',
            'ids.*.exists' => 'أحد الأصناف في الترتيب غير موجود',
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return ['ids' => 'ترتيب الأصناف'];
    }
}
