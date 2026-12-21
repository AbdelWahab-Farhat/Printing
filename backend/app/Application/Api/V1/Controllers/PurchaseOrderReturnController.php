<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Requests\PurchaseOrder\CreatePurchaseReturnRequest;
use App\Application\Api\V1\Requests\PurchaseOrder\ReversePurchaseReturnRequest;
use App\Application\Api\V1\Resources\PurchaseOrderResource;
use App\Application\Controller;
use App\Domain\PurchaseOrder\DTOs\CreatePurchaseReturnData;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderReturn;
use App\Domain\PurchaseOrder\PurchaseOrderService;
use App\Domain\PurchaseOrder\Queries\PurchaseOrderReturnables;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;

/**
 * Purchase order returns
 *
 * Handing received goods back to the vendor. Needs `purchase_orders.return` and
 * `purchase_orders.view`. See PURCHASE-ORDER-RETURNS.md.
 */
class PurchaseOrderReturnController extends Controller
{
    use ResponseTrait;

    public function __construct(
        private readonly PurchaseOrderReturnables $returnables,
        private readonly PurchaseOrderService $purchaseOrders,
    ) {}

    /**
     * What an order can return
     *
     * Per warehouse, each line's quantity still on the order's own cost layers, its item price,
     * its share of the costs on the vendor's bill, and whether it was funded; plus the most money
     * the returns together may take back. Empty until the order is completed.
     */
    public function returnables(PurchaseOrder $purchaseOrder): JsonResponse
    {
        return $this->success(($this->returnables)($purchaseOrder));
    }

    /**
     * Return goods to the vendor
     *
     * Takes the chosen units off the shelf from the order's own cost layers and settles the money:
     * the vendor's debt goes down by the refund. With `cash_refund` the vendor's cash also comes
     * into the named drawer in the same step (needs `vendors.payments.record`), up to what the
     * return leaves the vendor owing back; a refused refund saves no return. Refused for an order
     * not yet received, one from before the treasury, a line an older investor deal funded, or more
     * than is left on the order's layers in that warehouse. The refund on lines the fund bought goes
     * back to the fund, and `loss_borne_by` says who takes their loss. A repeated
     * `client_token` returns the first return.
     */
    public function store(CreatePurchaseReturnRequest $request, PurchaseOrder $purchaseOrder): JsonResponse
    {
        $this->purchaseOrders->createReturn(
            $purchaseOrder,
            CreatePurchaseReturnData::fromArray($request->validated(), (int) $request->user()->id),
        );

        return $this->created(
            new PurchaseOrderResource($this->purchaseOrders->find((int) $purchaseOrder->getKey())),
            'تم تسجيل المرتجع بنجاح',
        );
    }

    /**
     * Undo a return
     *
     * Puts the stock back on the layers it was drawn from and restores what the vendor is owed.
     * Refused when already undone, or while a cash refund recorded on the order depends on it —
     * reverse that refund first. A later payment never blocks it. A reason is required.
     */
    public function reverse(
        ReversePurchaseReturnRequest $request,
        PurchaseOrder $purchaseOrder,
        PurchaseOrderReturn $return,
    ): JsonResponse {
        $this->purchaseOrders->reverseReturn(
            $purchaseOrder,
            $return,
            trim((string) $request->validated('reason')),
            (int) $request->user()->id,
        );

        return $this->success(
            new PurchaseOrderResource($this->purchaseOrders->find((int) $purchaseOrder->getKey())),
            'تم إلغاء المرتجع',
        );
    }
}
