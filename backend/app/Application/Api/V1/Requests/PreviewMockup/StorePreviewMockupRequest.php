<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\PreviewMockup;

use App\Domain\Preview\Models\PreviewMockup;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Validator;

class StorePreviewMockupRequest extends FormRequest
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
        $required = $this->requiredRule();

        $margin = [$required, 'numeric', 'min:0', 'max:500'];
        // At least one stored decimal (0.1): anything smaller would round to 0.0.
        $size = [$required, 'numeric', 'gte:0.1', 'max:500'];
        $face = [$required, 'numeric', 'between:0,1'];

        return [
            'image' => [
                'required',
                'file',
                // Magic bytes, not the extension or the client's Content-Type header. `svg` is
                // absent and must stay absent: an SVG served from our own origin is stored XSS.
                'mimetypes:image/jpeg,image/png,image/webp',
                'mimes:jpg,jpeg,png,webp',
                'max:5120',
            ],

            'name' => [
                $required, 'string', 'max:120',
                Rule::unique('preview_mockups', 'name')
                    ->whereNull('deleted_at')
                    ->ignore($this->currentMockup()?->id),
            ],

            'width_cm' => $size,
            'height_cm' => $size,

            'margin_top_cm' => $margin,
            'margin_bottom_cm' => $margin,
            'margin_start_cm' => $margin,
            'margin_end_cm' => $margin,

            'face_left' => $face,
            'face_top' => $face,
            'face_right' => $face,
            'face_bottom' => $face,

            'sort_order' => ['nullable', 'integer', 'min:0', 'max:9999'],
            'is_active' => ['nullable', 'boolean'],
        ];
    }

    /**
     * The cross-field rules. **A field not sent falls back to the stored value** (there is none
     * on create), so a partial update is judged against the row it will become.
     */
    public function after(): array
    {
        return [function (Validator $validator): void {
            $this->printableMustExist($validator, 'width_cm', 'margin_start_cm', 'margin_end_cm',
                'margin_start_cm', 'الهوامش أكبر من عرض المنتج');
            $this->printableMustExist($validator, 'height_cm', 'margin_top_cm', 'margin_bottom_cm',
                'margin_top_cm', 'الهوامش أكبر من ارتفاع المنتج');

            $this->faceMustBeNonEmpty($validator, 'face_left', 'face_right', 'face_right');
            $this->faceMustBeNonEmpty($validator, 'face_top', 'face_bottom', 'face_bottom');
        }];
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
            'name.unique' => 'يوجد صنف بهذا الاسم',
            'face_left.between' => 'إطار وجه المنتج غير صالح',
            'face_top.between' => 'إطار وجه المنتج غير صالح',
            'face_right.between' => 'إطار وجه المنتج غير صالح',
            'face_bottom.between' => 'إطار وجه المنتج غير صالح',
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return [
            'image' => 'صورة الصنف',
            'name' => 'اسم الصنف',
            'width_cm' => 'العرض',
            'height_cm' => 'الارتفاع',
            'margin_top_cm' => 'الهامش العلوي',
            'margin_bottom_cm' => 'الهامش السفلي',
            'margin_start_cm' => 'الهامش الأيمن',
            'margin_end_cm' => 'الهامش الأيسر',
            'face_left' => 'إطار وجه المنتج',
            'face_top' => 'إطار وجه المنتج',
            'face_right' => 'إطار وجه المنتج',
            'face_bottom' => 'إطار وجه المنتج',
            'sort_order' => 'الترتيب',
            'is_active' => 'مفعّل',
        ];
    }

    /** `required` on create; on update a field left out is left alone. */
    protected function requiredRule(): string
    {
        return 'required';
    }

    /** The row being edited, or null on create. */
    protected function currentMockup(): ?PreviewMockup
    {
        return null;
    }

    private function number(string $field): ?float
    {
        $value = $this->input($field, $this->currentMockup()?->{$field});

        if (! is_numeric($value)) {
            return null;
        }

        // Compare what will be stored: faces keep 4 decimals, sizes and margins 1.
        return round((float) $value, str_starts_with($field, 'face_') ? 4 : 1);
    }

    private function printableMustExist(
        Validator $validator,
        string $size,
        string $marginA,
        string $marginB,
        string $errorField,
        string $message,
    ): void {
        if ($validator->errors()->hasAny([$size, $marginA, $marginB])) {
            return;
        }

        [$total, $a, $b] = [$this->number($size), $this->number($marginA), $this->number($marginB)];

        if ($total !== null && $a !== null && $b !== null && $total - $a - $b <= 0) {
            $validator->errors()->add($errorField, $message);
        }
    }

    private function faceMustBeNonEmpty(Validator $validator, string $low, string $high, string $errorField): void
    {
        if ($validator->errors()->hasAny([$low, $high])) {
            return;
        }

        [$a, $b] = [$this->number($low), $this->number($high)];

        if ($a !== null && $b !== null && $a >= $b) {
            $validator->errors()->add($errorField, 'إطار وجه المنتج غير صالح');
        }
    }
}
