<?php

declare(strict_types=1);

namespace App\Domain\Preview\Actions;

use App\Domain\Preview\DTOs\PreviewMockupData;
use App\Domain\Preview\Models\PreviewMockup;

/**
 * Edits a mockup's fields. **A field left out is a field left alone** — see
 * {@see PreviewMockupData}. The picture has its own action, {@see ReplacePreviewMockupImage}.
 */
final class UpdatePreviewMockup
{
    public function __invoke(PreviewMockup $mockup, PreviewMockupData $data): PreviewMockup
    {
        $mockup->update($data->toAttributes());

        return $mockup->refresh();
    }
}
