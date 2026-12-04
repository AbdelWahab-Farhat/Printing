<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\Carrier\Models\NawrisGeographyRun;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * One pass of the geography sync.
 *
 * `report` is the run's counts and findings, which can be long, so only the single-run answer
 * (the one the app polls) carries it; the list does not.
 *
 * @mixin NawrisGeographyRun
 */
class NawrisGeographyRunResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'trigger' => $this->trigger->value,
            'dry_run' => $this->dry_run,
            'status' => $this->status,
            'started_at' => $this->started_at?->toIso8601String(),
            'finished_at' => $this->finished_at?->toIso8601String(),
            'error' => $this->error,
            'report' => $this->when($request->route('run') !== null, fn () => $this->report),
        ];
    }
}
