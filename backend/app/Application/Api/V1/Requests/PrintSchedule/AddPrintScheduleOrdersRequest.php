<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\PrintSchedule;

use Illuminate\Foundation\Http\FormRequest;

class AddPrintScheduleOrdersRequest extends FormRequest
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
            'version' => ['required', 'integer', 'min:1'],
            'order_ids' => ['required', 'array', 'min:1', 'max:100'],
            'order_ids.*' => ['required', 'integer', 'distinct'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return ['version' => 'الإصدار', 'order_ids' => 'الطلبيات', 'order_ids.*' => 'الطلبية'];
    }
}
