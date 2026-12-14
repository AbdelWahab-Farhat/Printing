<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Requests\InstantPrice\AcknowledgeInstantPricesRequest;
use App\Application\Api\V1\Requests\InstantPrice\InstantPriceBoardRequest;
use App\Application\Api\V1\Resources\InstantPriceCardResource;
use App\Application\Api\V1\Resources\InstantPriceReadershipResource;
use App\Application\Controller;
use App\Domain\Catalog\Models\Product;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Actions\AcknowledgeInstantPrices;
use App\Domain\Order\Queries\InstantPriceBoard;
use App\Domain\Order\Queries\InstantPriceReaders;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * @tags Instant sale prices
 *
 * «البيع الفوري» on the home screen — the instant-sale prices, what changed since the employee
 * last looked, and «تم الاطلاع على السعر الجديد» (INSTANT-PRICES-HANDOVER.md).
 */
class InstantPriceController extends Controller
{
    use ResponseTrait;

    /**
     * Instant-sale prices
     *
     * Every product the counter may sell, with its sizes, their prices and whether the branch's
     * warehouse holds them, compared with what this employee last saw. `meta.branch` and
     * `meta.warehouse` say where the stock was read — both null when the employee has no branch
     * to sell from, and then every size's availability is null too.
     */
    public function board(InstantPriceBoardRequest $request, InstantPriceBoard $board): JsonResponse
    {
        $branchId = $request->validated('branch_id');

        $result = $board->for($this->actor($request), $branchId === null ? null : (int) $branchId);

        return $this->successWithMeta(
            InstantPriceCardResource::collection($result->cards),
            [
                'branch' => $result->branchId === null ? null : ['id' => $result->branchId, 'name' => $result->branchName],
                'warehouse' => $result->warehouseId === null ? null : ['id' => $result->warehouseId, 'name' => $result->warehouseName],
            ],
        );
    }

    /**
     * Confirm reading a product's new prices
     *
     * «تم الاطلاع على السعر الجديد». Send the `revision_id` the prices were shown with; 409 when
     * they have changed since — fetch them again. A repeat returns the first confirmation.
     */
    public function acknowledge(AcknowledgeInstantPricesRequest $request, Product $product, AcknowledgeInstantPrices $acknowledge): JsonResponse
    {
        $acknowledgement = $acknowledge($this->actor($request), $product, (int) $request->validated('revision_id'));

        return $this->success([
            'product_id' => (int) $acknowledgement->product_id,
            'revision_id' => (int) $acknowledgement->instant_price_revision_id,
            'acknowledged_at' => $acknowledgement->acknowledged_at?->toJSON(),
        ], 'تم تسجيل الاطلاع على السعر');
    }

    /**
     * Who read a product's latest instant-sale price change
     *
     * «الاطلاع على الأسعار» on the product page: the latest change, and every employee who
     * takes instant orders — `seen` (with `seen_at`), `not_seen`, or `not_required` when nothing
     * in it is new to them. `revision` is null for a product never on instant sale.
     */
    public function acknowledgements(Product $product, InstantPriceReaders $readers): JsonResponse
    {
        return $this->success(new InstantPriceReadershipResource($readers->for($product)));
    }

    private function actor(Request $request): User
    {
        /** @var User $user */
        $user = $request->user();

        return $user;
    }
}
