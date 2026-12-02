<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\Order\DTOs\InstantPriceCard;
use App\Domain\Order\DTOs\InstantPriceCardSize;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * One product on the home screen's «البيع الفوري» section (INSTANT-PRICES-HANDOVER.md §4.5).
 *
 * `price` is the range of the sizes' prices — one number when `min` equals `max`. `previous`,
 * `alert` and each size's `previous_price` appear only when a price differs from what this
 * employee last saw. `needs_acknowledgement` asks for «تم الاطلاع على السعر الجديد», sent with
 * `revision_id`.
 *
 * @property InstantPriceCard $resource
 */
class InstantPriceCardResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $card = $this->resource;

        return [
            'id' => $card->productId,
            'name' => $card->name,
            'unit' => $card->unit->value,
            // «سعر الكيلو» / «سعر القطعة» — printed under the price.
            'unit_label' => $card->unit->priceLabel(),
            'revision_id' => $card->revisionId,
            // «صنف جديد»: reached the counter since this employee last looked.
            'is_new' => $card->isNew,
            /** @var array{min: string, max: string} */
            'price' => $card->price,
            /** @var array{min: string, max: string}|null */
            'previous' => $card->previous,
            'alert' => $card->alert,
            'needs_acknowledgement' => $card->needsAcknowledgement,
            'sizes' => array_map(fn (InstantPriceCardSize $size): array => [
                'id' => $size->id,
                'label' => $size->label,
                'width_cm' => $size->widthCm,
                'height_cm' => $size->heightCm,
                // The first quantity tier's price; `tiered` asks for «يبدأ من» before it.
                'price' => $size->price,
                'tiered' => $size->tiered,
                'previous_price' => $size->previousPrice,
                // «مقاس جديد».
                'is_new' => $size->isNew,
                // Null when the employee has no branch whose stock could be read.
                'available_quantity' => $size->availableQuantity,
                'is_available' => $size->isAvailable,
            ], $card->sizes),
        ];
    }
}
