<?php

namespace Database\Factories;

use App\Domain\Preview\Models\PreviewMockup;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

/**
 * @extends Factory<PreviewMockup>
 */
class PreviewMockupFactory extends Factory
{
    /** @var class-string<PreviewMockup> */
    protected $model = PreviewMockup::class;

    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'name' => 'صنف '.fake()->unique()->word().' '.fake()->unique()->numberBetween(1, 99999),
            'disk' => 'public',
            'path' => 'preview-mockups/'.Str::uuid()->toString().'.png',
            'original_filename' => 'bag.png',
            'mime_type' => 'image/png',
            'size_bytes' => 240_000,
            'width_px' => 1200,
            'height_px' => 1200,
            'width_cm' => 35,
            'height_cm' => 45,
            'margin_top_cm' => 2,
            'margin_bottom_cm' => 2,
            'margin_start_cm' => 2,
            'margin_end_cm' => 2,
            'face_left' => 0.27,
            'face_top' => 0.25,
            'face_right' => 0.72,
            'face_bottom' => 0.82,
            'sort_order' => 0,
            'is_active' => true,
        ];
    }

    public function hidden(): static
    {
        return $this->state(fn () => ['is_active' => false]);
    }
}
