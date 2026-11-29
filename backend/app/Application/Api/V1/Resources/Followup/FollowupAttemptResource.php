<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources\Followup;

use App\Domain\Followup\Models\CustomerFollowupAttempt;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * One line of «سجل المتابعة»: who, when, why, what came of it, the note, and the next date.
 *
 * @mixin CustomerFollowupAttempt
 */
class FollowupAttemptResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'followup_id' => $this->followup_id,
            // Null when it was recorded from the customer page with no task open.
            'reason' => $this->reason === null ? null : [
                'key' => $this->reason->value,
                'label' => $this->reason->label(),
            ],
            'outcome' => [
                'key' => $this->outcome->value,
                'label' => $this->outcome->label(),
            ],
            'note' => $this->note,
            'callback_on' => $this->callback_on?->toDateString(),
            // The order this «تم إنشاء طلب» is directly linked to (D11).
            'order' => $this->whenLoaded('order', fn () => $this->order === null ? null : [
                'id' => $this->order->id,
                'code' => $this->order->code,
            ]),
            // Loaded where the list spans customers — the board's attempt list.
            'customer' => $this->whenLoaded('customer', fn () => $this->customer === null ? null : [
                'id' => $this->customer->id,
                'code' => $this->customer->code,
                'name' => $this->customer->name,
            ]),
            'contacted_at' => $this->contacted_at->toIso8601String(),
            'user' => $this->whenLoaded('user', fn () => $this->user === null ? null : [
                'id' => $this->user->id,
                'name' => $this->user->name,
            ]),
        ];
    }
}
