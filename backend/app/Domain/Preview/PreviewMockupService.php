<?php

declare(strict_types=1);

namespace App\Domain\Preview;

use App\Domain\Preview\Actions\CreatePreviewMockup;
use App\Domain\Preview\Actions\DeletePreviewMockup;
use App\Domain\Preview\Actions\ReorderPreviewMockups;
use App\Domain\Preview\Actions\ReplacePreviewMockupImage;
use App\Domain\Preview\Actions\UpdatePreviewMockup;
use App\Domain\Preview\DTOs\PreviewMockupData;
use App\Domain\Preview\Models\PreviewMockup;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Http\UploadedFile;

/**
 * The Preview module's public front door — the products the design preview tool offers.
 *
 * Two read methods rather than one with a flag: `active()` answers the preview tool (staff and
 * customers), `all()` answers the management screen, which must also see switched-off items.
 */
class PreviewMockupService
{
    public function __construct(
        private readonly CreatePreviewMockup $createMockup,
        private readonly UpdatePreviewMockup $updateMockup,
        private readonly ReplacePreviewMockupImage $replaceImage,
        private readonly DeletePreviewMockup $deleteMockup,
        private readonly ReorderPreviewMockups $reorderMockups,
    ) {}

    /**
     * What the preview tool is sent: switched-on items in the order staff arranged.
     *
     * @return Collection<int, PreviewMockup>
     */
    public function active(): Collection
    {
        return PreviewMockup::query()->active()->ordered()->get();
    }

    /**
     * Every item, including the ones switched off.
     *
     * @return Collection<int, PreviewMockup>
     */
    public function all(): Collection
    {
        return PreviewMockup::query()->ordered()->get();
    }

    public function create(PreviewMockupData $data, UploadedFile $image, ?int $createdBy = null): PreviewMockup
    {
        return ($this->createMockup)($data, $image, $createdBy);
    }

    public function update(PreviewMockup $mockup, PreviewMockupData $data): PreviewMockup
    {
        return ($this->updateMockup)($mockup, $data);
    }

    public function replaceImage(PreviewMockup $mockup, UploadedFile $image): PreviewMockup
    {
        return ($this->replaceImage)($mockup, $image);
    }

    public function delete(PreviewMockup $mockup): void
    {
        ($this->deleteMockup)($mockup);
    }

    /**
     * @param  list<int>  $ids  in the order they should appear
     */
    public function reorder(array $ids): void
    {
        ($this->reorderMockups)($ids);
    }
}
