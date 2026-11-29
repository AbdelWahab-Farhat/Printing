<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources\Followup;

use App\Application\Api\V1\Resources\CustomerSocialLinkResource;
use App\Domain\Followup\Models\CustomerFollowup;
use App\Domain\Followup\Support\FollowupCalendar;
use App\Domain\Order\Support\CustomerMessageTexts;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * A task card on «متابعة العملاء»: the customer and how to reach them, why they are on the list,
 * how late it is, what happened last time — and the suggested message, already filled in.
 *
 * @mixin CustomerFollowup
 */
class FollowupResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $customer = $this->customer;

        return [
            'id' => $this->id,
            'reason' => [
                'key' => $this->reason->value,
                'label' => $this->reason->label(),
            ],
            'status' => [
                'key' => $this->status->value,
                'label' => $this->status->label(),
            ],
            // How a closed task ended, and when — null on an open one.
            'outcome' => $this->outcome === null ? null : [
                'key' => $this->outcome->value,
                'label' => $this->outcome->label(),
            ],
            'closed_at' => $this->closed_at?->toIso8601String(),
            'due_on' => $this->due_on->toDateString(),
            // The day the customer agreed, when an off day moved the task (D15).
            'agreed_on' => $this->agreed_on?->toDateString(),
            'days_late' => $this->daysLate(FollowupCalendar::today()),
            'no_answer_count' => $this->no_answer_count,
            'customer' => $customer === null ? null : [
                'id' => $customer->id,
                'code' => $customer->code,
                'name' => $customer->name,
                'phone' => $customer->phone,
                'marketing_opt_out' => $customer->hasOptedOutOfMarketing(),
                'social_links' => CustomerSocialLinkResource::collection($customer->socialLinks ?? collect()),
            ],
            'order' => $this->whenLoaded('order', fn () => $this->order === null ? null : [
                'id' => $this->order->id,
                'code' => $this->order->code,
            ]),
            'assignee' => $this->whenLoaded('assignee', fn () => $this->assignee === null ? null : [
                'id' => $this->assignee->id,
                'name' => $this->assignee->name,
            ]),
            'last_order_at' => $this->when(
                array_key_exists('last_order_at', $this->resource->getAttributes()),
                fn () => $this->resource->getAttributes()['last_order_at']?->toIso8601String(),
            ),
            'last_attempt' => $this->when(
                $this->resource->relationLoaded('lastAttempt'),
                fn () => $this->resource->getRelation('lastAttempt') === null
                    ? null
                    : new FollowupAttemptResource($this->resource->getRelation('lastAttempt')),
            ),
            // Copy it, then send it from WhatsApp or Messenger. Copying records nothing (R5).
            'message' => $customer === null ? null : app(CustomerMessageTexts::class)
                ->followup($this->reason->message(), (string) $customer->name),
        ];
    }
}
