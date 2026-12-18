<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\Preview\Models\PreviewMockup;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * A preview mockup as staff see one. Numbers go out as JSON numbers (the model casts decimals to
 * float), and the four face fractions are nested under `face`.
 *
 * @mixin PreviewMockup
 */
class PreviewMockupResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'image_url' => $this->imageUrl(),
            'image_width' => $this->width_px,
            'image_height' => $this->height_px,

            'width_cm' => $this->width_cm,
            'height_cm' => $this->height_cm,
            'margin_top_cm' => $this->margin_top_cm,
            'margin_bottom_cm' => $this->margin_bottom_cm,
            'margin_start_cm' => $this->margin_start_cm,
            'margin_end_cm' => $this->margin_end_cm,

            'face' => [
                'left' => $this->face_left,
                'top' => $this->face_top,
                'right' => $this->face_right,
                'bottom' => $this->face_bottom,
            ],

            'sort_order' => $this->sort_order,
            'is_active' => $this->is_active,
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
