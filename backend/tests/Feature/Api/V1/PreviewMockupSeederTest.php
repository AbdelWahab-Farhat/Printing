<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Domain\Preview\Models\PreviewMockup;
use Database\Seeders\PreviewMockupSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

/**
 * The seeder that carries today's five built-in bags onto the server.
 */
class PreviewMockupSeederTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        Storage::fake('public');
    }

    public function test_seeds_five_mockups_with_their_images(): void
    {
        $this->seed(PreviewMockupSeeder::class);

        $this->assertSame(5, PreviewMockup::query()->count());
        foreach (PreviewMockup::query()->get() as $mockup) {
            Storage::disk('public')->assertExists($mockup->path);
        }
    }

    public function test_running_twice_keeps_five(): void
    {
        $this->seed(PreviewMockupSeeder::class);
        $this->seed(PreviewMockupSeeder::class);

        $this->assertSame(5, PreviewMockup::query()->count());
    }

    public function test_seeded_faces_match_the_real_ratio_and_stay_inside(): void
    {
        $this->seed(PreviewMockupSeeder::class);

        foreach (PreviewMockup::query()->get() as $m) {
            $ratio = (($m->face_right - $m->face_left) * $m->width_px)
                / (($m->face_bottom - $m->face_top) * $m->height_px);

            $this->assertEqualsWithDelta($m->width_cm / $m->height_cm, $ratio, 0.002, $m->name);
            $this->assertGreaterThanOrEqual(0, $m->face_left);
            $this->assertLessThan($m->face_right, $m->face_left);
            $this->assertLessThanOrEqual(1, $m->face_right);
            $this->assertGreaterThanOrEqual(0, $m->face_top);
            $this->assertLessThan($m->face_bottom, $m->face_top);
            $this->assertLessThanOrEqual(1, $m->face_bottom);
        }
    }

    public function test_shipping_face_keeps_its_width_and_center(): void
    {
        $this->seed(PreviewMockupSeeder::class);

        $m = PreviewMockup::query()->where('name', 'أكياس شحن')->firstOrFail();

        $this->assertEqualsWithDelta(.27, $m->face_left, 0.0005);
        $this->assertEqualsWithDelta(.72, $m->face_right, 0.0005);
        $this->assertEqualsWithDelta(.535, ($m->face_top + $m->face_bottom) / 2, 0.0005);
    }
}
