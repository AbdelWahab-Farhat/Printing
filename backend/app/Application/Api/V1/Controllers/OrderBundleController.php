<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Controllers\Concerns\ReadsAuditTrail;
use App\Application\Api\V1\Requests\Audit\ActivityLogFilterRequest;
use App\Application\Api\V1\Requests\OrderBundle\AttachOrdersToBundleRequest;
use App\Application\Api\V1\Requests\OrderBundle\StoreBundledOrdersRequest;
use App\Application\Api\V1\Requests\OrderBundle\StoreOrderBundleRequest;
use App\Application\Api\V1\Requests\OrderBundle\UpdateOrderBundleRequest;
use App\Application\Api\V1\Resources\OrderBundleResource;
use App\Application\Controller;
use App\Domain\Audit\AuditService;
use App\Domain\Carrier\CarrierService;
use App\Domain\Identity\Models\User;
use App\Domain\Order\DTOs\OrderBundleData;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use App\Domain\Order\OrderService;
use App\Domain\Order\Queries\OrderBundleFilters;
use App\Domain\PrintSchedule\PrintScheduleService;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Order bundles
 *
 * One customer's orders that are placed, followed and shipped together.
 */
class OrderBundleController extends Controller
{
    use ReadsAuditTrail, ResponseTrait;

    public function __construct(
        private readonly OrderService $orders,
        // Wired in here and not in the domain for the reason `OrderController` gives: `Order` may
        // not know that a carrier exists.
        private readonly CarrierService $carrier,
        // Wired in here for the same reason: `Order` may not import `PrintSchedule`.
        private readonly PrintScheduleService $printSchedule,
    ) {}

    /**
     * List bundles
     *
     * Newest first. Each row carries its figures (`orders_count`, `status_counts`, `totals`,
     * `readiness`) but not its orders. Filter with `customer_id`, `has_open_orders` (`1` for bundles
     * with at least one order not yet closed) and `state`: `open` (an order still to deliver),
     * `not_ready` (an order still to finish) or `ready` (all finished, one still to deliver);
     * cancelled and rejected orders are left out of all three, and an unknown value is ignored.
     *
     * `search` takes a number, exact: the bundle's own or that of an order in it; a code: the
     * bundle's or the customer's; the start of a phone number (`09…`); or part of the customer's
     * name. `per_page` is clamped to 1-100.
     */
    public function index(Request $request): JsonResponse
    {
        $filters = OrderBundleFilters::fromArray($request->only(['search', 'customer_id', 'has_open_orders', 'state']));
        $perPage = min(max((int) $request->integer('per_page', 15), 1), 100);

        return $this->successWithPagination(
            OrderBundleResource::collection($this->orders->paginateBundles($filters, $perPage)),
        );
    }

    /**
     * Get one bundle
     *
     * With its customer, its orders (each drawn as in the orders list, with its carrier parcel),
     * the count per status and the money totals. Cancelled and rejected orders are listed and
     * counted but add nothing to the totals; `remaining_amount` never lets one order's overpayment
     * cancel another's debt. `readiness` says how many of the orders that count (`active_count`,
     * cancelled and rejected ones left out) are ready, and the state that makes the bundle.
     */
    public function show(OrderBundle $orderBundle): JsonResponse
    {
        return $this->success(new OrderBundleResource($this->withOrders($orderBundle)));
    }

    /**
     * Edit a bundle's notes
     *
     * The notes are the only field of a bundle that changes; its orders move in and out only
     * through the order endpoints.
     */
    public function update(UpdateOrderBundleRequest $request, OrderBundle $orderBundle): JsonResponse
    {
        $bundle = $this->orders->updateBundleNotes($orderBundle, $request->validated('notes'));
        $bundle->load(['customer', 'orderFigures']);

        return $this->success(new OrderBundleResource($bundle), 'تم تحديث المجموعة');
    }

    /**
     * A bundle's history
     *
     * The bundle's own changes only; its orders have their own histories. Filter with `event`,
     * `causer_id`, `from` and `to`.
     */
    public function logs(ActivityLogFilterRequest $request, OrderBundle $orderBundle, AuditService $audit): JsonResponse
    {
        return $this->auditTrailResponse($request, $orderBundle, $audit);
    }

