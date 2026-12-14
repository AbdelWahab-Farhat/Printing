<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Catalog\Models\Product;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Exceptions\InstantPriceRevisionOutdated;
use App\Domain\Order\Models\InstantPriceAcknowledgement;
use App\Domain\Order\Models\InstantPriceRevision;
use Illuminate\Support\Facades\DB;

/**
 * «تم الاطلاع على السعر الجديد» — records that an employee read a product's current prices
 * (INSTANT-PRICES-HANDOVER.md §4.6; spec §6).
 *
 * Only the latest revision may be confirmed. The history is brought up to date first, so a
 * change made after the screen was drawn — even one nothing has recorded yet — refuses the
 * confirmation rather than letting it stand for prices the employee never saw.
 *
 * Idempotent: a second tap, or a retry after a timeout that had in fact succeeded, returns the
 * first record. The employee's row is locked so two taps cannot both pass the existence check.
 */
final class AcknowledgeInstantPrices
{
    public function __construct(private readonly RecordInstantPriceRevisions $record) {}

    /**
     * @throws InstantPriceRevisionOutdated
     */
    public function __invoke(User $user, Product $product, int $revisionId): InstantPriceAcknowledgement
    {
        ($this->record)();

        return DB::transaction(function () use ($user, $product, $revisionId): InstantPriceAcknowledgement {
            User::query()->whereKey($user->getKey())->lockForUpdate()->first();

            $latestId = InstantPriceRevision::query()->where('product_id', $product->getKey())->max('id');

            if ($latestId === null || (int) $latestId !== $revisionId) {
                throw InstantPriceRevisionOutdated::make();
            }

            $existing = InstantPriceAcknowledgement::query()
                ->where('user_id', $user->getKey())
                ->where('instant_price_revision_id', $revisionId)
                ->first();

            if ($existing !== null) {
                return $existing;
            }

            $acknowledgement = new InstantPriceAcknowledgement;
            $acknowledgement->forceFill([
                'user_id' => $user->getKey(),
                'product_id' => $product->getKey(),
                'instant_price_revision_id' => $revisionId,
                'acknowledged_at' => now(),
            ])->save();

            return $acknowledgement;
        });
    }
}
