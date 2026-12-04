<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\Followup;

use Illuminate\Foundation\Http\FormRequest;

/**
 * «إعدادات المتابعة». Send only what changes; every number has a sane range so a slip of the
 * thumb («500» for «5») is refused rather than handed to the morning run.
 */
class UpdateFollowupSettingsRequest extends FormRequest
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
            'daily_quota' => ['sometimes', 'integer', 'between:0,50'],
            'lapsed_days' => ['sometimes', 'integer', 'between:7,730'],
            'delivered_after_days' => ['sometimes', 'integer', 'between:0,30'],
            'lapsed_cooldown_days' => ['sometimes', 'integer', 'between:0,365'],
            'not_interested_cooldown_days' => ['sometimes', 'integer', 'between:0,730'],
            'delivered_cooldown_days' => ['sometimes', 'integer', 'between:0,60'],
            'no_answer_tries' => ['sometimes', 'integer', 'between:1,10'],
            'owner_days' => ['sometimes', 'integer', 'between:0,365'],
            'order_window_days' => ['sometimes', 'integer', 'between:1,60'],
            'off_days' => ['sometimes', 'array', 'max:6'],
            'off_days.*' => ['integer', 'between:1,7', 'distinct'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'daily_quota.between' => 'العدد اليومي بين 0 و50',
            'lapsed_days.between' => 'مدة الانقطاع بين 7 و730 يوماً',
            'delivered_after_days.between' => 'المتابعة بعد الاستلام بين 0 و30 يوماً',
            'lapsed_cooldown_days.between' => 'المدة بين 0 و365 يوماً',
            'not_interested_cooldown_days.between' => 'المدة بين 0 و730 يوماً',
            'delivered_cooldown_days.between' => 'المدة بين 0 و60 يوماً',
            'no_answer_tries.between' => 'محاولات «لم يرد» بين 1 و10',
            'owner_days.between' => 'المدة بين 0 و365 يوماً',
            'order_window_days.between' => 'المدة بين 1 و60 يوماً',
            'off_days.max' => 'لا بدّ من يوم عمل واحد على الأقل في الأسبوع',
            'off_days.*.between' => 'يوم العطلة غير صحيح',
            'off_days.*.distinct' => 'يوم العطلة مكرر',
        ];
    }
}
