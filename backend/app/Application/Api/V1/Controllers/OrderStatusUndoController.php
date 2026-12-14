<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Requests\Order\UndoOrderStatusRequest;
use App\Application\Api\V1\Resources\OrderResource;
use App\Application\Controller;
use App\Domain\Carrier\CarrierService;
use App\Domain\Identity\Models\User;
use App\Domain\Order\DTOs\UndoAnswers;
use App\Domain\Order\DTOs\UndoContext;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\OrderService;
use App\Domain\Shortage\ShortageService;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;

/**
 * «تراجع عن الحالة» — one step back from wherever an order stands. Docs/orders/ORDER-STATUS-UNDO.md.
 *
 * **Two calls, so the dialog shows exactly what will happen.** `GET` returns the plan — where the
 * order goes, what is reversed, what to know, what must be answered, or why it is refused — and
 * writes nothing. `POST` runs it with the answers; the domain re-plans under the order's lock and
 * acts on the same answer.
 *
 * **The carrier and the shortages are asked here**, because `Order` may not import either — see
 * {@see UndoContext}.
 *
 * @tags Orders
 */
class OrderStatusUndoController extends Controller
{
    use ResponseTrait;

    public function __construct(
        private readonly OrderService $orders,
        private readonly CarrierService $carrier,
        private readonly ShortageService $shortages,
    ) {}

    /**
     * Preview undoing the order's current status
     *
     * What «تراجع عن الحالة» would do: `to` (where the order goes back to), `effects` (what is
     * reversed), `warnings`, `questions` (each must be answered in `answers` when posting), and
     * `refusal` — a sentence when the undo is not possible, null otherwise.
     */
    public function show(Order $order): JsonResponse
    {
        return $this->success(
            $this->orders->planStatusUndo($order, $this->contextFor($order))->toArray(),
        );
    }

    /**
     * Undo the order's current status
     *
     * Takes the order one step back and reverses what that step did. Refused with 422 when the
     * order moved since `from_status`, when the step cannot be undone, or when a question was left
     * unanswered (reported under `answers.{key}`).
     */
    public function store(UndoOrderStatusRequest $request, Order $order): JsonResponse
    {
        $from = $order->status;

        /** @var User $actor */
        $actor = $request->user();

        $updated = $this->orders->undoStatus(
            $order,
            OrderStatus::from((string) $request->validated('from_status')),
            (string) $request->validated('reason'),
            $actor,
            UndoAnswers::fromArray($request->validated('answers')),
            $this->contextFor($order),
        );

        return $this->success(
            new OrderResource($this->orders->loadForDisplay($updated)),
            "تم التراجع عن «{$from->label()}»، وأُعيدت الطلبية إلى «{$updated->status->label()}»",
        );
    }

    private function contextFor(Order $order): UndoContext
    {
        return new UndoContext(
            carrierReportedDelivery: $order->status === OrderStatus::Delivered
                && $this->carrier->carrierReportedDelivery($order),
            parcelOnTheRoad: $order->status === OrderStatus::OutForDelivery
                && $this->carrier->openParcelFor($order) !== null,
            shortagePurchasesRecorded: $order->status === OrderStatus::Shortage
                && $this->shortages->hasPurchasesForOrder((int) $order->getKey()),
        );
    }
}
