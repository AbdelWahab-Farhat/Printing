<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\Carrier\Models\NawrisGeographyChange;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * One difference between Nawris's lists and ours, applied or waiting for a decision.
 *
 * @mixin NawrisGeographyChange
 */
class NawrisGeographyChangeResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'kind' => $this->kind->value,
            'kind_label' => $this->kind->label(),
            'status' => $this->status->value,
            'city' => $this->city === null ? null : ['id' => $this->city->id, 'name' => $this->city->name],
            'region' => $this->region === null ? null : ['id' => $this->region->id, 'name' => $this->region->name],
            'old_name' => $this->old_name,
            'new_name' => $this->new_name,
            'affected_orders' => $this->affected_orders,
            'detected_at' => $this->created_at?->toIso8601String(),
            'decided_by' => $this->decidedBy === null ? null : ['id' => $this->decidedBy->id, 'name' => $this->decidedBy->name],
            'decided_at' => $this->decided_at?->toIso8601String(),
        ];
    }
}
