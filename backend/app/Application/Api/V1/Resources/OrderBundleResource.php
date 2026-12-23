<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use App\Domain\Order\Support\OrderBundleReadiness;
use App\Domain\Order\Support\OrderBundleTotals;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Collection;

/**
 * @mixin OrderBundle
 */
class OrderBundleResource extends JsonResource
{
    /**
     * `orders_count`, `status_counts`, `totals` and `readiness` are read from whichever of the bundle's order
     * relations was loaded (the full orders on one bundle, the narrow figures on a list), and are
     * left out when neither was, so a forgotten load is a missing key and not a query per row.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $orders = $this->figures();

        return [
            'id' => $this->id,
            'code' => $this->code,
            'customer_id' => $this->customer_id,
            'customer' => new CustomerResource($this->whenLoaded('customer')),
            'notes' => $this->notes,
            'created_at' => $this->created_at?->toIso8601String(),
            'orders_count' => $this->when($orders !== null, fn () => $orders->count()),
            // Every live order is counted, cancelled ones included; only the money skips them.
            // Always an object, `{}` for an empty bundle, never an empty JSON list. The shape below
            // is for the API docs: string keys make it an object of counts keyed by status.
            /** @var array<string, int> */
            'status_counts' => $this->when($orders !== null, fn () => (object) $orders
                ->countBy(fn (Order $order) => $order->status->value)
                ->all()),
            'totals' => $this->when($orders !== null, fn () => OrderBundleTotals::of($orders)),
            'readiness' => $this->when($orders !== null, fn () => OrderBundleReadiness::of($orders)->toArray()),
            'orders' => OrderResource::collection($this->whenLoaded('orders')),
        ];
    }

    /**
     * @return Collection<int, Order>|null
     */
    private function figures(): ?Collection
    {
        if ($this->resource->relationLoaded('orders')) {
            return $this->resource->orders;
        }

        return $this->resource->relationLoaded('orderFigures') ? $this->resource->orderFigures : null;
    }
}
