<?php

declare(strict_types=1);

namespace App\Domain\Order;

use App\Domain\Identity\Models\User;
use App\Domain\Order\Actions\AddOrderDesign;
use App\Domain\Order\Actions\AttachOrdersToBundle;
use App\Domain\Order\Actions\ChangeDeliveryPayer;
use App\Domain\Order\Actions\ChangeOrderCompensation;
use App\Domain\Order\Actions\ChangeOrderStatus;
use App\Domain\Order\Actions\ConfirmDepositReceipt;
use App\Domain\Order\Actions\CreateManufacturingCostRate;
use App\Domain\Order\Actions\CreateOrder;
use App\Domain\Order\Actions\CreateOrderBundle;
use App\Domain\Order\Actions\CreateOrdersInBundle;
use App\Domain\Order\Actions\DeleteOrderBundle;
use App\Domain\Order\Actions\DetachOrderFromBundle;
use App\Domain\Order\Actions\MarkOrderNotesRead;
use App\Domain\Order\Actions\MarkReadyMessageSent;
use App\Domain\Order\Actions\MarkReturnMessageSent;
use App\Domain\Order\Actions\MarkVendorMessageSent;
use App\Domain\Order\Actions\PayOrderFromWallet;
use App\Domain\Order\Actions\PlanStatusUndo;
use App\Domain\Order\Actions\RecordLateVendorCost;
use App\Domain\Order\Actions\RecordOrderPayment;
use App\Domain\Order\Actions\RecordScrapLoss;
use App\Domain\Order\Actions\RefundOrderPayment;
use App\Domain\Order\Actions\ReinstateCancelledOrder;
use App\Domain\Order\Actions\ReverseOrderPayment;
use App\Domain\Order\Actions\ReviewOrderDesign;
use App\Domain\Order\Actions\ReviewOrderPayment;
use App\Domain\Order\Actions\SetOrderDesignFee;
use App\Domain\Order\Actions\SetOrderShortages;
use App\Domain\Order\Actions\SettleOrderPayments;
use App\Domain\Order\Actions\SyncBundleDelivery;
use App\Domain\Order\Actions\UndoOrderDelivery;
use App\Domain\Order\Actions\UndoOrderStatus;
use App\Domain\Order\Actions\UnsettleOrder;
use App\Domain\Order\Actions\UnsettleOrderPayment;
use App\Domain\Order\Actions\UpdateManufacturingCostRate;
use App\Domain\Order\Actions\UpdateOrder;
use App\Domain\Order\Actions\UpdateOrderDesignColors;
use App\Domain\Order\Actions\WriteOffOrderBalance;
use App\Domain\Order\DTOs\BundleDeliveryValues;
use App\Domain\Order\DTOs\LineShortage;
use App\Domain\Order\DTOs\ManufacturingCostRateData;
use App\Domain\Order\DTOs\OrderBundleData;
use App\Domain\Order\DTOs\OrderData;
use App\Domain\Order\DTOs\OrderLineShortage;
use App\Domain\Order\DTOs\OrderPaymentData;
use App\Domain\Order\DTOs\UndoAnswers;
use App\Domain\Order\DTOs\UndoContext;
use App\Domain\Order\DTOs\UpdatedOrder;
use App\Domain\Order\Enums\CompensationReason;
use App\Domain\Order\Enums\DeliveryPayer;
use App\Domain\Order\Enums\OrderDesignStatus;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Enums\ShortageRevision;
use App\Domain\Order\Exceptions\BundleResendNeedsConfirmation;
use App\Domain\Order\Exceptions\CompensatedOrderIsInvalid;
use App\Domain\Order\Exceptions\CompensationCannotChange;
use App\Domain\Order\Exceptions\CompensationRequiresPermission;
use App\Domain\Order\Exceptions\CompensationTakesNoCharges;
use App\Domain\Order\Exceptions\DeliveryPayerCannotChange;
use App\Domain\Order\Exceptions\DepositConfirmationNeedsADeposit;
use App\Domain\Order\Exceptions\DepositConfirmationNeedsASecondPerson;
use App\Domain\Order\Exceptions\DesignFeeCannotChange;
use App\Domain\Order\Exceptions\DesignFeeRequiresPermission;
use App\Domain\Order\Exceptions\ReadyMessageNeedsAReadyOrder;
use App\Domain\Order\Exceptions\ReturnMessageNeedsAReturnedOrder;
use App\Domain\Order\Exceptions\ScrapRequiresAnActor;
use App\Domain\Order\Exceptions\VendorMessageNeedsAnOutsourcedOrder;
use App\Domain\Order\Models\ManufacturingCostRate;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use App\Domain\Order\Models\OrderDesign;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderPayment;
use App\Domain\Order\Models\OrderStatusTransition;
use App\Domain\Order\Models\ProductionCostEntry;
use App\Domain\Order\Queries\AwaitingHandoverQuery;
use App\Domain\Order\Queries\ManufacturingCostRateFilters;
use App\Domain\Order\Queries\ManufacturingCostRateListQuery;
use App\Domain\Order\Queries\OrderBundleFilters;
use App\Domain\Order\Queries\OrderBundleListQuery;
use App\Domain\Order\Queries\OrderCountQuery;
use App\Domain\Order\Queries\OrderFilters;
use App\Domain\Order\Queries\OrderListQuery;
use App\Domain\Order\Queries\OrderPaymentStatusCountsQuery;
use App\Domain\Order\Queries\OrderStatusCountsQuery;
use App\Domain\Order\Queries\OrderStockShortfallQuery;
use App\Domain\Order\Queries\OrderTotalsQuery;
use App\Domain\Order\Queries\PaymentFilterOptions;
use App\Domain\Order\Queries\PaymentReviewQueue;
use App\Domain\Order\Queries\PaymentSettlementQueue;
use App\Domain\Order\Queries\ProfitAttributionQuery;
use App\Domain\Order\Queries\StockPurchaseAttributionQuery;
use App\Domain\Order\Support\CheckoutDeposit;
use App\Domain\Order\Support\StatusUndoPlan;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;

