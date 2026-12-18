<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\PrintSchedule;

use Illuminate\Foundation\Http\FormRequest;

/**
 * A write that carries only the version the app last read (remove, close, roll over).
 */
class VersionedPrintScheduleRequest extends FormRequest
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
        return ['version' => ['required', 'integer', 'min:1']];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return ['version' => 'الإصدار'];
    }
}
