<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\InstantPrice;

use Illuminate\Foundation\Http\FormRequest;

/**
 * The home screen's instant-sale prices. Without `branch_id` the stock is read from the
 * employee's first selling branch.
 */
class InstantPriceBoardRequest extends FormRequest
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
            // One of the employee's selling branches — the one whose stock «متوفر» is read from.
            'branch_id' => ['nullable', 'integer'],
        ];
    }
}
