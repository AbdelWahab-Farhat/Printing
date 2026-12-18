<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\PrintSchedule;

use Illuminate\Foundation\Http\FormRequest;

class StorePrintScheduleRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * Existence is not checked here: the action locks the orders and answers a missing one with
     * the same 404 an attach to a bundle gives.
     *
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'order_ids' => ['required', 'array', 'min:1', 'max:100'],
            'order_ids.*' => ['required', 'integer', 'distinct'],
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
