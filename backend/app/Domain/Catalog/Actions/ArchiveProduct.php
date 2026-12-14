<?php

declare(strict_types=1);

namespace App\Domain\Catalog\Actions;

use App\Domain\Catalog\Exceptions\ProductIsInUse;
use App\Domain\Catalog\Models\Product;
use Illuminate\Support\Facades\DB;

/**
 * Moves a product nothing refers to into the archive.
 *
 * A soft delete: the row, its sizes, prices and photos all stay where they are, so a restore
 * brings the product back whole. See Docs/products/PRODUCT-ARCHIVE.md.
 *
 * **Refused while anything points at the product.** Order lines, shortages, investor deals,
 * billboards and manufacturing cost rates each read it through a relation that hides archived
 * rows, and several of them dereference it without a null check — an order screen would break
 * the moment its product disappeared. Rather than teach every one of those readers about
 * archived products, the archive takes only products that nobody reads that way.
 *
 * The counts go through the query builder, not the models, on purpose: a row on an archived
 * order, or a soft-deleted shortage, still names the product, and a model query would skip it
 * behind its own `SoftDeletes` scope.
 *
 * The product row is locked first, so two people archiving the same product cannot both pass
 * the check. A line being added to an order in the same instant is not serialised against this
 * — the order screens lock the order, not the product — and that window is accepted: it is a
 * fraction of a second on a product being retired as a mistake.
 */
final class ArchiveProduct
{
    /**
     * What may point at a product, and how the refusal names it.
     *
     * Images and variants are absent: they belong to the product and travel with it.
     *
     * @var array<string, string>
     */
    private const HOLDERS = [
        'order_items' => 'طلبيات',
        'shortages' => 'نواقص',
        'investor_deals' => 'صفقات مستثمرين',
        'billboards' => 'إعلانات تطبيق العميل',
        'manufacturing_cost_rates' => 'معدلات تكلفة التصنيع',
    ];

    public function __invoke(Product $product): Product
    {
        return DB::transaction(function () use ($product): Product {
            /** @var Product $locked */
            $locked = Product::query()->lockForUpdate()->findOrFail($product->getKey());

            $holders = [];

            foreach (self::HOLDERS as $table => $label) {
                if (DB::table($table)->where('product_id', $locked->getKey())->exists()) {
                    $holders[] = $label;
                }
            }

            if ($holders !== []) {
                throw ProductIsInUse::make($locked->name, $holders);
            }

            $locked->delete();

            return $locked;
        });
    }
}
