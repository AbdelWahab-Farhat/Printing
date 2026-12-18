<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Controllers\Concerns\ReadsAuditTrail;
use App\Application\Api\V1\Requests\Audit\ActivityLogFilterRequest;
use App\Application\Api\V1\Requests\Order\ChangeDeliveryPayerRequest;
use App\Application\Api\V1\Requests\Order\ChangeOrderCompensationRequest;
use App\Application\Api\V1\Requests\Order\ChangeOrderStatusRequest;
use App\Application\Api\V1\Requests\Order\ConfirmDepositReceiptRequest;
use App\Application\Api\V1\Requests\Order\ConfirmReadyMessageRequest;
use App\Application\Api\V1\Requests\Order\ConfirmReturnMessageRequest;
use App\Application\Api\V1\Requests\Order\ConfirmVendorMessageRequest;
use App\Application\Api\V1\Requests\Order\ManageOrderLinesRequest;
use App\Application\Api\V1\Requests\Order\RecordScrapLossRequest;
use App\Application\Api\V1\Requests\Order\RecordVendorCostRequest;
use App\Application\Api\V1\Requests\Order\ReinstateOrderRequest;
use App\Application\Api\V1\Requests\Order\ReviewOrderDesignRequest;
use App\Application\Api\V1\Requests\Order\SetOrderDesignFeeRequest;
use App\Application\Api\V1\Requests\Order\SetOrderShortagesRequest;
use App\Application\Api\V1\Requests\Order\StoreOrderDesignRequest;
use App\Application\Api\V1\Requests\Order\StoreOrderRequest;
use App\Application\Api\V1\Requests\Order\UndoOrderDeliveryRequest;
use App\Application\Api\V1\Requests\Order\UnsettleOrderRequest;
use App\Application\Api\V1\Requests\Order\UpdateOrderDesignColorsRequest;
use App\Application\Api\V1\Requests\Order\UpdateOrderRequest;
use App\Application\Api\V1\Resources\NawrisMoneySyncResource;
use App\Application\Api\V1\Resources\OrderDesignResource;
use App\Application\Api\V1\Resources\OrderResource;
use App\Application\Api\V1\Resources\ProductionCostEntryResource;
use App\Application\Controller;
use App\Domain\Audit\AuditService;
use App\Domain\Carrier\CarrierService;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Actions\DeleteOrder;
use App\Domain\Order\Actions\ManageOrderLines;
use App\Domain\Order\Actions\RestoreOrder;
use App\Domain\Order\DTOs\BundleSyncResult;
use App\Domain\Order\DTOs\OrderData;
use App\Domain\Order\Enums\CompensationReason;
use App\Domain\Order\Enums\DeliveryPayer;
use App\Domain\Order\Enums\OrderDesignStatus;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderDesign;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\OrderService;
use App\Domain\Order\Queries\OrderFilters;
use App\Domain\PrintSchedule\PrintScheduleService;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Orders
 *
 * A job of work: bags printed for a customer and got to them.
 *
 * An order moves through a state machine — جديدة، قيد التصميم، قيد الطباعة، جاهزة، نواقص، then
 * out for delivery or waiting at a branch, then delivered, returned or cancelled. Every legal
 * move is defined once, on `OrderStatus`, and each one costs its own permission so the business
 * can compose a designer, a printer and a delivery coordinator out of the catalogue.
 *
 * **Read `available_transitions` on an order rather than reimplementing the rules.** It is
 * already narrowed to what the signed-in user may do, so a client that renders exactly those
 * buttons can never offer a move the server will refuse.
 *
 * Money is never accepted from the client: line prices come from the catalogue's own quote, the
 * delivery price is copied from the destination city, and the totals are derived from the lines.
 */
class OrderController extends Controller
{
    use ReadsAuditTrail, ResponseTrait;

    public function __construct(
        private readonly OrderService $orders,
        // **The carrier is wired in here rather than inside the domain**, because `Order` may not
        // import `Carrier` — dependencies run one way — and because a carrier outage must never
        // roll back a status change that describes something physical.
        private readonly CarrierService $carrier,
        // Wired in here for the same reason: `Order` may not import `PrintSchedule`.
        private readonly PrintScheduleService $printSchedule,
    ) {}

    /**
     * List orders
     *
     * Newest first unless `sort=oldest`, which reads the queue from its far end — «ما الذي
     * ينتظر منذ أطول وقت؟». A `sort` naming neither falls back to newest rather than being
     * refused: a typo in a query string should not produce a screen with no orders on it.
     *
     * `search` matches the order number, the tracking number, or the customer's name, code or
     * phone. Filter with `status` (repeatable), `payment_status` (repeatable — `unpaid`,
     * `partially_paid`, `paid`, `overpaid`), `urgent` (`1` for the rush jobs, `0` for everything
     * else), `customer_id`, `city_id`, `bundle_id` (the orders of one bundle), `from` and `to`.
     */
    public function index(Request $request): JsonResponse
    {
        return $this->listing($request, archived: false);
    }

