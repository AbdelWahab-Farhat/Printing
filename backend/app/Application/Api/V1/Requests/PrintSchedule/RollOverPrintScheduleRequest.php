<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\PrintSchedule;

/**
 * The version plus the optional new orders that follow the carried ones.
 */
class RollOverPrintScheduleRequest extends VersionedPrintScheduleRequest
{
    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return parent::rules() + [
            'order_ids' => ['sometimes', 'array', 'max:100'],
            'order_ids.*' => ['required', 'integer', 'distinct'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return parent::attributes() + ['order_ids' => 'الطلبيات', 'order_ids.*' => 'الطلبية'];
    }
}