/**
 * The Order module's public front door.
 *
 * Order depends on Catalog, Customer, Delivery and Identity, and reaches every one of them
 * through its service rather than its models. None of the four knows this module exists — which
 * is what lets an order gain a concept without the catalogue or the delivery map having to be
 * told.
 */
class OrderService
{
    public function __construct(
        private readonly CreateOrder $createOrder,
        private readonly CreateOrdersInBundle $createOrdersInBundle,
        private readonly CreateOrderBundle $createOrderBundle,
        private readonly AttachOrdersToBundle $attachOrdersToBundle,
        private readonly DetachOrderFromBundle $detachOrderFromBundle,
        private readonly DeleteOrderBundle $deleteOrderBundle,
        private readonly UpdateOrder $updateOrder,
        private readonly ChangeOrderStatus $changeStatus,
        // The only writer of a status that does not go through the one above — see its docblock
        // for why undoing a cancellation is not a move on the map.
        private readonly ReinstateCancelledOrder $reinstateOrder,
        // The same kind of undo, out of «تم التسوية» — see its docblock.
        private readonly UnsettleOrder $unsettleOrder,
        private readonly UndoOrderDelivery $undoDelivery,
        // «تراجع عن الحالة» — one step back from any status; see ORDER-STATUS-UNDO.md.
        private readonly PlanStatusUndo $planStatusUndo,
        private readonly UndoOrderStatus $undoStatus,
        private readonly SetOrderShortages $setShortages,
        private readonly MarkReadyMessageSent $markReadyMessageSent,
        private readonly MarkReturnMessageSent $markReturnMessageSent,
        private readonly MarkVendorMessageSent $markVendorMessageSent,
        private readonly MarkOrderNotesRead $markNotesRead,
        private readonly ConfirmDepositReceipt $confirmDepositReceipt,
        private readonly AddOrderDesign $addDesign,
        private readonly ReviewOrderDesign $reviewDesign,
        private readonly UpdateOrderDesignColors $updateDesignColors,
        private readonly RecordOrderPayment $recordPayment,
        private readonly RefundOrderPayment $refundPayment,
        private readonly PayOrderFromWallet $payFromWallet,
        private readonly ReverseOrderPayment $reversePayment,
        private readonly ReviewOrderPayment $reviewPayment,
        private readonly PaymentReviewQueue $reviewQueue,
        // «تسوية دفعة» — TREASURY-DESIGN §٢٣.
        private readonly SettleOrderPayments $settlePayments,
        private readonly UnsettleOrderPayment $unsettlePayment,
        private readonly PaymentSettlementQueue $settlementQueue,
        private readonly PaymentFilterOptions $paymentFilterOptions,
        private readonly WriteOffOrderBalance $writeOffBalance,
        private readonly CreateManufacturingCostRate $createManufacturingCostRate,
        private readonly UpdateManufacturingCostRate $updateManufacturingCostRate,
        private readonly RecordScrapLoss $recordScrapLoss,
        private readonly RecordLateVendorCost $recordLateVendorCost,
        private readonly OrderListQuery $listQuery,
        private readonly ProfitAttributionQuery $profitAttribution,
        private readonly StockPurchaseAttributionQuery $stockPurchaseAttribution,
        private readonly OrderCountQuery $count,
        private readonly OrderStockShortfallQuery $stockShortfall,
        private readonly OrderStatusCountsQuery $statusCounts,
        private readonly OrderPaymentStatusCountsQuery $paymentStatusCounts,
        private readonly OrderTotalsQuery $totals,
        private readonly ChangeDeliveryPayer $changeDeliveryPayer,
        private readonly SyncBundleDelivery $syncBundleDelivery,
        private readonly ChangeOrderCompensation $changeCompensation,
        private readonly SetOrderDesignFee $setDesignFee,
        private readonly ManufacturingCostRateListQuery $manufacturingCostRateListQuery,
    ) {}

    /**
     * @return LengthAwarePaginator<int, Order>
     */
    public function paginate(OrderFilters $filters, int $perPage = 15): LengthAwarePaginator
    {
        return ($this->listQuery)($filters, $perPage);
    }

    /**
     * One customer's own orders, newest first — what the customer app's «طلباتي» reads.
     *
     * **Here rather than as a relation on `Customer`.** Dependencies run one way: `Order` may
     * depend on `Customer` and never the reverse, so a `$customer->orders()` would point the
     * Customer context at this one. The confinement is the `where` below, and it is the whole of
     * what keeps one customer out of another's orders — the endpoints carry no customer id at
     * all, so nothing else could be.
     *
     * [$openOnly] narrows to the orders still moving. The statuses are passed in rather than
     * decided here, because «still moving» is a question in the *customer's* vocabulary — see
     * `CustomerOrderStage` — and this context does not know that vocabulary. [$firstStatuses]
     * is passed in for the same reason: groups of statuses, in rank order, whose orders come
     * before the rest — newest first within each group.
     *
     * @param  list<string>|null  $onlyStatuses
     * @param  list<list<string>>  $firstStatuses
     * @return LengthAwarePaginator<int, Order>
     */
    public function paginateForCustomer(
        int $customerId,
        int $perPage = 15,
        ?array $onlyStatuses = null,
        ?bool $depositOffered = null,
        array $firstStatuses = [],
    ): LengthAwarePaginator {
        $ranks = array_values(array_filter($firstStatuses, fn (array $group): bool => $group !== []));

        return Order::query()
            ->where('customer_id', $customerId)
            // **[$depositOffered] is «بانتظار العربون» before the deposit is chosen** — an accepted
            // app order still «جديدة» to the shop (`CustomerOrderStage::of()`). `true` adds those
            // to the statuses asked for, `false` takes them out: the stage filter and the stage a
            // card draws must agree, or «قيد التجهيز» would list an order wearing «بانتظار العربون».
            ->when($onlyStatuses !== null, fn ($q) => $q->where(function ($q) use ($onlyStatuses, $depositOffered): void {
                $q->whereIn('status', $onlyStatuses);

                if ($depositOffered === true) {
                    $q->orWhere(fn ($offered) => CheckoutDeposit::whereOfferedAfterReview($offered));
                }
            }))
            ->when($depositOffered === false, fn ($q) => $q->whereNot(
                fn ($offered) => CheckoutDeposit::whereOfferedAfterReview($offered),
            ))
            ->with('items')
            ->withCount('items')
            // The acceptance row, eager — each card asks `CustomerOrderStage::of()` without a
            // query of its own.
            ->withExists(['transitions as came_through_review' => fn ($t) => CheckoutDeposit::acceptance($t)])
            ->when($ranks !== [], fn ($q) => $q->orderByRaw(
                'case '.implode(' ', array_map(
                    fn (array $group, int $rank): string => 'when status in ('.implode(', ', array_fill(0, count($group), '?')).") then {$rank}",
                    $ranks,
                    array_keys($ranks),
                )).' else '.count($ranks).' end',
                array_merge(...$ranks),
            ))
            ->latest('id')
            ->paginate($perPage);
    }

