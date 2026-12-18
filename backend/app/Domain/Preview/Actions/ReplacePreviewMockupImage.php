<?php

declare(strict_types=1);

namespace App\Domain\Preview\Actions;

use App\Domain\Preview\Models\PreviewMockup;
use Illuminate\Http\UploadedFile;

/**
 * Points a mockup at a new picture.
 *
 * The old file is left on the disk, like a replaced billboard picture: the new upload has a new
 * path (so a new URL, and no app serves a stale cached photo), and an orphan sweep is a decision
 * for the day there are enough of them to matter.
 */
final class ReplacePreviewMockupImage
{
    public function __construct(private readonly UploadPreviewMockupImage $uploadImage) {}

    public function __invoke(PreviewMockup $mockup, UploadedFile $image): PreviewMockup
    {
        $mockup->update(($this->uploadImage)($image));

        return $mockup->refresh();
    }
}
