<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductPriceTier;
use App\Domain\Catalog\Models\ProductVariant;
use Illuminate\Support\Collection;

/**
 * What the counter sells one product at: its unit and, per size, the first-tier price — the
 * number the home screen shows (INSTANT-PRICES-HANDOVER.md §4.2; owner's decision 2).
 *
 * Built from a product carrying only its eligible sizes ({@see InstantSaleEligibility}), in
 * their display order. Two snapshots are the same when {@see fingerprint()} is: the unit and
 * every size's price. A renamed size or a new quantity break is not a price change, so neither
 * makes a new revision.
 */
final class InstantPriceSnapshot
{
    /**
     * @param  list<array{id: int, label: string, width_cm: ?int, height_cm: ?int, price: string, tiered: bool}>  $sizes
     */
    private function __construct(
        public readonly string $unit,
        public readonly array $sizes,
    ) {}

    /** The product as it stands, from its loaded (eligible) sizes and their tiers. */
    public static function fromProduct(Product $product): self
    {
        return self::fromTiers($product, fn (ProductVariant $variant): Collection => $variant->priceTiers);
    }

    /**
     * The product with each size priced by the tiers `$tiersOf` returns for it — how a past
     * moment is rebuilt from soft-deleted tiers. A size with no tier is left out: it had no
     * price yet.
     *
     * @param  callable(ProductVariant): Collection<int, ProductPriceTier>  $tiersOf
     */
    public static function fromTiers(Product $product, callable $tiersOf): self
    {
        $sizes = [];

        foreach ($product->variants as $variant) {
            $tiers = $tiersOf($variant)->sortBy(fn (ProductPriceTier $tier): float => (float) $tier->min_quantity)->values();

            if ($tiers->isEmpty()) {
                continue;
            }

            $sizes[] = [
                'id' => (int) $variant->getKey(),
                'label' => (string) $variant->label,
                'width_cm' => $variant->width_cm,
                'height_cm' => $variant->height_cm,
                'price' => self::decimal((string) $tiers->first()->unit_price),
                'tiered' => $tiers->count() > 1,
            ];
        }

        return new self($product->pricing_unit->value, $sizes);
    }

    /**
     * @param  array<string, mixed>  $snapshot
     */
    public static function fromArray(array $snapshot): self
    {
        $sizes = array_map(fn (array $size): array => [
            'id' => (int) $size['id'],
            'label' => (string) $size['label'],
            'width_cm' => isset($size['width_cm']) ? (int) $size['width_cm'] : null,
            'height_cm' => isset($size['height_cm']) ? (int) $size['height_cm'] : null,
            'price' => self::decimal((string) $size['price']),
            'tiered' => (bool) ($size['tiered'] ?? false),
        ], array_values($snapshot['sizes'] ?? []));

        return new self((string) $snapshot['unit'], $sizes);
    }

    /**
     * @return array{unit: string, sizes: list<array{id: int, label: string, width_cm: ?int, height_cm: ?int, price: string, tiered: bool}>}
     */
    public function toArray(): array
    {
        return ['unit' => $this->unit, 'sizes' => $this->sizes];
    }

    public function isEmpty(): bool
    {
        return $this->sizes === [];
    }

    /** The unit and each size's price, by size id — what a change is measured by. */
    public function fingerprint(): string
    {
        $prices = [];

        foreach ($this->sizes as $size) {
            $prices[$size['id']] = $size['price'];
        }

        ksort($prices);

        return json_encode(['unit' => $this->unit, 'prices' => $prices], JSON_THROW_ON_ERROR);
    }

    public function sameAs(self $other): bool
    {
        return $this->fingerprint() === $other->fingerprint();
    }

    /** A size's price in this snapshot, or null when the size was not in it. */
    public function priceOf(int $sizeId): ?string
    {
        foreach ($this->sizes as $size) {
            if ($size['id'] === $sizeId) {
                return $size['price'];
            }
        }

        return null;
    }

    /** Three places, as every price in the catalogue is written: "36" and "36.0" are "36.000". */
    public static function decimal(string $value): string
    {
        return bcadd($value, '0', 3);
    }
}
