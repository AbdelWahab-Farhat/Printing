<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\PurchaseOrder\Enums\ReturnLossBearer;
use App\Domain\PurchaseOrder\Enums\ReturnRefundMode;
use App\Domain\Treasury\Enums\Currency;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * A hand-back of received goods to the vendor, and the money it settled. Spec:
 * Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md.
 *
 * **Undone by stamping, never by deleting.** A reversed return stays on the order's history
 * and stops counting.
 *
 * Every column is assigned by the Actions, never mass-assigned.
 */
class PurchaseOrderReturn extends Model
{
    use Auditable, SoftDeletes;

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'refund_mode' => ReturnRefundMode::class,
            'loss_borne_by' => ReturnLossBearer::class,
            'currency' => Currency::class,
            'refund_amount' => 'decimal:2',
            'stock_value' => 'decimal:2',
            'lost_value' => 'decimal:2',
            'fund_lost_value' => 'decimal:2',
            'rate' => 'decimal:4',
            'returned_at' => 'datetime',
            'reversed_at' => 'datetime',
        ];
    }

    public function isReversed(): bool
    {
        return $this->reversed_at !== null;
    }

    /**
     * @return BelongsTo<PurchaseOrder, $this>
     */
    public function purchaseOrder(): BelongsTo
    {
        return $this->belongsTo(PurchaseOrder::class);
    }

    /**
     * @return BelongsTo<Warehouse, $this>
     */
    public function warehouse(): BelongsTo
    {
        return $this->belongsTo(Warehouse::class);
    }

    /**
     * @return HasMany<PurchaseOrderReturnItem, $this>
     */
    public function items(): HasMany
    {
        return $this->hasMany(PurchaseOrderReturnItem::class);
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function recorder(): BelongsTo
    {
        return $this->belongsTo(User::class, 'recorded_by');
    }

    /**
     * The `return` row this document wrote on the vendor's account.
     *
     * @return HasOne<VendorPayment, $this>
     */
    public function vendorPayment(): HasOne
    {
        return $this->hasOne(VendorPayment::class, 'purchase_order_return_id');
    }
}
