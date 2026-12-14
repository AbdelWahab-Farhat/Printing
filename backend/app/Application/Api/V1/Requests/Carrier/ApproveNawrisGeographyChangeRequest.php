<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\Carrier;

use Illuminate\Foundation\Http\FormRequest;

/**
 * Approve a pending Nawris geography change. The permission is on the route (`cities.manage`).
 */
class ApproveNawrisGeographyChangeRequest extends FormRequest
{
    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            /** The name of the region to create; used only for a new area, and defaults to Nawris's name. */
            'name' => ['nullable', 'string', 'max:100'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'name.string' => 'اسم المنطقة غير صالح',
            'name.max' => 'اسم المنطقة يجب ألا يتجاوز 100 حرف',
        ];
    }
}
