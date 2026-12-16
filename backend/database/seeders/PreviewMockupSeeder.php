<?php

namespace Database\Seeders;

use App\Domain\Preview\Actions\UploadPreviewMockupImage;
use App\Domain\Preview\Models\PreviewMockup;
use Illuminate\Database\Seeder;
use Illuminate\Http\UploadedFile;

/**
 * Seeds the five bags the apps used to ship as built-in assets, so the preview keeps working
 * once the apps read their mockups from the server. Skips any name that already exists.
 */
class PreviewMockupSeeder extends Seeder
{
    /**
     * Face values are the old in-app fractions of the image; they are corrected on the way in.
     *
     * @var list<array{name: string, file: string, mime: string, width_cm: int, height_cm: int, margins: array{int, int, int, int}, face: array{float, float, float, float}}>
     */
    private const MOCKUPS = [
        ['name' => 'أكياس شحن', 'file' => 'shipping-bag.webp', 'mime' => 'image/webp', 'width_cm' => 35, 'height_cm' => 45, 'margins' => [2, 2, 2, 2], 'face' => [.27, .27, .72, .80]],
        ['name' => 'أكياس شفافة', 'file' => 'transparent-bag.webp', 'mime' => 'image/webp', 'width_cm' => 30, 'height_cm' => 40, 'margins' => [4, 2, 2, 2], 'face' => [.21, .32, .74, .80]],
        ['name' => 'أكياس ورقية', 'file' => 'paper-bag.webp', 'mime' => 'image/webp', 'width_cm' => 32, 'height_cm' => 42, 'margins' => [3, 3, 2, 2], 'face' => [.32, .29, .68, .60]],
        ['name' => 'أكياس يد داخلية', 'file' => 'handle.jpg', 'mime' => 'image/jpeg', 'width_cm' => 30, 'height_cm' => 40, 'margins' => [5, 2, 2, 2], 'face' => [.29, .30, .69, .76]],
        ['name' => 'حقيبة يد خارجية', 'file' => 'outer-hand-bag.webp', 'mime' => 'image/webp', 'width_cm' => 35, 'height_cm' => 40, 'margins' => [4, 2, 2, 2], 'face' => [.28, .28, .72, .78]],
    ];

    public function run(UploadPreviewMockupImage $upload): void
    {
        foreach (self::MOCKUPS as $order => $mockup) {
            if (PreviewMockup::query()->where('name', $mockup['name'])->exists()) {
                continue;
            }

            $path = database_path('data/preview-mockups/'.$mockup['file']);
            $media = $upload(new UploadedFile($path, $mockup['file'], $mockup['mime'], null, true));

            [$left, $top, $right, $bottom] = $this->correctedFace(
                $mockup['face'],
                (int) $media['width_px'],
                (int) $media['height_px'],
                $mockup['width_cm'] / $mockup['height_cm'],
            );

            PreviewMockup::query()->create($media + [
                'name' => $mockup['name'],
                'width_cm' => $mockup['width_cm'],
                'height_cm' => $mockup['height_cm'],
                'margin_top_cm' => $mockup['margins'][0],
                'margin_bottom_cm' => $mockup['margins'][1],
                'margin_start_cm' => $mockup['margins'][2],
                'margin_end_cm' => $mockup['margins'][3],
                'face_left' => $left,
                'face_top' => $top,
                'face_right' => $right,
                'face_bottom' => $bottom,
                'sort_order' => $order,
                'is_active' => true,
            ]);
        }
    }

    /**
     * Keeps the face's center and width, and sets its height so that the box on the picture has
     * the bag's real ratio. A box that then leaves the image shrinks about its center until it fits.
     *
     * @param  array{float, float, float, float}  $face  left, top, right, bottom as image fractions
     * @return array{float, float, float, float}
     */
    private function correctedFace(array $face, int $imgW, int $imgH, float $bagRatio): array
    {
        [$left, $top, $right, $bottom] = $face;

        $cx = ($left + $right) / 2;
        $cy = ($top + $bottom) / 2;
        $fw = $right - $left;
        $fh = $fw * $imgW / ($imgH * $bagRatio);

        $shrink = min(1.0, $cx / ($fw / 2), (1 - $cx) / ($fw / 2), $cy / ($fh / 2), (1 - $cy) / ($fh / 2));
        $fw *= $shrink;
        $fh *= $shrink;

        return [
            round($cx - $fw / 2, 4),
            round($cy - $fh / 2, 4),
            round($cx + $fw / 2, 4),
            round($cy + $fh / 2, 4),
        ];
    }
}
