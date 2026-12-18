<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\PrintSchedule;

use Illuminate\Foundation\Http\FormRequest;

/**
 * Shape only: that the ids are exactly the schedule's entries is checked against the locked rows.
 */
class ReorderPrintScheduleRequest extends FormRequest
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
            'entry_ids' => ['required', 'array', 'list', 'min:1'],
            'entry_ids.*' => ['required', 'integer', 'distinct'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return ['version' => 'الإصدار', 'entry_ids' => 'الترتيب', 'entry_ids.*' => 'الطلبية'];
    }
}
