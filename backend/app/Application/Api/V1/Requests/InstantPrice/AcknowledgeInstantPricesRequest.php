<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\InstantPrice;

use Illuminate\Foundation\Http\FormRequest;

/**
 * «تم الاطلاع على السعر الجديد» for one product.
 */
class AcknowledgeInstantPricesRequest extends FormRequest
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
            // The `revision_id` of the prices the employee was shown. Refused with 409 when
            // the prices have changed since.
            'revision_id' => ['required', 'integer'],
        ];
    }
}