    /**
     * One of a given customer's orders, or a 404.
     *
     * **Scoped in the query, never checked after the fact.** `Order::find()` followed by an
     * ownership test is the shape that goes wrong the day somebody forgets the test; a `where`
     * on the customer means a foreign id never becomes an object.
     */
    public function findForCustomer(int $customerId, int $orderId): Order
    {
        return Order::query()
            ->where('customer_id', $customerId)
            // منتج كل بندٍ بصوره، لصورة البند على الشاشة: استعلامان للطلبية كلها لا اثنان لكل بند.
            ->with(['items.product.images', 'transitions'])
            ->findOrFail($orderId);
    }

    /**
     * ملاحظات طلبيةٍ من طلبيات العميل، من الأقدم — ما كُتب عند المراجعة والرفض وحدهما
     * ({@see OrderStatusTransition::CUSTOMER_NOTE_STATUSES}).
     *
     * **وقراءتها تعلّمها مقروءة**، كفتح محادثةٍ في الدعم: قراءة الملاحظات هي ما يجعلها مقروءة،
     * وزرٌّ منفصل لذلك شيءٌ يُنسى. والمؤشّر يتقدّم إلى آخر ما حُمّل هنا — انظر
     * {@see MarkOrderNotesRead}.
     *
     * @return Collection<int, OrderStatusTransition>
     */
    public function readNotesForCustomer(int $customerId, int $orderId): Collection
    {
        $order = Order::query()->where('customer_id', $customerId)->findOrFail($orderId);
        $notes = $order->transitions()->notesForCustomer()->get();

        $lastShown = $notes->max('id');
        ($this->markNotesRead)($order, $lastShown === null ? null : (int) $lastShown);

        return $notes;
    }

    /**
     * How many orders sit in each status, under the same filters as the list beside it.
     *
     * @return array<string, int>
     */
    public function statusCounts(OrderFilters $filters): array
    {
        return ($this->statusCounts)($filters);
    }

    /**
     * How many orders answer one question, as a single number.
     *
     * The home board's «بانتظار رسالة الجاهزية» is this, run over the same {@see OrderFilters}
     * the screen behind the card runs — see {@see OrderCountQuery} for why that matters.
     */
    public function count(OrderFilters $filters): int
    {
        return ($this->count)($filters);
    }

    /**
     * «بانتظار التسليم» per stock item in one warehouse — see {@see AwaitingHandoverQuery}.
     *
     * @param  list<int>  $stockItemIds
     * @return array<int, string>
     */
    public function awaitingHandover(int $warehouseId, array $stockItemIds): array
    {
        return app(AwaitingHandoverQuery::class)->totals($warehouseId, $stockItemIds);
    }

    /**
     * The instant orders behind one shelf's «بانتظار التسليم».
     *
     * @return \Illuminate\Support\Collection<int, object>
     */
    public function awaitingHandoverOrders(int $warehouseId, int $stockItemId): \Illuminate\Support\Collection
    {
        return app(AwaitingHandoverQuery::class)->orders($warehouseId, $stockItemId);
    }

    /**
     * How many orders stand unpaid, part-paid, paid and overpaid, under the same filters.
     *
     * A second axis beside {@see statusCounts()} and never folded into it: «جاهزة» says nothing
     * about whether an order is paid, which is the whole reason the two were never merged into
     * one enum.
     *
     * @return array<string, int>
     */
    public function paymentStatusCounts(OrderFilters $filters): array
    {
        return ($this->paymentStatusCounts)($filters);
    }

    /**
     * How much work has come in: ever, today, and this month.
     *
     * Unfiltered on purpose — these are the shop's own numbers, not a view of a list somebody
     * is looking at.
     *
     * @return array{total: int, daily: int, monthly: int}
     */
    public function totals(): array
    {
        return ($this->totals)();
    }

    public function create(OrderData $data, ?User $actor = null): Order
    {
        if ($data->orderBundleId !== null) {
            $bundle = OrderBundle::query()->findOrFail($data->orderBundleId);

            return ($this->createOrdersInBundle)($bundle, [$data], $actor, scoped: false)->firstOrFail();
        }

        return ($this->createOrder)($data, $actor);
    }

    /**
     * A bundle with its first orders, all or nothing; a repeated `client_token` returns the
     * first bundle.
     */
    public function createBundle(OrderBundleData $data, ?User $actor = null): OrderBundle
    {
        return ($this->createOrderBundle)($data, $actor);
    }

    /**
     * New orders into a bundle that exists, all or nothing.
     */
    public function addOrdersToBundle(OrderBundle $bundle, OrderBundleData $data, ?User $actor = null): OrderBundle
    {
        ($this->createOrdersInBundle)($bundle, $data->ordersAsData(), $actor, scoped: true);

        return $bundle;
    }

