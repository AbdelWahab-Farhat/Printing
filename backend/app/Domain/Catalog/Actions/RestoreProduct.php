<?php

declare(strict_types=1);

namespace App\Domain\Catalog\Actions;

use App\Domain\Catalog\Models\Product;

/**
 * Brings an archived product back into the catalogue.
 *
 * Nothing to rebuild: archiving touched only `deleted_at`, so the sizes, prices and photos are
 * still attached. The slug and the code were never released either — {@see GenerateProductSlug}
 * counts archived rows when it checks for a clash — so nothing can have taken them meanwhile.
 *
 * The product comes back with whatever `is_active` it left with. Restoring is undoing one
 * mistake, not deciding the product should be on sale again.
 *
 * Restoring a product that is not archived is a no-op rather than an error: the end state the
 * caller asked for already holds.
 */
final class RestoreProduct
{
    public function __invoke(Product $product): Product
    {
        if ($product->trashed()) {
            $product->restore();
        }

        return $product;
    }
}
