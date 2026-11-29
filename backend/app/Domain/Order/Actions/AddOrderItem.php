<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Catalog\CatalogService;
use App\Domain\Catalog\Enums\ProductionMode;
use App\Domain\Catalog\Exceptions\QuantityBelowMinimum;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Order\DTOs\OrderItemData;
use App\Domain\Order\Exceptions\ManualPriceRequired;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;

/**
 * Prices one line and writes it.
 *
 * Pricing and writing are one action rather than two because the price must never travel as a
 * loose array between them: `unit_price` and `line_total` are deliberately not fillable, so a
 * caller handed a bare array would have to remember to force-fill exactly the two keys a
 * request must never supply. Both callers — taking an order and replacing its lines — go
 * through here, so there is one answer to "what does this line cost and how does it get saved".
 *
 * **Listed prices always win.** For a product with price tiers the number comes from
 * `CatalogService::quote()` and a `unit_price` in the request is ignored, so a posted number can
 * never undercut an agreed rate. Only a product the catalogue itself says is priced «حسب الطلب»
 * takes a price from the clerk — and then it is required, because there is nothing to fall back
 * on.
 */
final class AddOrderItem
{
    public function __construct(private readonly CatalogService $catalog) {}

    /**
     * @throws ManualPriceRequired
     * @throws QuantityBelowMinimum
     */
    public function __invoke(Order $order, OrderItemData $data): OrderItem
    {
        [$product, $variant] = $this->resolve($data);

        $unitPrice = $this->price($product, $variant, $data);

        /** @var OrderItem $item */
        $item = $order->items()->make([
            'product_id' => (int) $product->getKey(),
            'product_variant_id' => (int) $variant->getKey(),
            // Copied, not joined: renaming a product must not rewrite a finished invoice.
            'product_name' => $product->name,
            'variant_label' => $variant->label,
            'pricing_unit' => $product->pricing_unit,
            'quantity' => $data->quantity,
            'notes' => $data->notes,
            'sort_order' => $data->sortOrder,
        ]);

        // Never fillable: these come from the catalogue, and a request that could post them
        // could name its own price.
        //
        // The total is derived rather than multiplied out here, so the one rule about *which*
        // quantity an invoice is built on — see {@see OrderItem::billableQuantity()} — has a
        // single home. A line is born with nothing missing, so this is `quantity` today; it
        // stops being that the moment a shortage is recorded against it.
        // **The cost travels with the price, and for the same reason.** A وسيط size carries what
        // the vendor charges us; copying it here is what makes a later change to the catalogue
        // leave this order alone — see OUTSOURCED-PRODUCTS.md §6. Null for everything we make
        // ourselves, which is costed from what it consumed rather than from a typed number.
        //
        // Force-filled beside `unit_price` rather than made fillable: a request that could post
        // it could name its own margin. The one figure a request may name is the vendor's own,
        // and only on a وسيط line — see {@see cost()}.
        $item->forceFill([
            'unit_price' => $unitPrice,
            'unit_cost' => $this->cost($product, $variant, $data),
        ]);
        $item->forceFill(['line_total' => $item->deriveLineTotal()])->save();

        return $item;
    }

    /**
     * Gives an existing line a new quantity, priced exactly as a new line at that quantity
     * would be.
     *
     * **The same pricing as {@see __invoke()}, and that is why it lives here.** A size going
     * from 300 to 500 can cross a price tier, so the line is quoted again rather than multiplied
     * out at its old rate. A «حسب الطلب» line keeps the price it was given unless a new one is
     * sent — the clerk named it once, and changing the quantity is not a reason to ask again.
     *
     * The snapshots are left alone: the line is still the size it was taken as. So is
     * `unit_cost`, unless a new one is sent for a وسيط line — the vendor's figure was agreed when
     * the line was taken, and only somebody naming a different one changes it.
     *
     * @throws ManualPriceRequired
     * @throws QuantityBelowMinimum
     */
    public function reprice(OrderItem $item, OrderItemData $data): OrderItem
    {
        [$product, $variant] = $this->resolve($data);

        $unitPrice = $this->price($product, $variant, new OrderItemData(
            productId: $data->productId,
            productVariantId: $data->productVariantId,
            quantity: $data->quantity,
            unitPrice: $data->unitPrice ?? ($item->unit_price === null ? null : (string) $item->unit_price),
            notes: $data->notes,
            sortOrder: $data->sortOrder,
        ));

        $item->fill([
            'quantity' => $data->quantity,
            'notes' => $data->notes,
            'sort_order' => $data->sortOrder,
        ]);

        $item->forceFill(['unit_price' => $unitPrice]);

        if ($data->unitCost !== null && $this->isOutsourced($product)) {
            $item->forceFill(['unit_cost' => $data->unitCost]);
        }

        $item->forceFill(['line_total' => $item->deriveLineTotal()])->save();

        return $item;
    }

