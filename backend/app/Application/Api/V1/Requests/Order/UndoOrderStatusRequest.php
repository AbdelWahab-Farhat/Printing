<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\Order;

use App\Domain\Order\Enums\OrderStatus;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

/**
 * «تراجع عن الحالة» — ORDER-STATUS-UNDO.md.
 *
 * - `reason` is required (decision ٣).
 * - `from_status` is the status the screen showed: if the order moved meanwhile, the undo is
 *   refused rather than taking back a step nobody looked at.
 * - `answers` carries the dialog's answers, keyed as the preview's questions are. Whether each
 *   one is present and acceptable is the domain's call, because only it knows which were asked.
 *
 * There is no destination: it is read from the order's timeline. The permission is on the route.
 */
class UndoOrderStatusRequest extends FormRequest
{
    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'reason' => ['required', 'string', 'max:1000'],
            'from_status' => ['required', 'string', Rule::enum(OrderStatus::class)],
            'answers' => ['sometimes', 'array'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return [
            'reason' => 'السبب',
            'from_status' => 'الحالة الحالية',
            'answers' => 'إجابات التراجع',
        ];
    }
}
