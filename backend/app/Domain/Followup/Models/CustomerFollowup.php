<?php

declare(strict_types=1);

namespace App\Domain\Followup\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Audit\Contracts\HasAuditTrail;
use App\Domain\Customer\Models\Customer;
use App\Domain\Followup\Enums\FollowupCancelReason;
use App\Domain\Followup\Enums\FollowupOutcome;
use App\Domain\Followup\Enums\FollowupReason;
use App\Domain\Followup\Enums\FollowupStatus;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\Order;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * One follow-up task: a customer, a reason, an employee and the day it shows on.
 *
 * **Nothing is fillable.** Who holds a task, when it is due and how it closed are written by the
 * actions in this domain only (`forceFill`), so no request body can move a task onto somebody
 * else's list or close it under their name.
 *
 * @property FollowupReason $reason
 * @property FollowupStatus $status
 * @property ?FollowupOutcome $outcome
 * @property ?FollowupCancelReason $cancel_reason
 * @property CarbonImmutable $due_on
 * @property ?CarbonImmutable $agreed_on
 */
class CustomerFollowup extends Model implements HasAuditTrail
{
    use Auditable, SoftDeletes;

    protected $attributes = ['status' => 'open', 'no_answer_count' => 0];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'reason' => FollowupReason::class,
            'status' => FollowupStatus::class,
            'outcome' => FollowupOutcome::class,
            'cancel_reason' => FollowupCancelReason::class,
            'due_on' => 'immutable_date',
            'agreed_on' => 'immutable_date',
            'closed_at' => 'immutable_datetime',
            'no_answer_count' => 'integer',
        ];
    }

    /**
     * @return BelongsTo<Customer, $this>
     */
    public function customer(): BelongsTo
    {
        return $this->belongsTo(Customer::class);
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function assignee(): BelongsTo
    {
        return $this->belongsTo(User::class, 'assignee_id');
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function closer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'closed_by');
    }

    /**
     * The delivered order a post-delivery task is about.
     *
     * @return BelongsTo<Order, $this>
     */
    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }

    /**
     * @return HasMany<CustomerFollowupAttempt, $this>
     */
    public function attempts(): HasMany
    {
        return $this->hasMany(CustomerFollowupAttempt::class, 'followup_id');
    }

    /**
     * @param  Builder<self>  $query
     * @return Builder<self>
     */
    public function scopeOpen(Builder $query): Builder
    {
        return $query->where('status', FollowupStatus::Open->value);
    }

    public function isOpen(): bool
    {
        return $this->status === FollowupStatus::Open;
    }

    /** Whole business days past its due day, or 0 (D9). `$today` is a Tripoli date. */
    public function daysLate(string $today): int
    {
        if (! $this->isOpen()) {
            return 0;
        }

        $due = $this->due_on->toDateString();

        return $due < $today
            ? (int) CarbonImmutable::parse($due)->diffInDays(CarbonImmutable::parse($today))
            : 0;
    }
}
