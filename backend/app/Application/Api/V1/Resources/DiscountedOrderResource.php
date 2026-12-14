<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\Order\Models\Order;
use App\Domain\Order\Support\Money;
use App\Domain\Reporting\Support\Percent;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * One row of the profit report's discount list: an order, and what was taken off it.
 *
 * @mixin Order
 */
class DiscountedOrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        // What the order came to before the discount: its total plus what was taken off.
        $gross = Money::sum((string) $this->grand_total, (string) $this->discount);

        return [
            'id' => $this->id,
            'customer_name' => $this->customer?->name,
            // The day the report counts it on: delivery, or settlement when it skipped delivery.
            'recognized_on' => ($this->delivered_at ?? $this->settled_at)?->toDateString(),
            'gross' => $gross,
            'discount' => Money::round((string) $this->discount),
            'grand_total' => Money::round((string) $this->grand_total),
            'discount_share' => Percent::of((string) $this->discount, $gross),
        ];
    }
}
