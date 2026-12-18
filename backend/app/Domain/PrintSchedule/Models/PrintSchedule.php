<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Audit\Contracts\HasAuditTrail;
use App\Domain\Identity\Models\User;
use App\Domain\PrintSchedule\Enums\PrintScheduleStatus;
use Database\Factories\PrintScheduleFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * One print run: an ordered list of orders the press works through.
 *
 * While active its figures are computed live from the orders; at close they are frozen into
 * the `*_total` / `*_printed` columns, which stay null until then. Nothing is mass-assigned:
 * the actions set every column explicitly, under a lock on this row.
 */
#[Fillable([])]
#[UseFactory(PrintScheduleFactory::class)]
class PrintSchedule extends Model implements HasAuditTrail
{
    /** @use HasFactory<PrintScheduleFactory> */
    use Auditable, HasFactory, SoftDeletes;

    /** @return array<string, string> */
    protected function casts(): array
    {
        return [
            'status' => PrintScheduleStatus::class,
            'opened_at' => 'datetime',
            'closed_at' => 'datetime',
            'bags_total' => 'decimal:3',
            'bags_printed' => 'decimal:3',
            'kilos_total' => 'decimal:3',
            'kilos_printed' => 'decimal:3',
        ];
    }

    /** @return HasMany<PrintScheduleEntry, $this> */
    public function entries(): HasMany
    {
        return $this->hasMany(PrintScheduleEntry::class)->chaperone('schedule')->orderBy('position');
    }

    /** @return BelongsTo<User, $this> */
    public function opener(): BelongsTo
    {
        return $this->belongsTo(User::class, 'opened_by');
    }

    /** @return BelongsTo<User, $this> */
    public function closer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'closed_by');
    }

    /** @param  Builder<PrintSchedule>  $query */
    public function scopeActive(Builder $query): void
    {
        $query->where('status', PrintScheduleStatus::Active);
    }

    /** The next schedule number: one past the highest ever used, trashed schedules included. */
    public static function nextNumber(): int
    {
        return ((int) self::withTrashed()->max('number')) + 1;
    }

    /** Insert a new active schedule, number allocated here. Call inside the caller's transaction. */
    public static function openFor(User $actor): self
    {
        $schedule = new self;
        $schedule->forceFill([
            'number' => self::nextNumber(),
            'status' => PrintScheduleStatus::Active,
            'version' => 1,
            'opened_by' => $actor->getKey(),
            'opened_at' => now(),
        ])->save();

        return $schedule;
    }

    public function isActive(): bool
    {
        return $this->status === PrintScheduleStatus::Active;
    }

    /**
     * The schedule's own history plus its entries', so adding, moving and removing an order
     * shows in the schedule's trail.
     *
     * @return array<string, list<int|string>>
     */
    public function auditTrailSubjects(): array
    {
        return [
            $this->getMorphClass() => [$this->getKey()],
            (new PrintScheduleEntry)->getMorphClass() => $this->entries()->withTrashed()->pluck('id')->all(),
        ];
    }
}
