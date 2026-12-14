<?php

declare(strict_types=1);

namespace App\Domain\Order\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Catalog\Models\Product;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Actions\AcknowledgeInstantPrices;
use Database\Factories\InstantPriceAcknowledgementFactory;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * «تم الاطلاع على السعر الجديد» — one employee confirmed reading one revision of a product's
 * instant-sale prices (INSTANT-PRICES-HANDOVER.md §4.6; spec §6).
 *
 * Written only by {@see AcknowledgeInstantPrices}. No column is fillable.
 */
#[UseFactory(InstantPriceAcknowledgementFactory::class)]
class InstantPriceAcknowledgement extends Model
{
    /** @use HasFactory<InstantPriceAcknowledgementFactory> */
    use Auditable, HasFactory, SoftDeletes;

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'acknowledged_at' => 'datetime',
        ];
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * @return BelongsTo<Product, $this>
     */
    public function product(): BelongsTo
    {
        return $this->belongsTo(Product::class);
    }

    /**
     * @return BelongsTo<InstantPriceRevision, $this>
     */
    public function revision(): BelongsTo
    {
        return $this->belongsTo(InstantPriceRevision::class, 'instant_price_revision_id');
    }
}
