<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Requests\PreviewMockup;

use App\Domain\Preview\Models\PreviewMockup;

/**
 * Editing a mockup's fields.
 *
 * Extends the create request with every field optional — a field left out is a field left alone —
 * and without the image, which has its own route.
 */
class UpdatePreviewMockupRequest extends StorePreviewMockupRequest
{
    /**
     * @return array<string, array<int, mixed>>
     */
    public function rules(): array
    {
        $rules = parent::rules();

        unset($rules['image']);

        return $rules;
    }

    protected function requiredRule(): string
    {
        return 'sometimes';
    }

    protected function currentMockup(): ?PreviewMockup
    {
        $mockup = $this->route('mockup');

        return $mockup instanceof PreviewMockup ? $mockup : null;
    }
}
