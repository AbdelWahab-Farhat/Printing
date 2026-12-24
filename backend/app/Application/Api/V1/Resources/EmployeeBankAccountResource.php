<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\EmployeeWallet\Models\EmployeeBankAccount;
use App\Domain\EmployeeWallet\Support\BankDetailsRule;
use App\Domain\Identity\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Where an employee's transfers go.
 *
 * @mixin EmployeeBankAccount
 */
class EmployeeBankAccountResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $reader = $request->user();

        return [
            'account_name' => $this->account_name,
            'bank_name' => $this->bank_name,
            /** Whole for the owner and for whoever pays, «LY83 •••• 0361» for other readers. */
            'iban' => BankDetailsRule::shown($reader instanceof User ? $reader : null, (int) $this->user_id, $this->iban),
        ];
    }
}