    /**
     * Existing orders into a bundle, all or nothing. Each takes the bundle's delivery details; see
     * {@see SyncBundleDelivery::alignJoining()}.
     *
     * @param  list<int>  $orderIds
     */
    public function attachOrdersToBundle(OrderBundle $bundle, array $orderIds, ?User $actor = null, bool $confirmResend = false): OrderBundle
    {
        ($this->attachOrdersToBundle)($bundle, $orderIds, $actor, $confirmResend);

        return $bundle;
    }

    public function detachOrderFromBundle(OrderBundle $bundle, Order $order): OrderBundle
    {
        ($this->detachOrderFromBundle)($bundle, $order);

        return $bundle;
    }

    /**
     * Refused while an order in it is closed or out with the carrier; the orders themselves stay.
     */
    public function deleteBundle(OrderBundle $bundle): void
    {
        ($this->deleteOrderBundle)($bundle);
    }

    /**
     * @return LengthAwarePaginator<int, OrderBundle>
     */
    public function paginateBundles(OrderBundleFilters $filters, int $perPage = 15): LengthAwarePaginator
    {
        return (new OrderBundleListQuery)($filters, $perPage);
    }

    public function updateBundleNotes(OrderBundle $bundle, ?string $notes): OrderBundle
    {
        $bundle->fill(['notes' => $notes])->save();

        return $bundle;
    }

    /**
     * The relations a row of the orders list is drawn from, loaded once for a whole collection of
     * orders: the same set {@see OrderListQuery} eager-loads, for callers that already hold the
     * orders (a bundle's own).
     *
     * @param  Collection<int, Order>  $orders
     * @return Collection<int, Order>
     */
    public function loadForListing(Collection $orders): Collection
    {
        return $orders->load(OrderListQuery::relations())->loadCount(OrderListQuery::counts());
    }

    /**
     * Edit an order. In a bundle, the delivery details it changed are copied to the other orders in
     * the same transaction (ORDER-BUNDLES-DESIGN.md §11), and an edit that would move other orders
     * to «إعادة إرسال» needs [$confirmBundleResend].
     *
     * @throws BundleResendNeedsConfirmation
     */
    public function update(Order $order, OrderData $data, ?User $actor = null, bool $confirmBundleResend = false): UpdatedOrder
    {
        // An order in no bundle takes exactly the road it always did.
        if ($order->order_bundle_id === null) {
            return new UpdatedOrder(($this->updateOrder)($order, $data, $actor));
        }

        return DB::transaction(function () use ($order, $data, $actor, $confirmBundleResend): UpdatedOrder {
            $this->syncBundleDelivery->lockBundle($order);

            // Read again under the bundle lock: the order may have left the bundle meanwhile.
            $order->refresh();
            $before = BundleDeliveryValues::of($order);

            $this->syncBundleDelivery->guardResends($order, $data, $actor, $confirmBundleResend);

            $updated = ($this->updateOrder)($order, $data, $actor);

            return new UpdatedOrder($updated, $this->syncBundleDelivery->propagateEdit($updated, $before, $actor));
        });
    }

    /**
     * @param  array<string, mixed>  $fields  What the move asked for — artwork, and whatever a
     *                                        later path adds. See {@see TransitionFields}.
     */
    public function changeStatus(
        Order $order,
        OrderStatus $target,
        ?string $reason = null,
        ?User $actor = null,
        array $fields = [],
        ?string $batch = null,
    ): Order {
        return ($this->changeStatus)($order, $target, $reason, $actor, $fields, $batch);
    }

    /**
     * Undo a cancellation made by mistake, putting the order back exactly where it stood.
     *
     * The destination is read from the order's own timeline rather than accepted from the
     * caller, and no stock moves — see {@see ReinstateCancelledOrder}.
     */
    public function reinstate(Order $order, ?string $reason = null, ?User $actor = null): Order
    {
        return ($this->reinstateOrder)($order, $reason, $actor);
    }

    /**
     * Take a settled order back to «تم الاستلام», so money on it can be corrected.
     *
     * The destination is fixed and the reason required — see {@see UnsettleOrder}.
     */
    public function unsettle(Order $order, string $reason, ?User $actor = null): Order
    {
        return ($this->unsettleOrder)($order, $reason, $actor);
    }

    /**
     * Take a delivered order back to where it was delivered from — see {@see UndoOrderDelivery}.
     */
    public function undoDelivery(Order $order, string $reason, ?User $actor = null): Order
    {
        return ($this->undoDelivery)($order, $reason, $actor);
    }

    /**
     * What «تراجع عن الحالة» would do to this order — see {@see PlanStatusUndo}. Writes nothing.
     */
    public function planStatusUndo(Order $order, UndoContext $context = new UndoContext): StatusUndoPlan
    {
        return ($this->planStatusUndo)($order, $context);
    }

    /**
     * Take the order one step back — see {@see UndoOrderStatus}.
     */
    public function undoStatus(
        Order $order,
        OrderStatus $expected,
        string $reason,
        User $actor,
        UndoAnswers $answers,
        UndoContext $context,
    ): Order {
        return ($this->undoStatus)($order, $expected, $reason, $actor, $answers, $context);
    }

    /**
     * Correct what is missing from an order, and the invoice with it.
     *
     * @param  array<int|string, LineShortage>  $shortages  line id → what is missing from it, in
     *                                                      both the unit it was billed in and the
     *                                                      unit the shelf counts — see the DTO.
     * @param  ShortageRevision  $reason  defaults to a correction, which is what the order screen
     *                                    is: the two status paths name their own — see the enum.
     */
    public function setShortages(
        Order $order,
        array $shortages,
        ?User $actor = null,
        ShortageRevision $reason = ShortageRevision::Corrected,
    ): Order {
        return ($this->setShortages)($order, $shortages, $actor, $reason);
    }

