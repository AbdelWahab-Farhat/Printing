<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Requests\PreviewMockup\ReorderPreviewMockupsRequest;
use App\Application\Api\V1\Requests\PreviewMockup\ReplacePreviewMockupImageRequest;
use App\Application\Api\V1\Requests\PreviewMockup\StorePreviewMockupRequest;
use App\Application\Api\V1\Requests\PreviewMockup\UpdatePreviewMockupRequest;
use App\Application\Api\V1\Resources\PreviewMockupResource;
use App\Application\Controller;
use App\Domain\Preview\DTOs\PreviewMockupData;
use App\Domain\Preview\Models\PreviewMockup;
use App\Domain\Preview\PreviewMockupService;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;

/**
 * Preview mockups
 *
 * The products the design preview tool draws a customer's artwork on: a photo, the product's
 * real size and margins, and where its face sits in the photo.
 *
 * **Reading is open to every signed-in staff member**, because the tool itself has no permission;
 * everything else is guarded by `preview_mockups.manage`. Like a billboard, an item is genuinely
 * deletable — nothing points at it.
 */
class PreviewMockupController extends Controller
{
    use ResponseTrait;

    public function __construct(private readonly PreviewMockupService $previews) {}

    /**
     * List the items the preview tool offers
     *
     * **Active items only**, in the order staff arranged them. No permission needed.
     */
    public function index(): JsonResponse
    {
        return $this->success(PreviewMockupResource::collection($this->previews->active()));
    }

    /**
     * List every item
     *
     * For the management screen: **switched-off items included**, in the same order.
     */
    public function all(): JsonResponse
    {
        return $this->success(PreviewMockupResource::collection($this->previews->all()));
    }

    /**
     * Add an item
     *
     * Send as `multipart/form-data` with the `image` and the fields. Booleans go as `1`/`0`.
     * The printable area (size minus margins) must be larger than zero and the face box must be
     * a non-empty rectangle inside the image.
     */
    public function store(StorePreviewMockupRequest $request): JsonResponse
    {
        $mockup = $this->previews->create(
            PreviewMockupData::fromArray($request->validated()),
            $request->file('image'),
            $request->user()?->getAuthIdentifier(),
        );

        return $this->created(new PreviewMockupResource($mockup), 'تم إضافة الصنف');
    }

    /**
     * Edit an item
     *
     * **A field left out is a field left alone.** The cross-field checks (margins against size,
     * face box) use the stored value for anything not sent. The picture has its own route.
     */
    public function update(UpdatePreviewMockupRequest $request, PreviewMockup $mockup): JsonResponse
    {
        $updated = $this->previews->update($mockup, PreviewMockupData::fromArray($request->validated()));

        return $this->success(new PreviewMockupResource($updated), 'تم تحديث الصنف');
    }

    /**
     * Replace an item's picture
     *
     * Send as `multipart/form-data`. The row points at the new file, so its URL changes and no
     * app serves a stale cached photo.
     */
    public function replaceImage(ReplacePreviewMockupImageRequest $request, PreviewMockup $mockup): JsonResponse
    {
        $updated = $this->previews->replaceImage($mockup, $request->file('image'));

        return $this->success(new PreviewMockupResource($updated), 'تم تحديث الصورة');
    }

    /**
     * Remove an item
     */
    public function destroy(PreviewMockup $mockup): JsonResponse
    {
        $this->previews->delete($mockup);

        return $this->successMessage('تم حذف الصنف');
    }

    /**
     * Save the order
     *
     * The whole order in one call: `ids` in the order they should appear, written as
     * `sort_order` 0, 1, 2, … Ids left out keep their position.
     */
    public function reorder(ReorderPreviewMockupsRequest $request): JsonResponse
    {
        /** @var list<int> $ids */
        $ids = array_map(intval(...), (array) $request->validated('ids'));

        $this->previews->reorder($ids);

        return $this->successMessage('تم حفظ الترتيب');
    }
}