    /**
     * The archive
     *
     * Deleted orders, and only those — the same list, the same filters, the same sort and the
     * same envelope as `GET /orders`, so a client draws the archive with the screen it already
     * has. An order in here is one somebody said should never have been recorded: a duplicate, a
     * wrong number, a trial. «إلغاء تام» is the other thing, and those orders stay in the live
     * list wearing their status.
     *
     * Rows here carry `deleted_at` and deliberately carry **no** `available_transitions` and no
     * `progress`: an archived order does not move.
     */
    public function archive(Request $request): JsonResponse
    {
        return $this->listing($request, archived: true);
    }

    /**
     * One page of orders, from whichever of the two lists the route reached.
     *
     * **[$archived] comes from the endpoint, never from the query string**, and that is a guard
     * rather than a style. `OrderFilters` would read an `archived` key perfectly well if one were
     * let through `only()` below — and then `GET /orders?archived=1` would hand the whole archive
     * to anybody holding `orders.view`, walking straight past the `orders.archive.view` that the
     * archive route costs. The one filter this API will not take from the caller is the one that
     * decides which set is being read.
     */
    private function listing(Request $request, bool $archived): JsonResponse
    {
        $filters = OrderFilters::fromArray([
            ...$request->only([
                'search', 'status', 'payment_status', 'urgent', 'is_ready_message_sent', 'is_return_message_sent', 'sort',
                'customer_id', 'city_id', 'from', 'to', 'is_compensation', 'bundle_id',
                // INSTANT-ORDERS-PLAN.md §13 and §4.
                'order_type', 'warehouse_id', 'created_by', 'payment_method', 'late',
            ]),
            'archived' => $archived,
        ]);
        $perPage = min(max((int) $request->integer('per_page', 15), 1), 100);

        return $this->successWithPagination(
            OrderResource::collection($this->withScheduleTags($this->withParcelCodes($this->orders->paginate($filters, $perPage)))),
        );
    }

    /**
     * How many orders are in each status
     *
     * The number beside each row of the status filter. Accepts the same filters as the list —
     * `search`, `payment_status`, `urgent`, `customer_id`, `city_id`, `from`, `to` — so the counts
     * describe the set the user is actually looking at. `sort` is meaningless here and ignored:
     * a total does not have an order.
     *
     * `status` itself is ignored here on purpose: counts narrowed to the status already chosen
     * would every one of them equal the list's own length. `payment_status` is *not* ignored,
     * because it narrows a different axis — «كم طلبية غير مدفوعة في كل حالة؟» is a real question,
     * and it is the whole reason the two were never merged into one enum.
     *
     * Every status is present, zeros included. A missing key would leave a client choosing
     * between a blank and a zero, and those mean different things.
     */
    public function statusCounts(Request $request): JsonResponse
    {
        return $this->counts($request, archived: false);
    }

    /**
     * How many archived orders are in each status
     *
     * The chips above the archive, answering for the deleted orders exactly as `/orders/summary`
     * answers for the live ones, with the same filters and the same envelope.
     *
     * **Both rows of numbers move together.** The status counts and the payment counts are two
     * queries, and either could have been left describing the live list while the other described
     * the archive — two rows of figures about two different sets, side by side, with nothing on
     * the screen to say so. They share one `OrderFilters`, which is what stops it.
     */
    public function archiveStatusCounts(Request $request): JsonResponse
    {
        return $this->counts($request, archived: true);
    }

    /**
     * The chips for whichever of the two lists the route reached.
     *
     * [$archived] is the endpoint's own answer for the reason it is in {@see listing()}: taking
     * it from the query string would let `orders.view` count the archive.
     */
    private function counts(Request $request, bool $archived): JsonResponse
    {
        $filters = OrderFilters::fromArray([
            ...$request->only([
                'search', 'payment_status', 'urgent', 'is_ready_message_sent', 'is_return_message_sent',
                'customer_id', 'city_id', 'from', 'to', 'bundle_id',
                'order_type', 'warehouse_id', 'created_by', 'payment_method', 'late',
            ]),
            'archived' => $archived,
        ]);

        $counts = $this->orders->statusCounts($filters);
        $paymentCounts = $this->orders->paymentStatusCounts($filters);

        return $this->success([
            'counts' => $counts,
            'total' => array_sum($counts),
            // **A second axis, sent beside the first rather than folded into it.** «جاهزة» says
            // nothing about whether an order is paid, so the two sets of numbers describe the
            // same orders along lines that cross — which is exactly why the filter offers both.
            'payment_counts' => $paymentCounts,
        ]);
    }

