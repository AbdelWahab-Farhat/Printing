<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin PrintScheduleEntry
 */
class PrintScheduleEntryResource extends JsonResource
{
    /**
     * Live values while the schedule is active, the frozen columns once it is closed (the
     * schedule decides, not the entry). The full order card is sent only for an active schedule: a
     * closed one is a record, and its entries carry just what was true at close. It also needs
     * `orders.view`: the schedule's own permission shows the run, not the order behind each row
     * (its customer, prices and notes).
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $closed = $this->isFrozen();
        $order = $this->order;
        $status = $closed ? OrderStatus::tryFrom((string) $this->status_at_close) : $order?->status;

        return [
            'id' => $this->id,
            'position' => $this->position,
            'order_id' => $this->order_id,
            'order_code' => $order?->code,
            'customer_code' => $order?->customer?->code,
            'status' => $status?->value,
            'status_label' => $status?->label(),
            'completed' => $this->isCompleted(),
            // An archived order keeps its last status, so the status cannot say it will not be carried.
            'archived' => $order?->trashed() ?? false,
            'bags' => $closed ? $this->bags_at_close : $this->liveBags(),
            'kilos' => $closed ? $this->kilos_at_close : $this->liveKilos(),
            'carried_in' => $this->carried_from_entry_id !== null,
            'carried_over' => (bool) $this->carried_over,
            'order' => $this->when(
                ! $closed && $request->user()?->can(PermissionName::ViewOrders->value),
                fn () => new OrderResource($order),
            ),
        ];
    }
}
