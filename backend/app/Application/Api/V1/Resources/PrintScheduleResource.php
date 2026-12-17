<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\PrintScheduleService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin PrintSchedule
 */
class PrintScheduleResource extends JsonResource
{
    /**
     * The schedule must come from {@see PrintScheduleService::load()} so its entries and their
     * orders are already loaded; the figures are live or frozen according to its status.
     *
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'number' => $this->number,
            'status' => $this->status->value,
            'version' => $this->version,
            'opened_at' => $this->opened_at?->toIso8601String(),
            'opened_by' => $this->opener === null ? null : ['id' => $this->opener->id, 'name' => $this->opener->name],
            'closed_at' => $this->closed_at?->toIso8601String(),
            'closed_by' => $this->closer === null ? null : ['id' => $this->closer->id, 'name' => $this->closer->name],
            'figures' => app(PrintScheduleService::class)->figures($this->resource)->toArray(),
            'entries' => PrintScheduleEntryResource::collection($this->whenLoaded('entries')),
        ];
    }
}