    /**
     * Records that the customer was told their order is ready — or takes that back.
     *
     * @throws ReadyMessageNeedsAReadyOrder
     */
    /**
     * «التوصيل على: المستلم / علينا» on this order and on every order sharing its parcel — one
     * transaction, so a parcel never holds two answers. Telling the carrier is the caller's.
     *
     * The other orders of its bundle follow too, except those in another open parcel or closed;
     * they are named in the result's bundle sync.
     *
     * @param  list<Order>  $alongWith  the orders that share its open parcel, from the carrier
     *
     * @throws DeliveryPayerCannotChange
     */
    public function changeDeliveryPayer(Order $order, DeliveryPayer $payer, array $alongWith = []): UpdatedOrder
    {
        return DB::transaction(function () use ($order, $payer, $alongWith): UpdatedOrder {
            // The bundle row before any order, the lock order every bundle path keeps.
            $this->syncBundleDelivery->lockBundle($order);

            $changed = $order->delivery_paid_by !== $payer;

            foreach ($alongWith as $sibling) {
                ($this->changeDeliveryPayer)($sibling, $payer);
            }

            $updated = ($this->changeDeliveryPayer)($order, $payer);

            // The rest of the bundle follows a payer that moved (ORDER-BUNDLES-DESIGN.md §11).
            $sync = $changed
                ? $this->syncBundleDelivery->propagatePayer(
                    $updated,
                    array_map(fn (Order $sibling): int => (int) $sibling->getKey(), $alongWith),
                )
                : null;

            return new UpdatedOrder($updated, $sync);
        });
    }

    /**
     * «طلبية تعويض» on, with its reason and optional original, or off.
     *
     * @throws CompensationCannotChange
     * @throws CompensationRequiresPermission
     * @throws CompensationTakesNoCharges
     * @throws CompensatedOrderIsInvalid
     */
    public function changeCompensation(
        Order $order,
        bool $isCompensation,
        ?CompensationReason $reason,
        ?string $note,
        ?int $originalId,
        ?User $actor,
    ): Order {
        return ($this->changeCompensation)($order, $isCompensation, $reason, $note, $originalId, $actor);
    }

    /**
     * «أجرة التصميم» — what the customer pays for the design. ORDER-DESIGN-FEE.md.
     *
     * @throws DesignFeeRequiresPermission
     * @throws DesignFeeCannotChange
     */
    public function setDesignFee(Order $order, string $fee, ?User $actor): Order
    {
        return ($this->setDesignFee)($order, $fee, $actor);
    }

    public function markReadyMessageSent(Order $order, bool $sent, ?User $actor = null): Order
    {
        return ($this->markReadyMessageSent)($order, $sent, $actor);
    }

    /**
     * Records that the customer was contacted about their returned order — or takes that back.
     *
     * @throws ReturnMessageNeedsAReturnedOrder
     */
    public function markReturnMessageSent(Order $order, bool $sent, ?User $actor = null): Order
    {
        return ($this->markReturnMessageSent)($order, $sent, $actor);
    }

    /**
     * Records that the vendor of an outsourced order was sent the job — or takes that back.
     *
     * @throws VendorMessageNeedsAnOutsourcedOrder
     */
    public function markVendorMessageSent(Order $order, bool $sent, ?User $actor = null): Order
    {
        return ($this->markVendorMessageSent)($order, $sent, $actor);
    }

    /**
     * Records that somebody checked the account and the عربون is there — or takes that back.
     *
     * @throws DepositConfirmationNeedsADeposit
     * @throws DepositConfirmationNeedsASecondPerson
     */
    public function confirmDepositReceipt(Order $order, bool $received, ?User $actor = null): Order
    {
        return ($this->confirmDepositReceipt)($order, $received, $actor);
    }

    public function addDesign(Order $order, int $customerDesignId, ?string $notes = null): OrderDesign
    {
        return ($this->addDesign)($order, $customerDesignId, $notes);
    }

    public function reviewDesign(
        Order $order,
        OrderDesign $design,
        OrderDesignStatus $verdict,
        ?string $reason = null,
        ?User $actor = null,
    ): OrderDesign {
        return ($this->reviewDesign)($order, $design, $verdict, $reason, $actor);
    }

    /**
     * @param  array<int, mixed>|null  $colors
     */
    public function updateDesignColors(Order $order, OrderDesign $design, ?array $colors): OrderDesign
    {
        return ($this->updateDesignColors)($order, $design, $colors);
    }

    /**
     * The code each of these orders is written by, keyed by id — for «محفظتي», whose rows name
     * the order they paid or refunded without the wallet reaching into orders. A deleted order
     * keeps its code: the money it moved is still on the wallet's page.
     *
     * @param  list<int>  $orderIds
     * @return array<int, string>
     */
    public function codesOf(array $orderIds): array
    {
        if ($orderIds === []) {
            return [];
        }

        return Order::query()
            ->withTrashed()
            ->whereKey($orderIds)
            ->pluck('code', 'id')
            ->mapWithKeys(fn ($code, $id): array => [(int) $id => (string) $code])
            ->all();
    }

    /**
     * The branch an order is waiting at, or null — for the account picker's «تلقائي», which
     * names that branch's cash box (TREASURY-DESIGN §١٩).
     */
    public function pickupOfficeOf(int $orderId): ?int
    {
        return Order::query()->find($orderId)?->pickupOfficeId();
    }

    /**
     * An order's money ledger, oldest first.
     *
     * Not paginated: an order's entries are counted on one hand, and a page boundary through a
     * ledger would hide the reversal that explains the entry above it.
     *
     * @return Collection<int, OrderPayment>
     */
    public function payments(Order $order): Collection
    {
        $payments = $order->payments()->with([
            'recorder',
            'reviewer',
            'reversal',
            'reversedPayment',
            'treasuryAccount',
            ...self::SETTLEMENT_RELATIONS,
        ])->get();

        // The order's status decides whether a payment may still be settled on its own (§٢٣).
        // Handed to every row rather than asked once per row.
        return $payments->each(fn (OrderPayment $payment) => $payment->setRelation('order', $order));
    }

