<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\EmployeeWallet\Support\BankDetailsRule;
use App\Domain\EmployeeWallet\Support\OwnWalletRule;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * An employee asking for money from their wallet, for its owner and for finance alike. What differs
 * between the two is decided per reader: the account number, and which buttons work.
 *
 * @mixin EmployeeWithdrawalRequest
 */
class EmployeeWithdrawalRequestResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $reader = $request->user();
        $reader = $reader instanceof User ? $reader : null;
        $receipt = BankDetailsRule::receiptOf($this->entry, $reader);

        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'employee' => $this->whenLoaded('employee', fn (): ?array => $this->employee === null ? null : [
                'id' => $this->employee->id,
                'code' => $this->employee->employee_code,
                'name' => $this->employee->name,
                'phone' => $this->employee->phone,
            ]),

            'amount' => (string) $this->amount,
            'method' => $this->method->value,
            'method_label' => $this->method->label(),

            // A transfer only.
            'bank_name' => $this->bank_name,
            'account_name' => $this->account_name,
            /** Whole for the owner and for whoever pays, «LY83 •••• 0361» for other readers. */
            'account_number' => BankDetailsRule::shown($reader, (int) $this->user_id, $this->account_number),

            'note' => $this->note,

            'status' => $this->status->value,
            'status_label' => $this->status->label(),
            'rejection_reason' => $this->rejection_reason,

            'entry_id' => $this->entry_id,
            /** Paid, then the payment was undone. The status stays `approved`. */
            'is_payout_reversed' => $this->resource->isPayoutReversed(),

            /** A paid transfer's, for its owner and for whoever pays. */
            'has_receipt' => $receipt !== null,
            'receipt_is_image' => $receipt?->receiptIsImage() ?? false,
            'receipt_url' => $receipt?->receiptUrl(),
            'receipt_filename' => $receipt?->receipt_original_filename,

            // Finance's own reading: the employee is not told who decided.
            'decider' => $this->whenLoaded('decider', fn (): ?array => $this->decider === null ? null : [
                'id' => $this->decider->id,
                'name' => $this->decider->name,
            ]),
            'decided_at' => $this->decided_at?->toIso8601String(),
            'created_at' => $this->created_at?->toIso8601String(),

            'can_cancel' => $this->resource->isPending() && $reader?->getKey() === $this->user_id,
            'can_decide' => $this->canDecide($reader),
        ];
    }

    /** What puts «رفض» and «اعتماد وصرف» on the card. The service refuses the same cases itself. */
    private function canDecide(?User $reader): bool
    {
        return $reader !== null
            && $this->resource->isPending()
            && $reader->can(PermissionName::ApproveEmployeeWithdrawals->value)
            && OwnWalletRule::allows($reader, (int) $this->user_id);
    }
}
