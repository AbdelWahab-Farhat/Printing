<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\Order\Models\OrderLineEdit;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * One line changed through «إدارة بنود الطلبية»: who, when, in which status, and each figure
 * before and after. Read-only — the row is never edited.
 *
 * @mixin OrderLineEdit
 */
class OrderLineEditResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'order_item_id' => $this->order_item_id,
            // The line as it is called on the invoice, read through a removed line too.
            'title' => $this->item === null ? null : "{$this->item->product_name} — {$this->item->variant_label}",
            'user_id' => $this->user_id,
            'user_name' => $this->user?->name,
            'order_status' => $this->order_status->value,
            'order_status_label' => $this->order_status->label(),
            'quantity_before' => (string) $this->old_quantity,
            'quantity_after' => (string) $this->new_quantity,
            'stock_quantity_before' => $this->old_stock_quantity === null ? null : (string) $this->old_stock_quantity,
            'stock_quantity_after' => $this->new_stock_quantity === null ? null : (string) $this->new_stock_quantity,
            'unit_price_before' => $this->old_unit_price === null ? null : (string) $this->old_unit_price,
            'unit_price_after' => $this->new_unit_price === null ? null : (string) $this->new_unit_price,
            'line_total_before' => $this->old_line_total === null ? null : (string) $this->old_line_total,
            'line_total_after' => $this->new_line_total === null ? null : (string) $this->new_line_total,
            'grand_total_before' => (string) $this->old_grand_total,
            'grand_total_after' => (string) $this->new_grand_total,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
