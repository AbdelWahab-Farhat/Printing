<?php

declare(strict_types=1);

namespace App\Domain\Order\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Audit\Contracts\HasAuditTrail;
use App\Domain\Customer\Models\Customer;
use App\Domain\Identity\Models\User;
use Database\Factories\OrderBundleFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * One customer's orders that are placed, followed and shipped together.
 *
 * It stores no status and no money: both are derived from its orders. The code ('G' + id) and
 * the customer are set by the action that creates it, never mass-assigned.
 */
#[UseFactory(OrderBundleFactory::class)]
#[Fillable(['notes'])]
class OrderBundle extends Model implements HasAuditTrail
{
    /** @use HasFactory<OrderBundleFactory> */
    use Auditable, HasFactory, SoftDeletes;

    /**
     * @return BelongsTo<Customer, $this>
     */
    public function customer(): BelongsTo
    {
        return $this->belongsTo(Customer::class);
    }

    /**
     * @return HasMany<Order, $this>
     */
    public function orders(): HasMany
    {
        return $this->hasMany(Order::class, 'order_bundle_id');
    }

    /**
     * The same orders, narrowed to the columns a bundle's status counts and totals are read
     * from. What the bundles list eager-loads, so a page of bundles costs one query for all
     * their figures rather than a full order per row.
     *
     * @return HasMany<Order, $this>
     */
    public function orderFigures(): HasMany
    {
        return $this->hasMany(Order::class, 'order_bundle_id')->select([
            'id', 'order_bundle_id', 'status', 'grand_total', 'paid_amount',
            'written_off_amount', 'carrier_settled_amount',
        ]);
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    /**
     * The bundle's own history only. Its orders carry their own trails and are read through
     * the orders endpoints.
     *
     * @return array<string, list<int|string>>
     */
    public function auditTrailSubjects(): array
    {
        return [
            $this->getMorphClass() => [$this->getKey()],
        ];
    }
}
