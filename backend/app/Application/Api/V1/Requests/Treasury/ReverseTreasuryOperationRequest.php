<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\Treasury;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Treasury\Models\TreasuryOperation;
use Illuminate\Foundation\Http\FormRequest;

/**
 * Undoing a hand operation. `treasury.reverse` is the route's; an operation on a hand-kept
 * receivable also needs `treasury.receivables`, the grant that recorded it (TREASURY-DESIGN §٢٦).
 */
class ReverseTreasuryOperationRequest extends FormRequest
{
    public function authorize(): bool
    {
        $operation = $this->route('operation');

        if (! $operation instanceof TreasuryOperation || ! $operation->touchesReceivable()) {
            return true;
        }

        return (bool) $this->user()?->can(PermissionName::ManageReceivables->value);
    }

    public function rules(): array
    {
        return [
            'reason' => ['required', 'string', 'max:500'],
        ];
    }

    public function messages(): array
    {
        return ['reason.required' => 'سبب العكس مطلوب'];
    }

    public function attributes(): array
    {
        return ['reason' => 'سبب العكس'];
    }
}
