<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Audit\Contracts\HasAuditTrail;
use App\Domain\EmployeeWallet\Enums\EmployeeWalletMethod;
use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Exceptions\WithdrawalRequestIsPermanent;
use App\Domain\EmployeeWallet\Support\LibyanIban;
use App\Domain\Identity\Models\User;
use Database\Factories\EmployeeWithdrawalRequestFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * An employee asking for money from their wallet.
 *
 * Nothing moves until it is approved, and then `entry` is the withdrawal that paid it. While it is
 * pending its amount is reserved — read by `EmployeeWalletHolds`, stored nowhere.
 */
#[UseFactory(EmployeeWithdrawalRequestFactory::class)]
#[Fillable(['amount', 'bank_name', 'account_name', 'account_number', 'note'])]
class EmployeeWithdrawalRequest extends Model implements HasAuditTrail
{
    /** @use HasFactory<EmployeeWithdrawalRequestFactory> */
    use Auditable, HasFactory, SoftDeletes {
        Auditable::buildChanges as private changesInFull;
    }

    protected static function booted(): void
    {
        static::updating(function (self $request): void {
            if ($request->getOriginal('status') !== WithdrawalRequestStatus::Pending) {
                throw WithdrawalRequestIsPermanent::alreadyClosed();
            }
        });

        static::deleting(function (): never {
            throw WithdrawalRequestIsPermanent::cannotBeDeleted();
        });
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'amount' => 'decimal:2',
            'method' => EmployeeWalletMethod::class,
            'status' => WithdrawalRequestStatus::class,
            'decided_at' => 'datetime',
        ];
    }

    /**
     * The trail says where the money was to go without holding a number that could be paid.
     *
     * @return array<string, mixed>
     */
    protected function buildChanges(string $processingEvent): array
    {
        return LibyanIban::maskChanges($this->changesInFull($processingEvent), 'account_number');
    }

    public function isPending(): bool
    {
        return $this->status === WithdrawalRequestStatus::Pending;
    }

    /** Whether the payout was undone afterwards. The request stays approved: it was. */
    public function isPayoutReversed(): bool
    {
        return $this->status === WithdrawalRequestStatus::Approved && $this->entry?->isReversed() === true;
    }

    /**
     * Whose wallet.
     *
     * @return BelongsTo<User, $this>
     */
    public function employee(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id')->withTrashed();
    }

    /**
     * Who approved or refused it.
     *
     * @return BelongsTo<User, $this>
     */
    public function decider(): BelongsTo
    {
        return $this->belongsTo(User::class, 'decided_by')->withTrashed();
    }

    /**
     * The withdrawal that paid it.
     *
     * @return BelongsTo<EmployeeWalletEntry, $this>
     */
    public function entry(): BelongsTo
    {
        return $this->belongsTo(EmployeeWalletEntry::class, 'entry_id');
    }
}
