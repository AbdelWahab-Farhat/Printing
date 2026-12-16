<?php

declare(strict_types=1);

namespace App\Domain\Preview\Actions;

use Illuminate\Http\UploadedFile;
use Illuminate\Support\Str;

/**
 * Puts a mockup's picture on the media disk and answers the columns describing it.
 *
 * The *generated* filename is a security decision, not a formatting one: the uploaded name is
 * never used, so nobody can choose a path and two uploads with the same name cannot collide.
 */
final class UploadPreviewMockupImage
{
    /**
     * @return array<string, mixed>
     */
    public function __invoke(UploadedFile $file): array
    {
        $disk = (string) config('media.disk');

        $path = $file->storeAs(
            'preview-mockups',
            Str::uuid()->toString().'.'.$file->extension(),
            ['disk' => $disk],
        );

        // `getimagesize` answers false rather than throwing for anything it cannot read, so the
        // dimensions stay null instead of failing an otherwise valid upload.
        $size = @getimagesize($file->getRealPath());

        return [
            'disk' => $disk,
            'path' => $path,
            'original_filename' => $file->getClientOriginalName(),
            'mime_type' => $file->getClientMimeType(),
            'size_bytes' => $file->getSize(),
            'width_px' => $size === false ? null : $size[0],
            'height_px' => $size === false ? null : $size[1],
        ];
    }
}