    /** What a payment's «تسوية دفعة» block reads — see `OrderPaymentResource`. */
    public const SETTLEMENT_RELATIONS = [
        'standingSettlement.toAccount',
        'standingSettlement.recorder',
        'standingSettlement.movements',
    ];

    /**
     * «تسوية دفعة» — one or several payments' money to the account it reached, before their
     * orders are settled. See {@see SettleOrderPayments}.
     *
     * @param  list<array{payment_id: int, fee?: ?string}>  $rows
     * @return Collection<int, OrderPayment>
     */
    public function settlePayments(array $rows, ?int $accountId, ?User $actor = null): Collection
    {
        return ($this->settlePayments)($rows, $accountId, $actor)
            ->load(['order.customer', 'recorder', 'reviewer', 'reversal', 'treasuryAccount', ...self::SETTLEMENT_RELATIONS]);
    }

    /**
     * Takes a payment's «تسوية دفعة» back. See {@see UnsettleOrderPayment}.
     */
    public function unsettlePayment(Order $order, OrderPayment $payment, string $reason, ?User $actor = null): OrderPayment
    {
        return ($this->unsettlePayment)($order, $payment, $reason, $actor)
            ->load(['order.customer', 'recorder', 'reviewer', 'reversal', 'treasuryAccount', ...self::SETTLEMENT_RELATIONS]);
    }

    /**
     * «تسوية الدفعات» — the page's list and what it adds up to.
     *
     * @param  array{state?: ?string, from?: ?string, to?: ?string, account_id?: ?int, q?: ?string}  $filters
     * @return array{page: LengthAwarePaginator<int, OrderPayment>, totals: array{amount_total: string}}
     */
    public function paymentSettlementQueue(array $filters, int $perPage): array
    {
        return [
            'page' => $this->settlementQueue->page($filters, $perPage),
            'totals' => $this->settlementQueue->totals($filters),
        ];
    }

    /**
     * ما تعرضه ورقة الفلتر في «مراجعة وتسوية الدفعات».
     *
     * @return array{kinds: list<array{label: string, method: ?string, account_id: ?int}>, accounts: list<array<string, mixed>>, recorders: list<array{id: int, name: string}>, settlers: list<array{id: int, name: string}>}
     */
    public function paymentFilterOptions(): array
    {
        return $this->paymentFilterOptions->all();
    }

    public function recordPayment(Order $order, OrderPaymentData $data, ?User $actor = null): OrderPayment
    {
        return ($this->recordPayment)($order, $data, $actor);
    }

    public function refundPayment(Order $order, OrderPaymentData $data, ?User $actor = null): OrderPayment
    {
        return ($this->refundPayment)($order, $data, $actor);
    }

    /**
     * «الدفع من المحفظة» — see {@see PayOrderFromWallet}. `$amount` null pays as much as the wallet
     * and the debt both allow. `$actor` null: the customer paid from the app.
     */
    public function payFromWallet(
        Order $order,
        ?string $amount,
        ?User $actor = null,
        ?string $clientToken = null,
    ): OrderPayment {
        return ($this->payFromWallet)($order, $amount, $actor, $clientToken);
    }

    /**
     * «تمت المراجعة» on an entry, or taking it back — see {@see ReviewOrderPayment}.
     */
    public function reviewPayment(OrderPayment $payment, bool $reviewed, ?User $actor = null): OrderPayment
    {
        return ($this->reviewPayment)($payment, $reviewed, $actor);
    }

    /**
     * Where each of these entries stands on review, keyed by id — for the treasury's account
     * ledger, whose lines point back at the payments that moved them. Only entries that ask for a
     * review are answered; an exempt one has no badge to draw.
     *
     * @param  list<int>  $paymentIds
     * @return array<int, array{is_reviewed: bool, reviewed_at: ?string, reviewer: ?array{id: int, name: string}}>
     */
    public function reviewStatesOf(array $paymentIds): array
    {
        if ($paymentIds === []) {
            return [];
        }

        return OrderPayment::query()
            ->with('reviewer')
            ->whereKey($paymentIds)
            ->where('requires_review', true)
            ->get()
            ->mapWithKeys(fn (OrderPayment $payment): array => [(int) $payment->getKey() => [
                'is_reviewed' => $payment->isReviewed(),
                'reviewed_at' => $payment->reviewed_at?->toIso8601String(),
                'reviewer' => $payment->reviewer === null ? null : [
                    'id' => (int) $payment->reviewer->getKey(),
                    'name' => (string) $payment->reviewer->name,
                ],
            ]])
            ->all();
    }

    /**
     * The reviewer's queue, a page of it and what the whole filtered list adds up to.
     *
     * @param  array{from?: ?string, to?: ?string, account_id?: ?int, recorded_by?: ?int, type?: ?string, q?: ?string}  $filters
     * @return array{page: LengthAwarePaginator<int, OrderPayment>, totals: array{incoming_total: string, outgoing_total: string}}
     */
    public function paymentReviewQueue(array $filters, int $perPage): array
    {
        return [
            'page' => $this->reviewQueue->page($filters, $perPage),
            'totals' => $this->reviewQueue->totals($filters),
        ];
    }

    /**
     * Undoes an entry that should never have been written, by writing another beside it.
     *
     * The reason is required rather than optional — see {@see ReverseOrderPayment}.
     */
    public function reversePayment(
        Order $order,
        OrderPayment $payment,
        string $reason,
        ?User $actor = null,
    ): OrderPayment {
        return ($this->reversePayment)($order, $payment, $reason, $actor);
    }

    /**
     * Closes what is left of an order's debt without any money moving — see
     * {@see WriteOffOrderBalance}. The reason is required, as it is for a reversal.
     */
    public function writeOffBalance(
        Order $order,
        string $amount,
        string $reason,
        ?User $actor = null,
    ): OrderPayment {
        return ($this->writeOffBalance)($order, $amount, $reason, $actor);
    }

    // ── manufacturing cost rates ────────────────────────────────────────────────────────

