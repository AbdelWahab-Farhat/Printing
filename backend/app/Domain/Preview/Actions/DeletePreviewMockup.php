<?php

declare(strict_types=1);

namespace App\Domain\Preview\Actions;

use App\Domain\Preview\Models\PreviewMockup;

/**
 * Takes a mockup out of the preview tool. Soft deleted, so the audit trail still names who did
 * it; the file stays on the disk, as with billboards.
 */
final class DeletePreviewMockup
{
    public function __invoke(PreviewMockup $mockup): void
    {
        $mockup->delete();
    }
}
