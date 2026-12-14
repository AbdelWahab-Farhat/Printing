<?php

declare(strict_types=1);

namespace Tests\Support;

use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductCategory;
use App\Domain\Catalog\Models\ProductPriceTier;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Identity\Models\User;
use App\Domain\Inventory\Models\StockItem;
use Illuminate\Testing\TestResponse;

/**
 * Instant-sale prices on the home screen (INSTANT-PRICES-HANDOVER.md): a product with the four
 * shipping-bag sizes, a way to change a size's price the way a product save does, and the board
 * as an employee reads it.
 *
 * Used beside {@see SellsAtTheCounter}.
 */
trait WatchesInstantPrices
{
    /**
     * A plain product sold by the kilo with the four sizes of the spec, right to left:
     * صغير 25×35, متوسط 35×40, كبير 45×50, إكسترا 50×60 — each at its own price.
     *
     * @param  list<string>  $prices  one per size, in that order
     * @return array{0: Product, 1: list<ProductVariant>}
     */
    protected function shippingBags(array $prices = ['36.000', '36.000', '36.000', '36.000'], string $name = 'أكياس شحن سادة', PricingUnit $unit = PricingUnit::Kilogram): array
    {
        $category = ProductCategory::factory()->skipsProduction()->create();

        $product = Product::factory()->perKilogram()->create([
            'name' => $name,
            'product_category_id' => $category->getKey(),
            'min_order_quantity' => 1,
            'is_instant_sale' => true,
            'pricing_unit' => $unit,
        ]);

        $sizes = [['صغير', 25, 35], ['متوسط', 35, 40], ['كبير', 45, 50], ['إكسترا', 50, 60]];
        $variants = [];

        foreach ($sizes as $index => [$label, $width, $height]) {
            $variants[] = $this->sizeOf($product, $label, $width, $height, $prices[$index], $index, $unit);
        }

        return [$product->refresh(), $variants];
    }

    protected function sizeOf(Product $product, string $label, int $width, int $height, string $price, int $sortOrder = 0, PricingUnit $unit = PricingUnit::Kilogram): ProductVariant
    {
        $item = StockItem::factory()->unit($unit)->create();

        $variant = ProductVariant::factory()->drawingFrom($item)->create([
            'product_id' => $product->getKey(),
            'label' => $label,
            'width_cm' => $width,
            'height_cm' => $height,
            'sort_order' => $sortOrder,
        ]);

        ProductPriceTier::factory()->create([
            'product_variant_id' => $variant->getKey(),
            'min_quantity' => 1,
            'unit_price' => $price,
        ]);

        return $variant->refresh();
    }

    /**
     * A new price for one size, written the way a product save writes it: every tier deleted,
     * the new one created.
     */
    protected function reprice(ProductVariant $variant, string $price): void
    {
        $variant->priceTiers()->each(fn (ProductPriceTier $tier) => $tier->delete());

        ProductPriceTier::factory()->create([
            'product_variant_id' => $variant->getKey(),
            'min_quantity' => 1,
            'unit_price' => $price,
        ]);
    }

    /**
     * @param  list<ProductVariant>  $variants
     */
    protected function repriceAll(array $variants, string $price): void
    {
        foreach ($variants as $variant) {
            $this->reprice($variant, $price);
        }
    }

    /**
     * @param  array<string, mixed>  $query
     */
    protected function board(User $user, array $query = []): TestResponse
    {
        $suffix = $query === [] ? '' : '?'.http_build_query($query);

        return $this->withHeaders($this->headersFor($user))->getJson('/api/v1/instant-sale/prices'.$suffix);
    }

    protected function acknowledge(User $user, Product $product, int $revisionId): TestResponse
    {
        return $this->withHeaders($this->headersFor($user))
            ->postJson("/api/v1/instant-sale/prices/{$product->getKey()}/acknowledge", ['revision_id' => $revisionId]);
    }

    /**
     * One product's card from a board response.
     *
     * @return array<string, mixed>
     */
    protected function card(TestResponse $response, Product $product): array
    {
        $card = collect($response->json('data'))->firstWhere('id', $product->getKey());

        $this->assertNotNull($card, "The board does not list product {$product->getKey()}.");

        return $card;
    }
}