    /**
     * Take an order
     *
     * Lines are priced by the catalogue, so `unit_price` is ignored for any product with listed
     * prices. A product the catalogue prices on request has no number to fall back on and
     * requires one.
     *
     * A non-zero `discount` needs the `orders.discount` permission and is refused with 403
     * without it. A non-zero `additional_cost` needs `orders.additional_cost`, its own grant
     * rather than the discount's — and it must name a reason, because that is the axis this
     * money is read along afterwards.
     *
     * `design_ids` attaches artwork from the customer's library as the order is taken — for the
     * customer who arrives with the file already agreed, so the order never has to visit
     * «قيد التصميم» to hold it. Versions are numbered in the order sent. All of it is one
     * transaction: a design belonging to another customer is a 422 and no order is created.
     */
    public function store(StoreOrderRequest $request): JsonResponse
    {
        $order = $this->orders->create(
            OrderData::fromArray($request->validated()),
            $this->actor($request),
        );

        return $this->created(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($order)))),
            'تم إنشاء الطلبية بنجاح',
        );
    }

    /**
     * Get one order
     *
     * Includes the lines, every design version and the full status timeline.
     *
     * Reads an archived order too — for somebody holding `orders.archive.view` on top of
     * `orders.view`; without it a deleted order is a 403 here, as it is on the two other read
     * endpoints. Every other route bound to an order stays 404 on one.
     *
     * Carries `stock_effect`: what deleting this order would put back on the shelf, or — if it is
     * already archived — what restoring it would take off again. A list row never carries it.
     */
    public function show(Order $order): JsonResponse
    {
        return $this->success(
            (new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($order)))))
                ->withStockEffect(),
        );
    }

    /**
     * Delete an order
     *
     * For the row that should never have been written — a duplicate, a wrong number, somebody's
     * trial. **Not a way of ending an order**: an order the customer cancelled is moved to «إلغاء
     * تام», which keeps it in the list with the reason attached, and a delete throws that reason
     * away because there was never anything to explain.
     *
     * The order moves to the archive, and whatever stock it still has drawn comes back to the
     * shelf it left — the exact cost layers, not an averaged batch. Read `stock_effect` on the
     * order first and show it: it names the sizes and the figures before anybody taps.
     *
     * Refused with 422 while money stands against the order that has not been reversed, and while
     * a parcel of it is still open with the carrier. Both are «افعل هذا أولاً» rather than «لا»,
     * and the message says which.
     *
     * **The action is asked for on the method rather than in the constructor**, the way
     * {@see logs()} asks for the audit service: it is wanted by two of a dozen endpoints, and
     * resolving it for every order request — including a list of twenty — buys nothing.
     */
    public function destroy(Request $request, Order $order, DeleteOrder $delete): JsonResponse
    {
        $deleted = ($delete)($order, $this->actor($request));

        return $this->success(
            (new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($deleted)))))
                ->withStockEffect(),
            'تم حذف الطلبية ونقلها إلى الأرشيف',
        );
    }

    /**
     * Restore an archived order
     *
     * Puts a deleted order back where it stood, **and takes its stock out of the warehouse
     * again** — because the delete put it back, and an order returning without its goods leaving
     * would leave the shelf claiming to hold bags that are in a customer's hands.
     *
     * **The cost may not be the cost it left with.** The new deduction eats today's FIFO layers
     * rather than the ones the original run consumed, so the order can come back priced
     * differently. That is said in `stock_effect` on the archived order, and it is not hidden.
     *
     * Refused with 422 when the warehouse the order drew from has since been retired, and when
     * the shelf no longer holds enough — with the shortfall named per size.
     */
    public function restore(Request $request, Order $order, RestoreOrder $restore): JsonResponse
    {
        $restored = ($restore)($order, $this->actor($request));

        return $this->success(
            (new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($restored)))))
                ->withStockEffect(),
            'تمت استعادة الطلبية',
        );
    }

    /**
     * Update an order
     *
     * Sending `items` replaces the whole set; omitting it leaves the lines untouched. The lines
     * close once printing starts, and the destination freezes once the parcel is with a courier
     * or a carrier.
     *
     * The customer cannot be changed: an order belongs to whoever placed it.
     *
     * **In a bundle**, a change to the address, the recipient's name or phone is copied to the
     * bundle's other orders; `meta.bundle_sync` names those updated and those skipped, with why.
     * When the copy would move other orders from «استلام مكتب» to «إعادة إرسال», the edit is
     * refused with 422 and `data.reason: bundle_resend_needs_confirmation`, naming them in
     * `data.orders`, until it is sent again with `confirm_bundle_resend: true`.
     */
    public function update(UpdateOrderRequest $request, Order $order): JsonResponse
    {
        $result = $this->orders->update(
            $order,
            OrderData::fromArray($request->validated()),
            $this->actor($request),
            $request->boolean('confirm_bundle_resend'),
        );

        return $this->successWithMeta(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($result->order)))),
            $this->bundleSyncMeta($result->bundleSync),
            'تم تحديث الطلبية بنجاح',
        );
    }

    /**
     * @return array<string, mixed>
     */
    private function bundleSyncMeta(?BundleSyncResult $sync): array
    {
        return $sync === null ? [] : ['bundle_sync' => $sync->toArray()];
    }

    /**
     * Move an order
     *
     * Refuses with 422 any move not on the map, and with 403 when the signed-in user lacks the
     * permission that status costs.
     *
     * **Dispatch is decided by the destination.** Sending either `office_pickup` or
     * `out_for_delivery` produces whichever one the order's city implies — the clerk says "it is
     * going out" and the address settles what that means.
     *
     * Cancelling requires `reason`.
     */
    public function changeStatus(ChangeOrderStatusRequest $request, Order $order): JsonResponse
    {
        $updated = $this->orders->changeStatus(
            $order,
            OrderStatus::from((string) $request->validated('status')),
            $request->validated('reason'),
            $this->actor($request),
            // Whatever this particular move asked for. Already narrowed by the request to the
            // keys the transition offered, so nothing reaches the domain that was not described.
            (array) $request->validated('fields', []),
        );

        $this->tellTheCarrier($updated);

        return $this->success(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated)))),
            "تم نقل الطلبية إلى «{$updated->status->label()}»",
        );
    }

    /**
     * Hands the parcel to Nawris once the move has already committed.
     *
     * **After the status change, never inside it**, and the ordering is the point: the order is
     * physically going out, so a carrier that is down, misconfigured or refusing must not undo
     * that. If lodging fails the exception surfaces — the clerk needs to know the parcel is not
     * with the carrier — and the order stays dispatched, findable through
     * `CarrierService::ordersNotLodged()` and retryable.
     *
     * Silent for everything that is not a Nawris delivery: an office pickup, an unmapped city, or
     * a deployment with no credentials yet. None of those is an error.
     */
    private function tellTheCarrier(Order $order): void
    {
        if (! $this->carrier->shouldDispatch($order)) {
            return;
        }

        if ($order->status === OrderStatus::OutForDelivery && $this->carrier->openParcelFor($order) === null) {
            $this->carrier->dispatchOrder($order);
        }
    }

    /**
     * Undo a cancellation
     *
     * Puts an order written off by mistake back **exactly where it stood** when it was
     * cancelled, read from its own timeline. There is no destination to send: an undo that let
     * a caller name one would be a second, unguarded way into statuses the state machine
     * deliberately makes unreachable from «إلغاء تام». Read `reinstate_to_label` on the order to
     * show somebody where it is going before they tap.
     *
     * **No stock moves.** The cancellation already credited the goods back to the shelf, and
     * this does not take them out again — putting the warehouse right afterwards is done by
     * hand, on purpose.
     *
     * The cancellation stays in the order's history with its reason; this move is written above
     * it, and the order stops carrying `cancelled_at` and `cancellation_reason`. `reason` here
     * is an optional note on that row.
     *
     * Refused with 422 on an order that is not cancelled, and on one whose timeline does not
     * record what it was cancelled from.
     */
    public function reinstate(ReinstateOrderRequest $request, Order $order): JsonResponse
    {
        $updated = $this->orders->reinstate(
            $order,
            $request->validated('reason'),
            $this->actor($request),
        );

        return $this->success(
            new OrderResource($this->orders->loadForDisplay($updated)),
            "تم التراجع عن الإلغاء، وأُعيدت الطلبية إلى «{$updated->status->label()}»",
        );
    }

    /**
     * Undo a settlement
     *
     * Takes an order in «تم التسوية» back to «تم الاستلام». The destination is fixed — the only
     * move into «تم التسوية» is from «تم الاستلام» — so there is nothing to send but `reason`,
     * which is required.
     *
     * **What it is for.** A payment reversal or refund that would leave a settled order owing is
     * refused with 422 until this has been done. The profit does not move; the investors' side
     * reads what the order has been paid, not its status.
     *
     * The settlement stays in the order's history; this move is written above it, and the order
     * stops carrying `settled_at` and `collected_amount`. Refused with 422 on an order that is
     * not settled. Read `can_unsettle` on the order to decide whether to draw the button.
     */
    public function unsettle(UnsettleOrderRequest $request, Order $order): JsonResponse
    {
        $updated = $this->orders->unsettle(
            $order,
            (string) $request->validated('reason'),
            $this->actor($request),
        );

        return $this->success(
            new OrderResource($this->orders->loadForDisplay($updated)),
            "تم التراجع عن التسوية، وأُعيدت الطلبية إلى «{$updated->status->label()}»",
        );
    }

    /**
     * Undo a delivery
     *
     * Takes an order in «تم الاستلام» back **exactly where it was delivered from** — «جاري
     * التوصيل», «استلام مكتب» or «راجع مكتب» — read from its own timeline. Send only `reason`,
     * which is required; read `undo_delivery_to_label` on the order to show where it is going.
     *
     * The investors' profit the delivery credited is reversed, and posted again on the next
     * delivery. Money taken at the door stays on the ledger. No stock moves.
     *
     * Refused with 422 on an order that is not delivered (a settled one is un-settled first), on
     * a partial delivery, on one whose timeline does not say where it came from, and on a
     * delivery Nawris reported — that one is corrected with the carrier.
     */
    public function undoDelivery(UndoOrderDeliveryRequest $request, Order $order): JsonResponse
    {
        // Asked here rather than in the domain: `Order` may not know that a carrier exists.
        $this->carrier->refuseIfCarrierReportedDelivery($order);

        $updated = $this->orders->undoDelivery(
            $order,
            (string) $request->validated('reason'),
            $this->actor($request),
        );

        return $this->success(
            new OrderResource($this->orders->loadForDisplay($updated)),
            "تم التراجع عن التسليم، وأُعيدت الطلبية إلى «{$updated->status->label()}»",
        );
    }

    /**
     * Correct an order's shortages
     *
     * What is missing from each line, and therefore what the customer is charged: a line is
     * billed for the quantity ordered less the quantity missing, at the price it was agreed at.
     * The price is never re-quoted for the smaller quantity — the shortage is the shop's, not
     * the customer's.
     *
     * **The set is replaced.** Send every line that is short; a line left out of the payload is
     * recorded as having nothing missing. That is how a shortage is un-recorded, and doing so
     * puts the invoice back to the number it was, exactly.
     *
     * Accepted while the order's lines are still open — «جديدة», «قيد التصميم», «نواقص» and
     * «قيد الطباعة» — and refused with 422 from «جاهزة» onwards, when the run has been made and
     * counted. If the invoice drops below what has already been collected, the order simply
     * reads as overpaid and the difference is refunded through the ledger.
     */
    /**
     * What this order is short of
     *
     * Line by line, against a warehouse's shelves — or against every warehouse at once when none
     * is named, which is the only figure available before an order has chosen one.
     *
     * **A read that decides nothing.** Moving an order still fails on its own terms if the stock
     * is not there; this exists so a screen can fill in the «نواقص» form with real numbers
     * instead of leaving somebody to work four of them out of one refusal. `suggested_shortage`
     * on each line is what to put in that line's box.
     *
     * `available_scope` says which question was answered — `warehouse` or `all_warehouses`. A sum
     * across sites is the weaker fact and must be labelled as one: three hundred spread over
     * three warehouses is not three hundred anybody can pick from one shelf.
     */
    public function stockShortfall(Request $request, Order $order): JsonResponse
    {
        $warehouseId = $request->integer('warehouse_id');

        return $this->success($this->orders->stockShortfallFor(
            $order,
            $warehouseId > 0 ? $warehouseId : null,
        ));
    }

    /**
     * Turn a compensation order on or off
     *
     * «طلبية تعويض»: the customer pays nothing for these goods — the total becomes 0, the lines
     * keep their prices, and the cost is reported as a compensation loss. Needs
     * `orders.compensation`, and is refused with 422 once the lines have closed («قيد الطباعة»
     * onwards). A discount or additional cost on the order must be removed first. See
     * Docs/orders/ORDER-COMPENSATION.md.
     */
    public function changeCompensation(ChangeOrderCompensationRequest $request, Order $order): JsonResponse
    {
        $on = $request->boolean('is_compensation');
        $reason = $request->validated('compensation_reason');
        $note = trim((string) ($request->validated('compensation_note') ?? ''));
        $original = $request->validated('compensates_order_id');

        $updated = $this->orders->changeCompensation(
            $order,
            $on,
            $reason === null ? null : CompensationReason::from((string) $reason),
            $note === '' ? null : $note,
            $original === null ? null : (int) $original,
            $request->user(),
        );

        return $this->success(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated)))),
            $on ? 'صارت الطلبية طلبية تعويض' : 'صارت الطلبية طلبية عادية',
        );
    }

    /**
     * Set the design fee
     *
     * «أجرة التصميم» — what the customer pays for the design, apart from «أجرة المصمم» on the
     * ticket. Needs `orders.design_fee`. A fee above zero makes the design «تصميم من عندنا»;
     * `0` clears it. Refused with 422 once the order is delivered, cancelled or rejected, and on a
     * compensation order. See Docs/orders/ORDER-DESIGN-FEE.md.
     */
    public function setDesignFee(SetOrderDesignFeeRequest $request, Order $order): JsonResponse
    {
        $updated = $this->orders->setDesignFee($order, $request->fee(), $request->user());

        return $this->success(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated)))),
            'تم تحديث أجرة التصميم',
        );
    }

    /**
     * Manage an order's lines
     *
     * "Manage order lines": each line's quantity and what it draws from the shelf, keyed by line
     * id — `{"lines": {"12": {"quantity": "250"}}}`, only the boxes that changed. The unit price
     * follows the quantity; none is sent. What each box may take, and why one is locked, is the
     * order's `manage_lines`, which this endpoint validates against.
     *
     * Moves the stock, restates the cost once the order is ready, re-posts the payments when the
     * total moves, and writes one `line_edits` row per changed line. 422 under the field's key
     * (`lines.12.quantity`) for anything the description refuses.
     *
     * **The action is asked for on the method**, as {@see destroy()} asks for its own: it asks the
     * carrier a question, and the carrier's service depends on the order service, so resolving
     * it in the constructor would be a cycle.
     */
    public function manageLines(ManageOrderLinesRequest $request, Order $order, ManageOrderLines $manage): JsonResponse
    {
        /** @var User $actor */
        $actor = $request->user();

        $updated = ($manage)($order, $request->changes(), $actor, $request->version());

        return $this->success(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated)))),
            'تم تحديث بنود الطلبية',
        );
    }

    /**
     * Preview managing an order's lines
     *
     * The same body as `PUT /orders/{order}/lines`, checked the same way, and nothing written:
     * every changed line's quantity, unit price and total before and after, and the order's
     * total before and after — what the confirmation shows before the save.
     */
    public function previewLines(ManageOrderLinesRequest $request, Order $order, ManageOrderLines $manage): JsonResponse
    {
        return $this->success($manage->preview($order, $request->changes(), $request->version())->toArray());
    }

    public function setShortages(SetOrderShortagesRequest $request, Order $order): JsonResponse
    {
        // Flattened by the request, which is where the scalar-or-pair shape was permitted.
        $updated = $this->orders->setShortages($order, $request->shortages(), $request->user());

        return $this->success(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated)))),
            'تم تحديث نواقص الطلبية',
        );
    }

    /**
     * Change who pays delivery
     *
     * «التوصيل على: المستلم / علينا». Open until the courier has collected — «جاري التوصيل»
     * included — and refused with 422 from «تم الاستلام» on. When we pay, the fee becomes the
     * order's own cost: its profit and the investors' share are worked out again in the same
     * request (Docs/orders/DELIVERY-PAYER.md).
     *
     * **Every order sharing its open Nawris parcel changes with it** — their parcel holds one
     * answer — and `also_changed` names them. Nawris is then told once. **A refusal never fails
     * the request**: the order says what was decided, and `carrier.warning` says the courier will
     * still charge as before, exactly as a payment's does.
     */
    public function changeDeliveryPayer(ChangeDeliveryPayerRequest $request, Order $order): JsonResponse
    {
        $payer = DeliveryPayer::from((string) $request->validated('delivery_paid_by'));
        $siblings = $order->delivery_paid_by === $payer ? [] : $this->carrier->parcelSiblingsOf($order);
        $changed = $order->delivery_paid_by !== $payer;

        $result = $this->orders->changeDeliveryPayer($order, $payer, $siblings);
        $updated = $result->order;

        $carrier = $changed && $this->carrier->shouldDispatch($updated)
            ? $this->carrier->tellAboutPayer($updated)
            : null;

        return $this->successWithMeta([
            'order' => new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated->refresh())))),
            'carrier' => $carrier !== null ? new NawrisMoneySyncResource($carrier) : null,
            'also_changed' => array_map(fn (Order $sibling): string => (string) $sibling->code, $siblings),
        ], $this->bundleSyncMeta($result->bundleSync), $payer === DeliveryPayer::Us ? 'صار التوصيل علينا' : 'صار التوصيل على المستلم');
    }

    /**
     * Confirm the ready message
     *
     * «هل أُبلِغ الزبون أنّ طلبه جاهز؟» — the one fact about an order that happens outside this
     * system. The message goes out on WhatsApp or by telephone, so nothing here can observe it:
     * what is recorded is the employee saying they sent it, together with their name and the
     * moment they said so.
     *
     * `sent: false` takes an earlier confirmation back, for the stray tap — same grant, and both
     * movements stay in the order's history.
     *
     * Accepted from the moment the order has been dispatched — «استلام مكتب» for a pickup,
     * «جاري التوصيل» for a delivery — and for the whole of its life afterwards. Refused with 422
     * before that, and `ready_message_applies` on the order says so in advance so the box is
     * never drawn on an order that would refuse it.
     */
    public function confirmReadyMessage(ConfirmReadyMessageRequest $request, Order $order): JsonResponse
    {
        $updated = $this->orders->markReadyMessageSent(
            $order,
            (bool) $request->validated('sent'),
            $this->actor($request),
        );

        return $this->success(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated)))),
            $updated->ready_message_sent_at === null
                ? 'أُلغي تأكيد إرسال رسالة الجاهزية'
                : 'تم تأكيد إرسال رسالة الجاهزية للزبون',
        );
    }

    /**
     * Confirm the return message
     *
     * «هل تواصلنا مع الزبون بعد أن رجعت طلبيته؟» — the employee saying they sent the return
     * message (why did you not receive it?) and asked the customer what went wrong.
     *
     * Accepted only while the order stands in «راجع لدى المندوب» or «راجع لدى شركة التوصيل»;
     * refused with 422 otherwise, and `return_message_applies` says so in advance. The mark is
     * cleared on every new entry into a return, so each return asks for its own message.
     * `sent: false` takes a stray tap back. Same grant as the ready message.
     */
    public function confirmReturnMessage(ConfirmReturnMessageRequest $request, Order $order): JsonResponse
    {
        $updated = $this->orders->markReturnMessageSent(
            $order,
            (bool) $request->validated('sent'),
            $this->actor($request),
        );

        return $this->success(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated)))),
            $updated->return_message_sent_at === null
                ? 'أُلغي تأكيد التواصل مع الزبون'
                : 'تم تأكيد التواصل مع الزبون',
        );
    }

    /**
     * Confirm the vendor message
     *
     * «هل أُرسلت الطلبية للمورد؟» — the employee saying they sent «رسالة المورد» (what to make,
     * how many, which colours) to the vendor of an outsourced order.
     *
     * Accepted only on an outsourced order in «جديدة», «قيد التصميم» or «قيد التصنيع»; refused
     * with 422 otherwise, and `vendor_message_applies` says so in advance. The mark is cleared on
     * every entry into «قيد التصميم», because a corrected design has to be sent again.
     * `sent: false` takes a stray tap back. Same grant as moving the order to «قيد التصنيع».
     */
    public function confirmVendorMessage(ConfirmVendorMessageRequest $request, Order $order): JsonResponse
    {
        $updated = $this->orders->markVendorMessageSent(
            $order,
            (bool) $request->validated('sent'),
            $this->actor($request),
        );

        return $this->success(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated)))),
            $updated->vendor_message_sent_at === null
                ? 'أُلغي تأكيد إرسال رسالة المورد'
                : 'تم تأكيد إرسال الطلبية للمورد',
        );
    }

    /**
     * Confirm the deposit was received
     *
     * «هل وصل العربون فعلاً؟» — and it is a different question from the order's status. Moving an
     * order to «عربون مدفوع» is the counter saying the customer paid, made on their word so the
     * job can start; this is a second employee saying they looked at the account and the money is
     * there, made whenever they get to it — an hour later, or after the bags have shipped.
     *
     * **The person who made the claim may not confirm it.** The domain refuses them with 422, and
     * `can_confirm_deposit` on the order says so in advance so the box is greyed rather than
     * tapped. At least two users therefore need this grant.
     *
     * `received: false` takes an earlier confirmation back, for the stray tap — **allowed to
     * anyone holding the grant, the claimer included**, because withdrawing a statement is not
     * making one. Both movements stay in the order's history.
     *
     * **Nothing is gated by the answer.** An order whose deposit is unconfirmed prints, ships and
     * is delivered exactly like one whose deposit was confirmed; what the flag feeds is the
     * accountant's own queue.
     */
    public function confirmDepositReceipt(ConfirmDepositReceiptRequest $request, Order $order): JsonResponse
    {
        $updated = $this->orders->confirmDepositReceipt(
            $order,
            (bool) $request->validated('received'),
            $this->actor($request),
        );

        return $this->success(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated)))),
            $updated->is_deposit_received
                ? 'تم تأكيد استلام العربون'
                : 'أُلغي تأكيد استلام العربون',
        );
    }

    /**
     * Propose a design
     *
     * Chosen from the customer's own library rather than uploaded here — upload it against the
     * customer first. Another customer's design is refused with 422.
     *
     * Each call adds the next version. Accepted while the order is «جديدة» or «قيد التصميم»,
     * and refused with 422 from «قيد الطباعة» onwards — the press is running against a settled
     * file, and changing it starts by sending the order back to design.
     *
     * The first version may also arrive with the order itself, through `design_ids` on
     * `POST /orders`.
     */
    public function storeDesign(StoreOrderDesignRequest $request, Order $order): JsonResponse
    {
        $design = $this->orders->addDesign(
            $order,
            (int) $request->validated('customer_design_id'),
            $request->validated('notes'),
        );

        return $this->created(
            new OrderDesignResource($design->load('customerDesign')),
            'تم إضافة التصميم بنجاح',
        );
    }

    /**
     * Change a design's print colors on this order
     *
     * The version holds a copy of its design's colors, taken when it was attached; this changes
     * that copy for this order alone and leaves the customer's library as it is. Send an empty
     * list to clear them. Refused with 422 from «قيد الطباعة» onwards, like the artwork itself.
     */
    public function updateDesignColors(
        UpdateOrderDesignColorsRequest $request,
        Order $order,
        OrderDesign $design,
    ): JsonResponse {
        $updated = $this->orders->updateDesignColors(
            $order,
            $design,
            $request->validated('print_colors'),
        );

        return $this->success(
            new OrderDesignResource($updated->load('customerDesign')),
            'تم تحديث ألوان الطباعة',
        );
    }

    /**
     * Approve or reject a design
     *
     * A version is judged once. Approving supersedes whatever was approved before, which is
     * recorded on the old version rather than erased. Rejecting requires `rejection_reason`.
     */
    public function reviewDesign(
        ReviewOrderDesignRequest $request,
        Order $order,
        OrderDesign $design,
    ): JsonResponse {
        $reviewed = $this->orders->reviewDesign(
            $order,
            $design,
            OrderDesignStatus::from((string) $request->validated('status')),
            $request->validated('rejection_reason'),
            $this->actor($request),
        );

        return $this->success(
            new OrderDesignResource($reviewed->load('customerDesign')),
            $reviewed->status === OrderDesignStatus::Approved
                ? 'تم اعتماد التصميم'
                : 'تم رفض التصميم',
        );
    }

    /**
     * Record scrap
     *
     * Bags spoiled producing this line — a misprint, a run gone wrong. Only possible once the
     * order has reached printing; refused with 422 before then.
     *
     * The cost is drawn from the same FIFO layers the line's own fulfillment used, never typed —
     * the number the storekeeper enters is a quantity, not a price.
     */
    public function storeScrapLoss(RecordScrapLossRequest $request, Order $order, OrderItem $item): JsonResponse
    {
        $entry = $this->orders->recordScrapLoss(
            $order,
            $item,
            (string) $request->validated('quantity'),
            (string) $request->validated('notes'),
            $this->actor($request),
        );

        return $this->created(new ProductionCostEntryResource($entry), 'تم تسجيل التلف بنجاح');
    }

    /**
     * Record a vendor cost after «جاهزة»
     *
     * For a وسيط line that went past «جاهزة» without a vendor cost — orders taken before that
     * move required one. Costs the line exactly as «جاهزة» would have, once; a line that already
     * has a cost is refused. Returns the order, whose `total_cogs` and `gross_profit` this moved.
     * See OUTSOURCED-PRODUCTS.md §6.2.
     */
    public function storeVendorCost(RecordVendorCostRequest $request, Order $order, OrderItem $item): JsonResponse
    {
        $updated = $this->orders->recordLateVendorCost($order, $item, (string) $request->validated('unit_cost'));

        return $this->success(
            new OrderResource($this->withScheduleTag($this->withParcelCode($this->orders->loadForDisplay($updated)))),
            'تم تسجيل تكلفة المورد',
        );
    }

    /**
     * An order's history
     *
     * Every change to the order, its lines, its designs and its status moves, newest first —
     * who made it and what it was before.
     *
     * Filter with `event`, `causer_id`, `from` and `to`.
     */
    public function logs(ActivityLogFilterRequest $request, Order $order, AuditService $audit): JsonResponse
    {
        return $this->auditTrailResponse($request, $order, $audit);
    }

    /**
     * The signed-in user, typed for the domain.
     *
     * The actions take the actor as an argument rather than reaching for the auth facade, so a
     * console command or a test can say who is acting without a global to set up.
     */
    private function actor(Request $request): ?User
    {
        $user = $request->user();

        return $user instanceof User ? $user : null;
    }

    /**
     * Hangs the carrier's parcel code on one order, for the resource to publish.
     *
     * **Here rather than in `OrderService`, and that is the architecture rather than taste.**
     * `Order` may not know that a carrier exists — the back-reference is the cycle RULES §3
     * forbids, and `CarrierService::ordersNotLodged()` refuses the same convenience in the same
     * words. A controller is the one place allowed to know both contexts, so this is where the
     * two are joined.
     *
     * Applied at **every** site that returns one order, not only `show`: the app patches a row in
     * the list from whatever a status change or an edit hands back, so an endpoint that omitted
     * the key would blank a code that is still perfectly true.
     */
    private function withParcelCode(Order $order): Order
    {
        $codes = $this->carrier->parcelCodesFor([(int) $order->getKey()]);

        if (isset($codes[(int) $order->getKey()])) {
            $order->setAttribute('nawris_parcel', $codes[(int) $order->getKey()]);
        }

        return $order;
    }

    /**
     * The same for a page of them, in one query rather than one per row.
     *
     * @template TPaginator of \Illuminate\Contracts\Pagination\LengthAwarePaginator<int, Order>
     *
     * @param  TPaginator  $orders
     * @return TPaginator
     */
    private function withParcelCodes($orders)
    {
        $codes = $this->carrier->parcelCodesFor(
            $orders->getCollection()->map(fn (Order $order) => (int) $order->getKey())->all(),
        );

        foreach ($orders->getCollection() as $order) {
            if (isset($codes[(int) $order->getKey()])) {
                $order->setAttribute('nawris_parcel', $codes[(int) $order->getKey()]);
            }
        }

        return $orders;
    }

    /**
     * Hangs the order's place in the active print schedule on it, for the resource to publish.
     *
     * Joined here for the reason `withParcelCode()` gives. Unlike the parcel, the key is always
     * written: `null` says "asked, not scheduled" where an absent key says "never asked".
     */
    private function withScheduleTag(Order $order): Order
    {
        $placements = $this->printSchedule->placementsFor([(int) $order->getKey()]);
        $order->setAttribute('print_schedule', $placements[(int) $order->getKey()] ?? null);

        return $order;
    }

    /**
     * The same for a page of them, in one query rather than one per row.
     *
     * @template TPaginator of \Illuminate\Contracts\Pagination\LengthAwarePaginator<int, Order>
     *
     * @param  TPaginator  $orders
     * @return TPaginator
     */
    private function withScheduleTags($orders)
    {
        $placements = $this->printSchedule->placementsFor(
            $orders->getCollection()->map(fn (Order $order) => (int) $order->getKey())->all(),
        );

        foreach ($orders->getCollection() as $order) {
            $order->setAttribute('print_schedule', $placements[(int) $order->getKey()] ?? null);
        }

        return $orders;
    }
}
