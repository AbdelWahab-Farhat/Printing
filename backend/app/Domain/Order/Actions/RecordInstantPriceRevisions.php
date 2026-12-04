<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Audit\AuditService;
use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Catalog\CatalogService;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductPriceTier;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Events\InstantPricesChanged;
use App\Domain\Order\Models\InstantPriceRevision;
use App\Domain\Order\Support\InstantPriceSnapshot;
use App\Domain\Order\Support\InstantSaleEligibility;
use Carbon\CarbonInterface;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Brings the instant-sale price history up to date: a new revision for every eligible product
 * whose prices differ from its latest one (INSTANT-PRICES-HANDOVER.md §4.3).
 *
 * Run after every catalogue change and, as a safety net, before the home screen reads the
 * prices — a change made somewhere nothing announces (a stock item's unit, say) is still caught
 * the next time anyone looks.
 *
 * **The first run rebuilds history rather than starting it.** A product save deletes and
 * recreates its tiers, so the soft-deleted tiers are every past price with its real time. Each
 * save is found by clustering tier creation times, the prices standing at its end are read, and
 * a revision is written with that time and the tiers' creator. Nothing is invented: no time, no
 * author (spec §11). The first revision of each product is the initial one.
 *
 * One writer at a time, under a transaction-scoped advisory lock: two requests that both see a
 * change must not both write it.
 */
final class RecordInstantPriceRevisions
{
    private const LOCK = 'instant-price-revisions';

    /** Tiers created this close together belong to one save. */
    private const SAVE_GAP_SECONDS = 5;

    public function __construct(
        private readonly InstantSaleEligibility $eligibility,
        private readonly CatalogService $catalog,
        private readonly AuditService $audit,
    ) {}

    /**
     * @return list<int> the revisions written
     */
    public function __invoke(?int $actorId = null): array
    {
        if ($this->isUpToDate()) {
            return [];
        }

        return DB::transaction(function () use ($actorId): array {
            DB::select('SELECT pg_advisory_xact_lock(hashtext(?))', [self::LOCK]);

            $firstRun = ! InstantPriceRevision::withTrashed()->exists();
            $products = $this->eligibility->eligibleProducts();
            $latest = $this->latestRevisions($products);
            $written = [];
            $announced = [];

            foreach ($products as $product) {
                $current = InstantPriceSnapshot::fromProduct($product);

                if ($current->isEmpty()) {
                    continue;
                }

                if ($firstRun) {
                    array_push($written, ...$this->rebuild($product, $current));

                    continue;
                }

                $previous = $latest->get($product->getKey());

                if ($previous !== null && $previous->prices()->sameAs($current)) {
                    continue;
                }

                $id = (int) $this->write($product, $current, false, $actorId ?? $this->lastPriceAuthor($product))->getKey();
                $written[] = $id;
                $announced[] = $id;
            }

            if ($announced !== []) {
                InstantPricesChanged::dispatch($announced, $actorId);
            }

            return $written;
        });
    }

    /** Whether every eligible product's latest revision already holds its current prices. */
    private function isUpToDate(): bool
    {
        $products = $this->eligibility->eligibleProducts();

        if (! InstantPriceRevision::withTrashed()->exists()) {
            return $products->isEmpty();
        }

        $latest = $this->latestRevisions($products);

        return $products->every(function (Product $product) use ($latest): bool {
            $current = InstantPriceSnapshot::fromProduct($product);
            $revision = $latest->get($product->getKey());

            return $current->isEmpty() || ($revision !== null && $revision->prices()->sameAs($current));
        });
    }

    /**
     * @param  Collection<int, Product>  $products
     * @return Collection<int, InstantPriceRevision> keyed by product id
     */
    private function latestRevisions(Collection $products): Collection
    {
        return InstantPriceRevision::query()
            ->latestOf(array_map('intval', $products->modelKeys()))
            ->get()
            ->keyBy('product_id');
    }

    /**
     * The product's past, read from its tiers, then its present if the past does not end there.
     *
     * @return list<int>
     */
    private function rebuild(Product $product, InstantPriceSnapshot $current): array
    {
        $variantIds = $product->variants->map(fn (ProductVariant $variant): int => (int) $variant->getKey())->all();
        $tiers = $this->catalog->priceTierHistory($variantIds);
        $creators = $this->knownCreators($tiers);
        $previous = null;
        $written = [];

        foreach ($this->saves($tiers) as $save) {
            /** @var CarbonInterface $at */
            $at = $save->last()->created_at;

            $snapshot = InstantPriceSnapshot::fromTiers(
                $product,
                fn (ProductVariant $variant) => $tiers->filter(fn (ProductPriceTier $tier): bool => (int) $tier->product_variant_id === (int) $variant->getKey()
                    && $tier->created_at !== null
                    && $tier->created_at->lte($at)
                    && ($tier->deleted_at === null || $tier->deleted_at->gt($at))),
            );

            if ($snapshot->isEmpty() || ($previous !== null && $previous->sameAs($snapshot))) {
                continue;
            }

            $author = $save
                ->map(fn (ProductPriceTier $tier): ?int => $creators[(int) $tier->getKey()] ?? null)
                ->filter()
                ->first();

            $written[] = (int) $this->write($product, $snapshot, $previous === null, $author, $at)->getKey();
            $previous = $snapshot;
        }

        if ($previous === null || ! $previous->sameAs($current)) {
            $written[] = (int) $this->write($product, $current, $previous === null, null)->getKey();
        }

        return $written;
    }

    /**
     * The tiers grouped into saves: consecutive creation times no more than a few seconds apart.
     *
     * @param  Collection<int, ProductPriceTier>  $tiers  oldest first
     * @return list<Collection<int, ProductPriceTier>>
     */
    private function saves(Collection $tiers): array
    {
        $saves = [];
        $save = new Collection;
        $last = null;

        foreach ($tiers as $tier) {
            if ($tier->created_at === null) {
                continue;
            }

            if ($last !== null && $last->diffInSeconds($tier->created_at, true) > self::SAVE_GAP_SECONDS) {
                $saves[] = $save;
                $save = new Collection;
            }

            $save->push($tier);
            $last = $tier->created_at;
        }

        if ($save->isNotEmpty()) {
            $saves[] = $save;
        }

        return $saves;
    }

    /**
     * Who created each tier, keeping only users that still exist — a revision's author is a
     * foreign key, and a name that cannot be shown is better left empty than guessed.
     *
     * @param  Collection<int, ProductPriceTier>  $tiers
     * @return array<int, int>
     */
    private function knownCreators(Collection $tiers): array
    {
        $creators = $this->audit->creatorsOf(AuditSubject::ProductPriceTier, array_map('intval', $tiers->modelKeys()));

        $existing = User::withTrashed()
            ->whereIn('id', array_values(array_unique($creators)))
            ->pluck('id')
            ->map(fn ($id): int => (int) $id)
            ->all();

        return array_filter($creators, fn (int $userId): bool => in_array($userId, $existing, true));
    }

    /**
     * Whoever created the product's newest standing tier — the author of a change the safety
     * net found, when nobody announced it.
     */
    private function lastPriceAuthor(Product $product): ?int
    {
        $tiers = $product->variants->flatMap(fn (ProductVariant $variant) => $variant->priceTiers);
        $newest = $tiers->sortBy([['created_at', 'desc'], ['id', 'desc']])->first();

        if ($newest === null) {
            return null;
        }

        return $this->knownCreators(new Collection([$newest]))[(int) $newest->getKey()] ?? null;
    }

    private function write(Product $product, InstantPriceSnapshot $snapshot, bool $initial, ?int $changedBy, ?CarbonInterface $at = null): InstantPriceRevision
    {
        $revision = new InstantPriceRevision;
        $revision->forceFill([
            'product_id' => $product->getKey(),
            'snapshot' => $snapshot->toArray(),
            'is_initial' => $initial,
            'changed_by' => $changedBy,
        ]);

        if ($at !== null) {
            $revision->forceFill(['created_at' => $at, 'updated_at' => $at]);
        }

        $revision->save();

        return $revision;
    }
}
