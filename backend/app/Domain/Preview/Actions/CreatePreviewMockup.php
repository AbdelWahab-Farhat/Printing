<?php

declare(strict_types=1);

namespace App\Domain\Preview\Actions;

use App\Domain\Preview\DTOs\PreviewMockupData;
use App\Domain\Preview\Models\PreviewMockup;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;

final class CreatePreviewMockup
{
    public function __construct(private readonly UploadPreviewMockupImage $uploadImage) {}

    public function __invoke(PreviewMockupData $data, UploadedFile $image, ?int $createdBy = null): PreviewMockup
    {
        return DB::transaction(function () use ($data, $image, $createdBy): PreviewMockup {
            $mockup = new PreviewMockup([
                ...($this->uploadImage)($image),
                // New items go to the end unless a position was sent.
                'sort_order' => ((int) PreviewMockup::query()->max('sort_order')) + (PreviewMockup::query()->exists() ? 1 : 0),
                'is_active' => true,
                ...$data->toAttributes(),
            ]);

            // Not fillable: who added an item is stamped from the signed-in user, never sent.
            $mockup->created_by = $createdBy;
            $mockup->save();

            return $mockup->refresh();
        });
    }
}