    /**
     * @return LengthAwarePaginator<int, ManufacturingCostRate>
     */
    public function paginateManufacturingCostRates(
        ManufacturingCostRateFilters $filters,
        int $perPage = 15,
    ): LengthAwarePaginator {
        return ($this->manufacturingCostRateListQuery)($filters, $perPage);
    }

    public function createManufacturingCostRate(ManufacturingCostRateData $data): ManufacturingCostRate
    {
        return ($this->createManufacturingCostRate)($data);
    }

    public function updateManufacturingCostRate(
        ManufacturingCostRate $rate,
        ManufacturingCostRateData $data,
    ): ManufacturingCostRate {
        return ($this->updateManufacturingCostRate)($rate, $data);
    }

    /**
     * The ordinary way to retire a rate — it stops applying to orders entering ready from
     * this point on, and every entry it already produced keeps its own snapshotted value.
     */
    public function setManufacturingCostRateActive(ManufacturingCostRate $rate, bool $isActive): ManufacturingCostRate
    {
        $rate->update(['is_active' => $isActive]);

        return $rate;
    }

    /**
     * For the row that should never have existed — a typo, a rate entered against the wrong
     * product. Nothing points at a rate by foreign key (an applied rate is snapshotted onto its
     * `production_cost_entries` row, not referenced), so unlike a business field this needs no
     * in-use guard.
     */
    public function deleteManufacturingCostRate(ManufacturingCostRate $rate): void
    {
        $rate->delete();
    }

    // ── production ──────────────────────────────────────────────────────────────────────

    /**
     * Bags spoiled producing one line — see {@see RecordScrapLoss}. Only possible once the order
     * has reached ready.
     */
    public function recordScrapLoss(
        Order $order,
        OrderItem $item,
        string $quantity,
        string $notes,
        ?User $actor = null,
    ): ProductionCostEntry {
        if ($actor === null) {
            throw ScrapRequiresAnActor::make();
        }

        return ($this->recordScrapLoss)($order, $item, $quantity, $notes, (int) $actor->getKey());
    }

    /**
     * The vendor's cost for a وسيط line that went past «جاهزة» without one — see
     * {@see RecordLateVendorCost}. Once per line.
     */
    public function recordLateVendorCost(Order $order, OrderItem $item, string $unitCost): Order
    {
        return ($this->recordLateVendorCost)($order, $item, $unitCost);
    }

    /**
     * Everything needed to render one order in full.
     *
     * **The ledger is absent on purpose.** It is read through {@see payments()} behind its own
     * permission, so loading it here would be work done for every reader and shipped to the ones
     * not allowed to see it.
     */
    public function loadForDisplay(Order $order): Order
    {
        // «الزائد» بجانب «المدفوع»: يُقرأ من الدفعات، فيُختم هنا لا لكلّ صفٍّ في قائمة. ويُزامَن مع
        // الأصل كما يفعل `loadSum`، فلا يراه حفظٌ لاحق تعديلاً على عمودٍ غير موجود.
        $order->forceFill(['excess_revenue_amount' => $order->excessRevenueAmount()])
            ->syncOriginalAttribute('excess_revenue_amount');

        return $order->load([
            'customer', 'shop', 'city', 'region', 'creator',
            'bundle' => fn ($bundle) => $bundle->withCount(OrderBundle::figureCounts()),
            // Who said the customer had been told — a name on the order screen, and the only
            // reason this relation is ever loaded. The list does not: no card shows it.
            'readyMessenger',
            // And who said they contacted the customer about the current return.
            'returnMessenger',
            // And who said they sent the job to the vendor.
            'vendorMessenger',
            // The two names on the عربون: who claimed it was paid and who confirmed it arrived.
            // The order screen prints both beside the tick — they are the whole point of a rule
            // that says the two must differ — and, like the messenger above, no card shows them.
            'depositClaimer', 'depositConfirmer',
            // The product behind each line, with its photographs: the line draws the catalogue's
            // own card and opens it. Loaded here rather than per line — a four-line order would
            // otherwise be four queries, and `Model::shouldBeStrict()` would say so.
            'items', 'items.product.images', 'designs.customerDesign', 'transitions.user',
            // The shelf behind each line, for the unit its per-unit cost is quoted in — see
            // OrderItemResource. Two queries for the whole order, not two per line.
            'items.variant.stockItem',
            // «تعويض عن #…» and «عُوِّضت بالطلبية #…» — numbers only, on the order screen.
            'compensatedOrder:id,code,customer_id,is_compensation',
            'compensations:id,code,compensates_order_id',
            // "Manage order lines": the latest line changes, and who made them. Loading them is
            // also what tells the resource this is a single order, worth describing the line
            // management screen for — see OrderResource::offers().
            'lineEdits' => fn ($query) => $query->limit(20),
            'lineEdits.user:id,name',
            'lineEdits.item' => fn ($query) => $query->select(['id', 'product_name', 'variant_label']),
        ]);
    }

    /**
     * One order's figures, flattened for another context to split.
     *
     * The only thing Investment ever asks Orders. Returns plain arrays rather than models, so
     * the dependency stays one-way and Orders can change its internals without a ripple.
     *
     * @return array<string, mixed>|null
     */
    /**
     * The lines of this order whose material the press bought off the shelf, and the draw behind
     * each — see {@see StockPurchaseAttributionQuery}.
     *
     * The door Investment comes through to settle سعر السادة. Empty for every order that drew on
     * nothing but the company's own stock, which is almost all of them.
     *
     * @return list<array{line_id: int, movement_id: int}>
     */
    public function stockPurchaseAttributionFor(int $orderId): array
    {
        return ($this->stockPurchaseAttribution)($orderId);
    }

