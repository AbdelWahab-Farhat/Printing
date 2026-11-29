<?php

declare(strict_types=1);

namespace App\Domain\Order\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Actions\ManageOrderLines;
use App\Domain\Order\Enums\OrderStatus;
use Database\Factories\OrderLineEditFactory;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;
use LogicException;

/**
 * One line changed through "Manage order lines": who, when, in which status, and every figure that
 * moved with it — quantity, stock quantity, unit price, line total and the order's total.
 *
 * **Written once by {@see ManageOrderLines} and never edited.** Updating a row is refused
 * outright: a record of what somebody changed that could itself be changed would answer "who
 * changed this?" with whatever the last writer wanted. It soft deletes and is audited because every model
 * in `app/Domain/` is, and its creation lands in the order's history through
 * {@see Order::auditTrailSubjects()}.
 *
 * `old_grand_total` and `new_grand_total` are the order's total before and after the whole save
 * the row belongs to: one save that changes three lines writes three rows with the same pair.
 *
 * No column is fillable: the action forces each one, so no request can supply them.
 */
#[UseFactory(OrderLineEditFactory::class)]
class OrderLineEdit extends Model
{
    /** @use HasFactory<OrderLineEditFactory> */
    use Auditable, HasFactory, SoftDeletes;

    protected static function booted(): void
    {
        // Append-only: see the class docblock. A soft delete does not pass through here.
        static::updating(function (): never {
            throw new LogicException('An order line edit is a record and is never updated.');
        });
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'order_status' => OrderStatus::class,
            'old_quantity' => 'decimal:3',
            'new_quantity' => 'decimal:3',
            'old_stock_quantity' => 'decimal:3',
            'new_stock_quantity' => 'decimal:3',
            'old_unit_price' => 'decimal:3',
            'new_unit_price' => 'decimal:3',
            'old_line_total' => 'decimal:2',
            'new_line_total' => 'decimal:2',
            'old_grand_total' => 'decimal:2',
            'new_grand_total' => 'decimal:2',
        ];
    }

    /**
     * @return BelongsTo<Order, $this>
     */
    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class);
    }

    /**
     * The line, even after it was removed from the order — a removal does not unwrite the edit.
     *
     * @return BelongsTo<OrderItem, $this>
     */
    public function item(): BelongsTo
    {
        return $this->belongsTo(OrderItem::class, 'order_item_id')->withTrashed();
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
