<?php

declare(strict_types=1);

namespace App\Domain\Order\Queries;

use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Delivery\Models\City;
use App\Domain\Delivery\Support\BranchAccess;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\InventoryService;
use App\Domain\Order\Actions\RecordInstantPriceRevisions;
use App\Domain\Order\DTOs\InstantPriceBoardResult;
use App\Domain\Order\DTOs\InstantPriceCard;
use App\Domain\Order\DTOs\InstantPriceCardSize;
use App\Domain\Order\Exceptions\InstantOrderRefused;
use App\Domain\Order\Models\InstantPriceRevision;
use App\Domain\Order\Support\InstantPriceBaseline;
use App\Domain\Order\Support\InstantPriceComparison;
use App\Domain\Order\Support\InstantPriceSnapshot;
use App\Domain\Order\Support\InstantSaleEligibility;

/**
 * The «البيع الفوري» section of the home screen for one employee: every product the counter
 * may sell, its prices now, and what changed since this employee last looked
 * (INSTANT-PRICES-HANDOVER.md §4.5; spec §4, §5, §7).
 *
 * The prices are the ones an instant order is priced from — the same eligible sizes and the
 * same tiers — never a list of their own (spec §8). A stopped product or size is simply absent;
 * one out of stock stays, with its price, marked unavailable.
 */
final class InstantPriceBoard
{
    public function __construct(
        private readonly RecordInstantPriceRevisions $record,
        private readonly InstantSaleEligibility $eligibility,
        private readonly InstantPriceBaseline $baseline,
        private readonly InventoryService $inventory,
        private readonly BranchAccess $branches,
    ) {}

    /**
     * @param  int|null  $branchId  one of the employee's selling branches; their first by default
     *
     * @throws InstantOrderRefused when the branch named is not one they may sell from
     */
    public function for(User $user, ?int $branchId): InstantPriceBoardResult
    {
        $branch = $this->branch($user, $branchId);

        // The safety net: a change nothing announced is recorded before anyone reads it.
        ($this->record)();

        $products = $this->eligibility->eligibleProducts();
        $productIds = array_map('intval', $products->modelKeys());

        $latest = InstantPriceRevision::query()->latestOf($productIds)->get()->keyBy('product_id');

        $baselines = $this->baseline->forUser($user, $productIds);

        $warehouseId = $branch?->default_warehouse_id === null ? null : (int) $branch->default_warehouse_id;
        $warehouseName = $warehouseId === null ? null : $this->inventory->warehouseName($warehouseId);
        $warehouseId = $warehouseName === null ? null : $warehouseId;
        $available = $warehouseId === null ? null : $this->inventory->balancesFor($warehouseId, $this->stockItemIds($products->all()));

        $cards = [];

        foreach ($products as $product) {
            $current = InstantPriceSnapshot::fromProduct($product);
            $revision = $latest->get($product->getKey());

            if ($current->isEmpty() || $revision === null) {
                continue;
            }

            $cards[] = $this->card($product, $current, $revision, $baselines[(int) $product->getKey()] ?? null, $available);
        }

        return new InstantPriceBoardResult(
            $cards,
            $branch === null ? null : (int) $branch->getKey(),
            $branch?->name,
            $warehouseId,
            $warehouseName,
        );
    }

    /**
     * @param  array<int, string>|null  $available  per stock item; null when there is no warehouse
     */
    private function card(Product $product, InstantPriceSnapshot $current, InstantPriceRevision $revision, ?InstantPriceRevision $baseline, ?array $available): InstantPriceCard
    {
        $change = InstantPriceComparison::between($baseline?->prices(), $current);
        $stockItems = $product->variants->mapWithKeys(fn (ProductVariant $variant): array => [(int) $variant->getKey() => (int) $variant->stock_item_id]);

        $sizes = array_map(function (array $size) use ($change, $stockItems, $available): InstantPriceCardSize {
            $quantity = $available === null ? null : ($available[$stockItems[$size['id']] ?? 0] ?? '0.000');

            return new InstantPriceCardSize(
                $size['id'],
                $size['label'],
                $size['width_cm'],
                $size['height_cm'],
                $size['price'],
                $size['tiered'],
                $change->sizes[$size['id']]['previous_price'],
                $change->sizes[$size['id']]['is_new'],
                $quantity === null ? null : InstantPriceSnapshot::decimal($quantity),
                $quantity === null ? null : bccomp($quantity, '0', 3) > 0,
            );
        }, $current->sizes);

        return new InstantPriceCard(
            (int) $product->getKey(),
            (string) $product->name,
            $product->pricing_unit,
            (int) $revision->getKey(),
            $change->isNew,
            $change->price,
            $change->previous,
            $change->alert,
            $change->needsAcknowledgement(),
            $sizes,
        );
    }

    /**
     * @param  list<Product>  $products
     * @return list<int>
     */
    private function stockItemIds(array $products): array
    {
        $ids = [];

        foreach ($products as $product) {
            foreach ($product->variants as $variant) {
                if ($variant->stock_item_id !== null) {
                    $ids[] = (int) $variant->stock_item_id;
                }
            }
        }

        return array_values(array_unique($ids));
    }

    /**
     * The branch whose stock the board is checked against: the one named, if the employee may
     * sell from it, else their first selling branch, else none.
     */
    private function branch(User $user, ?int $branchId): ?City
    {
        $selling = $this->branches->sellingBranchesFor($user);

        if ($branchId === null) {
            return $selling->first();
        }

        $branch = $selling->firstWhere('id', $branchId);

        if ($branch !== null) {
            return $branch;
        }

        $city = City::query()->find($branchId);

        if ($city === null || ! $city->isOfficePickup()) {
            throw InstantOrderRefused::notABranch();
        }

        if (! $city->is_branch_active) {
            throw InstantOrderRefused::branchInactive((string) $city->name);
        }

        throw InstantOrderRefused::notYourBranch((string) $city->name);
    }
}
