<?php

declare(strict_types=1);

namespace App\Domain\Order\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Catalog\Models\Product;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Actions\RecordInstantPriceRevisions;
use App\Domain\Order\Support\InstantPriceSnapshot;
use Database\Factories\InstantPriceRevisionFactory;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * What the counter sold one product at, from `created_at` until the next revision
 * (INSTANT-PRICES-HANDOVER.md §4.1–§4.3).
 *
 * Written only by {@see RecordInstantPriceRevisions}, and only when the snapshot really differs
 * from the product's latest one. No column is fillable: the action forces each one.
 *
 * @property array{unit: string, sizes: list<array{id: int, label: string, width_cm: ?int, height_cm: ?int, price: string, tiered: bool}>} $snapshot
 */
#[UseFactory(InstantPriceRevisionFactory::class)]
class InstantPriceRevision extends Model
{
    /** @use HasFactory<InstantPriceRevisionFactory> */
    use Auditable, HasFactory, SoftDeletes;

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'snapshot' => 'array',
            'is_initial' => 'boolean',
        ];
    }

    public function prices(): InstantPriceSnapshot
    {
        return InstantPriceSnapshot::fromArray($this->snapshot);
    }

    /**
     * Only the latest revision of each of these products.
     *
     * @param  Builder<self>  $query
     * @param  list<int>  $productIds
     * @return Builder<self>
     */
    public function scopeLatestOf(Builder $query, array $productIds): Builder
    {
        return $query->whereIn('id', fn ($latest) => $latest
            ->selectRaw('max(id)')
            ->from('instant_price_revisions')
            ->whereNull('deleted_at')
            ->whereIn('product_id', $productIds)
            ->groupBy('product_id'));
    }

    /**
     * @return BelongsTo<Product, $this>
     */
    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function changer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'changed_by');
    }
}
