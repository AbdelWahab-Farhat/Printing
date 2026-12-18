<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Audit\Contracts\HasAuditTrail;
use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\Order;
use App\Domain\PrintSchedule\Support\PrintCompletion;
use Database\Factories\PrintScheduleEntryFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * One order's place in a schedule.
 *
 * The `*_at_close` columns are what the order looked like when the schedule closed; they stay
 * null while it is active. The order relation includes archived orders so a schedule still loads
 * after an order in it is soft-deleted.
 */
#[Fillable([])]
#[UseFactory(PrintScheduleEntryFactory::class)]
class PrintScheduleEntry extends Model implements HasAuditTrail
{
    /** @use HasFactory<PrintScheduleEntryFactory> */
    use Auditable, HasFactory, SoftDeletes;

    /** @return array<string, string> */
    protected function casts(): array
    {
        return [
            'completed_at_close' => 'boolean',
            'carried_over' => 'boolean',
            'bags_at_close' => 'decimal:3',
            'kilos_at_close' => 'decimal:3',
        ];
    }

    /** @return BelongsTo<PrintSchedule, $this> */
    public function schedule(): BelongsTo
    {
        return $this->belongsTo(PrintSchedule::class, 'print_schedule_id');
    }

    /** @return BelongsTo<Order, $this> */
    public function order(): BelongsTo
    {
        return $this->belongsTo(Order::class)->withTrashed();
    }

    /** @return BelongsTo<PrintScheduleEntry, $this> */
    public function carriedFrom(): BelongsTo
    {
        return $this->belongsTo(self::class, 'carried_from_entry_id');
    }

    /** @return BelongsTo<User, $this> */
    public function adder(): BelongsTo
    {
        return $this->belongsTo(User::class, 'added_by');
    }

    /**
     * Bags the press makes for this order: its printed piece lines, shortage excluded. Live, read
     * from the order's lines; a closed schedule uses `bags_at_close` instead.
     */
    public function liveBags(): string
    {
        return $this->livePrintQuantity(PricingUnit::Piece);
    }

    /** Kilos the press makes for this order: its printed kilogram lines. */
    public function liveKilos(): string
    {
        return $this->livePrintQuantity(PricingUnit::Kilogram);
    }

    /**
     * Whether the order has been printed: live while the schedule is active (not archived and in
     * a status that counts as printed), the frozen answer once it is closed. The schedule decides
     * which, so the entries must come through `PrintSchedule::entries()` (it sets the inverse
     * relation) and no query is added per entry.
     */
    public function isCompleted(): bool
    {
        if ($this->isFrozen()) {
            return (bool) $this->completed_at_close;
        }

        $order = $this->order;

        return $order !== null && ! $order->trashed() && PrintCompletion::countsAsPrinted($order->status);
    }

    /** Whether the schedule is closed, so this entry's frozen columns are the truth. */
    public function isFrozen(): bool
    {
        return ! $this->schedule->isActive();
    }

    /** Callers must eager-load what {@see PrintCompletion::printQuantity()} lists. */
    private function livePrintQuantity(PricingUnit $unit): string
    {
        return PrintCompletion::printQuantity($this->order, $unit);
    }

    /**
     * The entry's own history only; the schedule's trail already includes it.
     *
     * @return array<string, list<int|string>>
     */
    public function auditTrailSubjects(): array
    {
        return [$this->getMorphClass() => [$this->getKey()]];
    }
}