    /**
     * The unit price [$item] would take at [$quantity], without writing anything — exactly the
     * figure {@see reprice()} writes when it is sent that quantity and no price.
     *
     * For the line management screen, which shows the new total before it is saved and must not
     * work it out a second way.
     *
     * @throws ManualPriceRequired
     * @throws QuantityBelowMinimum
     */
    public function priceAt(OrderItem $item, string $quantity): ?string
    {
        $data = new OrderItemData(
            productId: (int) $item->product_id,
            productVariantId: (int) $item->product_variant_id,
            quantity: $quantity,
            unitPrice: $item->unit_price === null ? null : (string) $item->unit_price,
            notes: $item->notes,
            sortOrder: (int) $item->sort_order,
        );

        [$product, $variant] = $this->resolve($data);

        return $this->price($product, $variant, $data);
    }

    /**
     * @return array{0: Product, 1: ProductVariant}
     */
    private function resolve(OrderItemData $data): array
    {
        $product = $this->catalog->findProduct($data->productId);

        /** @var ProductVariant $variant */
        $variant = $product->variants->firstWhere('id', $data->productVariantId)
            ?? $product->variants()->with('priceTiers')->findOrFail($data->productVariantId);

        return [$product, $variant];
    }

    /**
     * @throws ManualPriceRequired
     * @throws QuantityBelowMinimum
     */
    private function price(Product $product, ProductVariant $variant, OrderItemData $data): ?string
    {
        // **Before the pricing branch, so it binds to every product and not just the priced
        // ones.** {@see QuoteProductPrice} has always refused a quantity under the minimum, but
        // only a product with listed prices is ever quoted — so «حسب الطلب» products, the whole
        // reinforced-bag and card half of the catalogue, carried a `min_order_quantity` that was
        // required when the product was created and then never once read. The rule is the
        // catalogue's, not the price list's.
        if (! $product->meetsMinimumOrder($data->quantity)) {
            throw QuantityBelowMinimum::make(
                $data->quantity,
                (string) $product->min_order_quantity,
                $product->pricing_unit,
                $product->name,
            );
        }

        return $product->hasListedPrices()
            ? $this->catalog->quote($product, $variant, $data->quantity)->unitPrice
            : $this->manual($product, $data);
    }

    /**
     * What one unit of this line costs us — the clerk's figure on a وسيط line when they named
     * one, the catalogue's otherwise.
     *
     * **The typed figure is what a «حسب الطلب» job needs.** A made-to-order job has no fixed
     * vendor price for the catalogue to hold, so its size carries no `cost_price`, the line came
     * in uncosted, and the order showed no profit. See OUTSOURCED-PRODUCTS.md §6.1.
     *
     * **Ignored on everything we make ourselves**, the way `unit_price` is ignored on a listed
     * product: that line is costed from the shelf and the rate table, and a typed number beside
     * them would be a second answer to the same question.
     */
    private function cost(Product $product, ProductVariant $variant, OrderItemData $data): ?string
    {
        if ($data->unitCost !== null && $this->isOutsourced($product)) {
            return $data->unitCost;
        }

        return $variant->cost_price === null ? null : (string) $variant->cost_price;
    }

    private function isOutsourced(Product $product): bool
    {
        return $product->loadMissing('productCategory.parent')->productCategory?->productionMode()
            === ProductionMode::Outsourced;
    }

    /**
     * @throws ManualPriceRequired
     */
    private function manual(Product $product, OrderItemData $data): ?string
    {
        if ($data->unitPrice !== null) {
            return $data->unitPrice;
        }

        // **A customer may leave it blank; a clerk may not.**
        //
        // The customer app cannot name a price — it is never sent one for a product priced
        // «حسب الطلب», and a client that could post one could buy at a price it invented. So a
        // request from the app arrives unpriced on purpose, and the shop quotes it on the move
        // that accepts it. Refusing here made a whole category of the catalogue — the
        // reinforced 3D bags, the cards — impossible to order from the app at all.
        //
        // Staff are still refused, and that is not an inconsistency: a clerk writing an order
        // at the counter *is* the person who names the price, and an order typed in with the
        // box left empty is a mistake rather than a request awaiting a quote.
        if ($data->allowsQuoteLater) {
            return null;
        }

        throw ManualPriceRequired::make($product->name);
    }
}
