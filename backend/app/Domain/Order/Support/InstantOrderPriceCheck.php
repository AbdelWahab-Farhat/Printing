<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use App\Domain\Catalog\CatalogService;
use App\Domain\Catalog\Models\Product;
use App\Domain\Order\DTOs\OrderItemData;
use App\Domain\Order\Exceptions\InstantPriceChanged;

/**
 * The price an instant order is written at must be the price the employee was shown
 * (INSTANT-PRICES-HANDOVER.md §4.7; spec §9).
 *
 * Called inside the transaction that writes the order. The products are locked `FOR SHARE`
 * first, so a product save — which locks its row for update — waits until the order is written,
 * and the price checked here is the price the lines are then given.
 *
 * Each line is quoted exactly as the order will price it ({@see CatalogService::quote()}). A
 * line that sent no expected price — an older app — is priced without a check. A kept line
 * whose quantity did not move keeps the price it was taken at, is never quoted again, and so
 * can never be refused.
 */
final class InstantOrderPriceCheck
{
    public function __construct(private readonly CatalogService $catalog) {}

    /**
     * @param  list<OrderItemData>  $lines  each with the product and size it is priced as
     * @param  array<int, ?string>  $expected  the price each line was shown at, by line index
     * @param  array<int, string>  $kept  the price of each kept line that is not priced again, by index
     *
     * @throws InstantPriceChanged
     */
    public function assertUnchanged(array $lines, array $expected, array $kept = []): void
    {
        $products = Product::query()
            ->whereKey(array_values(array_unique(array_map(fn (OrderItemData $line): int => $line->productId, $lines))))
            ->sharedLock()
            ->with(InstantSaleEligibility::RELATIONS)
            ->get()
            ->keyBy('id');

        $priced = [];
        $subtotal = '0';
        $changed = false;

        foreach ($lines as $index => $line) {
            $product = $products->get($line->productId);
            $variant = $product?->variants->firstWhere('id', $line->productVariantId);

            if (! isset($kept[$index]) && ($product === null || $variant === null)) {
                // Refused by the eligibility guard, with its own sentence; nothing to compare.
                return;
            }

            $unitPrice = InstantPriceSnapshot::decimal($kept[$index] ?? $this->catalog->quote($product, $variant, $line->quantity)->unitPrice);
            $shown = isset($expected[$index]) && ! isset($kept[$index]) ? InstantPriceSnapshot::decimal($expected[$index]) : null;
            $lineChanged = $shown !== null && bccomp($shown, $unitPrice, 3) !== 0;
            $lineTotal = Money::wholeDinars(bcmul($unitPrice, $line->quantity, 6));

            $changed = $changed || $lineChanged;
            $subtotal = bcadd($subtotal, $lineTotal, Money::SCALE);

            $priced[] = [
                'index' => $index,
                'product_id' => $line->productId,
                'product_variant_id' => $line->productVariantId,
                'product_name' => (string) $product?->name,
                'size_label' => (string) $variant?->label,
                'quantity' => bcadd($line->quantity, '0', 3),
                'expected_unit_price' => isset($expected[$index]) ? InstantPriceSnapshot::decimal($expected[$index]) : null,
                'unit_price' => $unitPrice,
                'line_total' => $lineTotal,
                'changed' => $lineChanged,
            ];
        }

        if ($changed) {
            throw InstantPriceChanged::make($priced, $subtotal);
        }
    }
}
