<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\InstantPriceAcknowledgement;
use App\Domain\Order\Models\InstantPriceRevision;
use Carbon\CarbonInterface;
use Illuminate\Support\Collection;

/**
 * The prices an employee last saw, product by product — what the home screen compares the
 * current prices against (INSTANT-PRICES-HANDOVER.md §4.4; spec §5.4).
 *
 * The later of two revisions:
 *
 * 1. the newest one they confirmed reading («تم الاطلاع على السعر الجديد»);
 * 2. the one standing when they joined — so whoever was here before a change sees it struck,
 *    and whoever joined after it starts from the current price (owner's decision 3). Someone who
 *    predates the whole history starts from its initial revision.
 *
 * None at all means the product reached the counter after they joined without them reading it:
 * to them the whole product is new.
 */
final class InstantPriceBaseline
{
    /**
     * @param  list<int>  $productIds
     * @return array<int, InstantPriceRevision> keyed by product id; absent when there is none
     */
    public function forUser(User $user, array $productIds): array
    {
        if ($productIds === []) {
            return [];
        }

        $revisions = InstantPriceRevision::query()
            ->whereIn('product_id', $productIds)
            ->orderBy('id')
            ->get()
            ->groupBy('product_id');

        $acknowledged = InstantPriceAcknowledgement::query()
            ->where('user_id', $user->getKey())
            ->whereIn('product_id', $productIds)
            ->groupBy('product_id')
            ->selectRaw('product_id, max(instant_price_revision_id) as revision_id')
            ->pluck('revision_id', 'product_id')
            ->map(fn ($id): int => (int) $id)
            ->all();

        $baselines = [];

        foreach ($revisions as $productId => $history) {
            $baseline = $this->pick($history, $acknowledged[$productId] ?? null, $user->created_at);

            if ($baseline !== null) {
                $baselines[(int) $productId] = $baseline;
            }
        }

        return $baselines;
    }

    /**
     * The baseline within one product's history, oldest first.
     *
     * @param  Collection<int, InstantPriceRevision>  $history
     * @param  int|null  $acknowledgedId  the newest revision they confirmed reading
     * @param  CarbonInterface|null  $joined  when their account was made
     */
    public function pick(Collection $history, ?int $acknowledgedId, ?CarbonInterface $joined): ?InstantPriceRevision
    {
        $atJoining = $joined === null ? null : $history->last(fn (InstantPriceRevision $revision): bool => $revision->created_at !== null && $revision->created_at->lte($joined));

        if ($atJoining === null && $history->first()?->is_initial === true) {
            $atJoining = $history->first();
        }

        $read = $acknowledgedId === null ? null : $history->firstWhere('id', $acknowledgedId);

        return collect([$atJoining, $read])->filter()->sortBy('id')->last();
    }
}