    /**
     * Create a bundle
     *
     * The shared fields (customer, city, recipient, address, delivery payer) are written once at
     * the top level; each entry of `orders` holds only that order's own fields and may not be a
     * compensation order. One transaction: a refused order rolls everything back and the 422
     * names it (`orders.2.vendor_id`). The same `client_token` from the same customer returns the
     * first bundle instead of making another.
     */
    public function store(StoreOrderBundleRequest $request): JsonResponse
    {
        $bundle = $this->orders->createBundle(
            OrderBundleData::fromArray($request->validated()),
            $this->actor($request),
        );

        return $this->created(new OrderBundleResource($this->withOrders($bundle)), 'تم إنشاء المجموعة بنجاح');
    }

    /**
     * Add new orders to a bundle
     *
     * The same `orders` body as creating a bundle; the customer is the bundle's. All or nothing.
     */
    public function storeOrders(StoreBundledOrdersRequest $request, OrderBundle $orderBundle): JsonResponse
    {
        $bundle = $this->orders->addOrdersToBundle(
            $orderBundle,
            OrderBundleData::fromArray([...$request->validated(), 'customer_id' => $orderBundle->customer_id]),
            $this->actor($request),
        );

        return $this->created(new OrderBundleResource($this->withOrders($bundle)), 'تمت إضافة الطلبيات إلى المجموعة');
    }

    /**
     * Attach existing orders
     *
     * Takes 1-50 existing orders into the bundle, all or nothing: an order of another customer, an
     * instant order, one already in another bundle, a closed one or one in an open Nawris parcel
     * refuses the whole request with a 422 naming it. An order already in this bundle is skipped,
     * so a retry is safe. Returns the bundle with its orders.
     *
     * Each joining order takes the delivery details of the bundle's oldest open order (address,
     * recipient, who pays delivery); one that cannot refuses the whole request. One that would move
     * from «استلام مكتب» to «إعادة إرسال» is refused with `data.reason:
     * bundle_resend_needs_confirmation` until it is sent again with `confirm_bundle_resend: true`.
     */
    public function attach(AttachOrdersToBundleRequest $request, OrderBundle $orderBundle): JsonResponse
    {
        $bundle = $this->orders->attachOrdersToBundle(
            $orderBundle,
            array_map('intval', $request->validated('order_ids')),
            $this->actor($request),
            $request->boolean('confirm_bundle_resend'),
        );

        return $this->success(new OrderBundleResource($this->withOrders($bundle)), 'تمت إضافة الطلبيات إلى المجموعة');
    }

    /**
     * Take an order out of a bundle
     *
     * The order stays as it is, with no bundle. Refused (422) when it is closed or in an open
     * Nawris parcel; an order that is not in this bundle is a 404. Returns the bundle with the
     * orders it still holds.
     */
    public function detach(OrderBundle $orderBundle, Order $order): JsonResponse
    {
        $bundle = $this->orders->detachOrderFromBundle($orderBundle, $order);

        return $this->success(new OrderBundleResource($this->withOrders($bundle)), 'تمت إزالة الطلبية من المجموعة');
    }

    /**
     * Delete a bundle
     *
     * Only while every order in it could still leave: otherwise a 422 naming the closed or parceled
     * orders. The orders stay, without a bundle.
     */
    public function destroy(OrderBundle $orderBundle): JsonResponse
    {
        $this->orders->deleteBundle($orderBundle);

        return $this->successMessage('تم حذف المجموعة');
    }

    /**
     * The bundle with its orders drawn the way the orders list draws them: the relations are
     * loaded once for the whole collection, and the carrier's parcel codes are read in one query
     * and hung on each order, exactly as `OrderController` does for a page of orders.
     */
    private function withOrders(OrderBundle $bundle): OrderBundle
    {
        $bundle->load(['customer', 'orders' => fn ($orders) => $orders->orderBy('id')]);
        $this->orders->loadForListing($bundle->orders);

        $codes = $this->carrier->parcelCodesFor($bundle->orders->map(fn (Order $order) => (int) $order->getKey())->all());

        $placements = $this->printSchedule->placementsFor($bundle->orders->map(fn (Order $order) => (int) $order->getKey())->all());

        foreach ($bundle->orders as $order) {
            if (isset($codes[(int) $order->getKey()])) {
                $order->setAttribute('nawris_parcel', $codes[(int) $order->getKey()]);
            }
            $order->setAttribute('print_schedule', $placements[(int) $order->getKey()] ?? null);
        }

        return $bundle;
    }

    private function actor(Request $request): ?User
    {
        $user = $request->user();

        return $user instanceof User ? $user : null;
    }
}
