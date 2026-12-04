<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\Followup;

use App\Domain\Followup\DTOs\FollowupAttemptData;
use App\Domain\Followup\Enums\FollowupOutcome;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * The outcome sheet: one of the seven answers, an optional note, and a next contact day.
 *
 * The shape is checked here; the rules that need the customer or the calendar (a day required
 * with «متابعة لاحقاً», refused with «غير مهتم», from tomorrow in Tripoli) are the action's.
 */
class RecordFollowupAttemptRequest extends FormRequest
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
            'outcome' => ['required', Rule::enum(FollowupOutcome::class)],
            'note' => ['nullable', 'string', 'max:2000'],
            'callback_on' => ['nullable', 'date_format:Y-m-d'],
            'order_id' => ['nullable', 'integer'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'outcome.required' => 'اختر نتيجة التواصل',
            'outcome.enum' => 'نتيجة التواصل غير معروفة',
            'note.max' => 'الملاحظة لا تتجاوز 2000 حرف',
            'callback_on.date_format' => 'تاريخ المتابعة غير صحيح',
        ];
    }

    public function toData(): FollowupAttemptData
    {
        return FollowupAttemptData::fromArray($this->validated());
    }
}
