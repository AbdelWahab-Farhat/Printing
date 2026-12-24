<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Audit\Contracts\HasAuditTrail;
use App\Domain\EmployeeWallet\Support\LibyanIban;
use App\Domain\Identity\Models\User;
use Database\Factories\EmployeeBankAccountFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

/** Where an employee wants their transfers sent. One each, and only its owner writes it. */
#[UseFactory(EmployeeBankAccountFactory::class)]
#[Fillable(['account_name', 'bank_name', 'iban'])]
class EmployeeBankAccount extends Model implements HasAuditTrail
{
    /** @use HasFactory<EmployeeBankAccountFactory> */
    use Auditable, HasFactory, SoftDeletes {
        Auditable::buildChanges as private changesInFull;
    }

    /**
     * The trail says that the account changed, by whom and when, without the number itself.
     *
     * @return array<string, mixed>
     */
    protected function buildChanges(string $processingEvent): array
    {
        return LibyanIban::maskChanges($this->changesInFull($processingEvent), 'iban');
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function employee(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id')->withTrashed();
    }
}
