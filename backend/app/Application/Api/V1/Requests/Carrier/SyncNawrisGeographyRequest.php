<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\Carrier;

use Illuminate\Foundation\Http\FormRequest;

/**
 * Start a Nawris geography sync. The permission is on the route (`cities.manage`).
 */
class SyncNawrisGeographyRequest extends FormRequest
{
    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            /** `1` compares only: the run reports what it would change and writes nothing. */
            'dry_run' => ['sometimes', 'boolean'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'dry_run.boolean' => 'قيمة التجربة غير صالحة',
        ];
    }
}
