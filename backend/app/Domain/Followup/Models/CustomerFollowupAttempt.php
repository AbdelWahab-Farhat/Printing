<?php

declare(strict_types=1);

namespace App\Domain\Followup\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Audit\Contracts\HasAuditTrail;
use App\Domain\Customer\Models\Customer;
use App\Domain\Followup\Enums\FollowupOutcome;
use App\Domain\Followup\Enums\FollowupReason;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\Order;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * One contact attempt and its outcome — a line of the customer's «سجل المتابعة».
 *
 * Written once and never edited: it is a record of what somebody said happened. Nothing is
 * fillable, and `user_id` is always the employee who recorded it.
 *
 * @property ?FollowupReason $reason
 * @property FollowupOutcome $outcome
 * @property ?CarbonImmutable $callback_on
 * @property CarbonImmutable $contacted_at
 */
class CustomerFollowupAttempt extends Model implements HasAuditTrail
{
    use Auditable, SoftDeletes;

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'reason' => FollowupReason::class,
            'outcome' => FollowupOutcome::class,
            'callback_on' => 'immutable_date',
            'contacted_at' => 'immutable_datetime',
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
     * @return BelongsTo<CustomerFollowup, $this>
     */
    public function followup(): BelongsTo
    {
        return $this->belongsTo(CustomerFollowup::class, 'followup_id');
    }

    /**
     * The order this «تم إنشاء طلب» names — the direct link (D11).
     *
     * @return BelongsTo<Order, $this>
     */
    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