    /**
     * Every line of this order, whatever it drew and whether it drew at all.
     *
     * The companion to `stockPurchaseAttributionFor()` above, and needed for the same settlement:
     * a restated line that stopped buying leaves that list, so Investment cannot ask it which
     * lines might still be holding money for a purchase they are no longer credited with. This
     * one names the whole order; which of them the ledger still owes is the ledger's own question.
     *
     * @return list<int>
     */
    public function lineIdsFor(int $orderId): array
    {
        return OrderItem::query()
            ->where('order_id', $orderId)
            ->orderBy('id')
            ->pluck('id')
            ->map(fn ($id): int => (int) $id)
            ->all();
    }

    /**
     * The stock movement each of this order's lines draws on today — the door the order's stock
     * history is read through.
     *
     * **`withTrashed()` on the lines.** A line removed from the order is still the reason its
     * draw left the shelf, and a draw nobody reversed is still standing; hiding it would leave
     * the ledger short of a row it plainly owes. Draws that *were* reversed are found by the
     * ledger itself, through the reversal, so this only has to name what the lines hold now.
     *
     * @return list<int>
     */
    public function fulfillmentMovementIdsFor(int $orderId): array
    {
        return OrderItem::withTrashed()
            ->where('order_id', $orderId)
            ->whereNotNull('fulfillment_stock_movement_id')
            ->orderBy('id')
            ->pluck('fulfillment_stock_movement_id')
            ->map(fn ($id): int => (int) $id)
            ->all();
    }

    /**
     * Every line of this order with what is still missing from it — the door Shortages reads
     * through.
     *
     * **`withTrashed()` on the order, and deliberately.** The row that context has most to say
     * about is often one a colleague archived a moment ago: a delete has to close the shortages
     * it left behind, and a scoped read would answer "no such order" in exactly the moment the
     * honest answer is "here it is, and it has gone". The same reason `DeleteOrder` locks
     * `withTrashed()`. Whether a *reader* may then see any of it is decided far from here, by
     * grants this method cannot know.
     *
     * **Lines that are not short are returned too.** «لا ينقص من هذا السطر شيء» is an answer the
     * reconciliation needs — it is how a shortage that has just been filled is told apart from a
     * line nobody mentioned — and the same reason `SetOrderShortages` writes every line rather
     * than merging a partial map.
     *
     * Empty for an order that does not exist, rather than throwing: a listener firing on a
     * deleted-then-purged row has nothing to do, and that is not a failure.
     *
     * @return list<OrderLineShortage>
     */
    public function shortageLinesFor(int $orderId): array
    {
        $order = Order::withTrashed()->whereKey($orderId)->first();

        if ($order === null) {
            return [];
        }

        return $order->items()
            // The shelf is two relations out and `stockUnit()` asks for it on every line;
            // `shouldBeStrict()` turns a forgotten eager load into a loud N+1 rather than a slow
            // one.
            ->with('variant.stockItem')
            ->orderBy('id')
            ->get()
            ->map(fn (OrderItem $item): OrderLineShortage => new OrderLineShortage(
                lineId: (int) $item->getKey(),
                orderId: $orderId,
                customerId: $order->customer_id === null ? null : (int) $order->customer_id,
                productId: (int) $item->product_id,
                productVariantId: (int) $item->product_variant_id,
                // The two halves of the snapshot joined the way every screen prints them, so the
                // shortage's own name needs no knowledge of how an order line is spelled.
                name: trim($item->product_name.' — '.$item->variant_label),
                // **The shelf's unit and the shelf's number, once anybody knows them.** The
                // chase is denominated in what will be bought and shelved — see the DTO.
                //
                // **Until then it is counted in the unit it was sold in**, because that is the
                // only figure that exists: the bags are missing, so there is no weight to read
                // off a scale and none to derive. Labelling thirty bags «٣٠ كجم» to keep the
                // column consistent would be a wrong number rather than an imprecise one. The
                // row converts the moment somebody states the weight — see
                // {@see OrderItem::shortageWeightIsUnknown()}, and `RecordShortageSupply`, which
                // refuses an arrival while it is still open.
                unit: $item->shortageWeightIsUnknown()
                    ? $item->pricing_unit->value
                    : $item->stockUnit()->value,
                shortageQuantity: $item->shortageWeightIsUnknown()
                    ? (string) $item->shortage_quantity
                    : $item->shortageStockQuantity(),
            ))
            ->all();
    }

    /**
     * What this order is short of, line by line, as the shelves stand right now.
     *
     * A read that decides nothing: the deduction still refuses what it cannot cover, exactly as
     * before. This is what lets a screen fill in the «نواقص» form instead of leaving a foreman to
     * work four numbers out of one refusal. See {@see OrderStockShortfallQuery}.
     *
     * @return array{warehouse_id: int|null, available_scope: string, lines: list<array<string, mixed>>, is_short: bool}
     */
    public function stockShortfallFor(Order $order, ?int $warehouseId = null): array
    {
        return ($this->stockShortfall)($order, $warehouseId);
    }

    public function profitAttributionFor(int $orderId): ?array
    {
        return ($this->profitAttribution)($orderId);
    }

    /**
     * Whether this order — archived ones included — is a «طلبية تعويض». What Investment asks
     * before treating its delivery as the moment the fund is paid back.
     */
    public function isCompensation(int $orderId): bool
    {
        return Order::withTrashed()->whereKey($orderId)->where('is_compensation', true)->exists();
    }

    /**
     * The same figures for a page of orders, in one read.
     *
     * A screen that lists the orders one deal sold into needs all of them at once; asking one at
     * a time is two queries per row for an answer two queries can give.
     *
     * @param  list<int>  $orderIds
     * @return array<int, array<string, mixed>> keyed by order id
     */
    public function profitAttributionForMany(array $orderIds): array
    {
        return $this->profitAttribution->many($orderIds);
    }

    /**
     * Whether the entry just written is what made this order owe again — see
     * {@see Order::lastEntryReopenedTheDebt()}. False for an order that is gone.
     */
    public function lastEntryReopenedTheDebt(int $orderId): bool
    {
        return Order::query()->find($orderId)?->lastEntryReopenedTheDebt() ?? false;
    }
}
