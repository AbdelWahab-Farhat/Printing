<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\PurchaseOrder\Models\PurchaseOrderReturn;
use App\Domain\PurchaseOrder\Models\PurchaseOrderReturnItem;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin PurchaseOrderReturn
 */
class PurchaseOrderReturnResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'warehouse' => $this->whenLoaded('warehouse', fn (): array => [
                'id' => $this->warehouse->id,
                'name' => $this->warehouse->name,
            ]),
            'refund_mode' => $this->refund_mode->value,
            'refund_mode_label' => $this->refund_mode->label(),
            // In the order's currency.
            'refund_amount' => (string) $this->refund_amount,
            // Dinars: what left the shelf at layer cost, and what the return lost against it.
            'stock_value' => (string) $this->stock_value,
            'lost_value' => (string) $this->lost_value,
            // The part of it on the fund's goods, and who took it; null when the return held none.
            'fund_lost_value' => $this->fund_lost_value === null ? null : (string) $this->fund_lost_value,
            'loss_borne_by' => $this->loss_borne_by?->value,
            'loss_borne_by_label' => $this->loss_borne_by?->label(),
            'rate' => $this->rate === null ? null : (string) $this->rate,
            'reason' => $this->reason,
            'returned_at' => $this->returned_at?->toIso8601String(),
            'recorded_by_name' => $this->whenLoaded('recorder', fn (): ?string => $this->recorder?->name),
            'is_reversed' => $this->isReversed(),
            'reversal_reason' => $this->reversal_reason,
            'items' => $this->whenLoaded('items', fn () => $this->items->map(fn (PurchaseOrderReturnItem $item): array => [
                'purchase_order_item_id' => $item->purchase_order_item_id,
                'stock_item_id' => $item->stock_item_id,
                'stock_item_name' => $item->stockItem?->displayName(),
                'quantity' => (string) $item->quantity,
                'refund_amount' => (string) $item->refund_amount,
            ])->all()),
        ];
    }
}
