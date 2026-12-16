<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\PreviewMockup;

use Illuminate\Foundation\Http\FormRequest;

class ReplacePreviewMockupImageRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, array<int, mixed>>
     */
    public function rules(): array
    {
        return [
            'image' => [
                'required',
                'file',
                'mimetypes:image/jpeg,image/png,image/webp',
                'mimes:jpg,jpeg,png,webp',
                'max:5120',
            ],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'image.required' => 'صورة الصنف مطلوبة',
            'image.mimetypes' => 'الصورة يجب أن تكون JPG أو PNG أو WEBP',
            'image.mimes' => 'الصورة يجب أن تكون JPG أو PNG أو WEBP',
            'image.max' => 'حجم الصورة يجب ألا يتجاوز 5 ميغابايت',
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return ['image' => 'صورة الصنف'];
    }
}
