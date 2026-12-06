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
use App\Support\ApiEnvelope;
use App\Support\Exceptions\DomainException;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Log;
use Throwable;

/**
 * «تراجع عن الحالة» — one step back from wherever an order stands. Docs/orders/ORDER-STATUS-UNDO.md.
 *
 * **Two calls, so the dialog shows exactly what will happen.** `GET` returns the plan — where the
 * order goes, what is reversed, what to know, what must be answered, or why it is refused — and
 * writes nothing. `POST` runs it with the answers; the domain re-plans under the order's lock and
 * acts on the same answer.
 *
 * **The carrier and the shortages are asked here**, because `Order` may not import either — see
 * {@see UndoContext}. For the same reason the Nawris parcel of an undone «جاري التوصيل» is taken
 * off the road here, after the order has moved back.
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
     *
     * Undoing «جاري التوصيل» also deletes the order's open Nawris parcel. **A refusal from Nawris
     * does not undo the undo**: the order stays back, `message` says the parcel is still with
     * them, and `meta.parcel_left_at_carrier` is `true` so the app can say it as a warning.
     */
    public function store(UndoOrderStatusRequest $request, Order $order): JsonResponse
    {
        $from = $order->status;

        /** @var User $actor */
        $actor = $request->user();
        $context = $this->contextFor($order);

        $updated = $this->orders->undoStatus(
            $order,
            OrderStatus::from((string) $request->validated('from_status')),
            (string) $request->validated('reason'),
            $actor,
            UndoAnswers::fromArray($request->validated('answers')),
            $context,
        );

        $message = "تم التراجع عن «{$from->label()}»، وأُعيدت الطلبية إلى «{$updated->status->label()}»";
        $meta = [];

        if ($from === OrderStatus::OutForDelivery && $context->parcelOnTheRoad) {
            [$clause, $left] = $this->releaseParcel($updated, $context);
            $message .= $clause;
            $meta = ['parcel_left_at_carrier' => $left];
        }

        return ApiEnvelope::ok(new OrderResource($this->orders->loadForDisplay($updated)), $message, meta: $meta);
    }

    /**
     * Take the parcel off the road, and say in a clause how that went — with whether it is still
     * at Nawris.
     *
     * **Runs after the undo has committed, and nothing it throws escapes.** The order is already
     * back; a carrier that refuses or does not answer is reported in the message and the log,
     * and the parcel stays open so the order screen still offers to delete it.
     */
    /** @return array{string, bool} */
    private function releaseParcel(Order $order, UndoContext $context): array
    {
        $code = $context->parcelCode ?? '';

        try {
            $this->carrier->releaseParcelFor($order);
        } catch (Throwable $failure) {
            Log::channel((string) config('services.nawris.log_channel', 'nawris'))->warning('nawris.undo_release_failed', [
                'order' => $order->getKey(),
                'parcel' => $code,
                'reason' => $failure->getMessage(),
            ]);

            $why = $failure instanceof DomainException ? $failure->getMessage() : 'لم يردّ النورس';

            return ["، لكن تعذّر حذف شحنة النورس {$code} ({$why}) — ما زالت لديهم، فاحذفها من قائمة ⋮ في الطلبية.", true];
        }

        return [
            $context->parcelGoneAtCarrier
                ? "، وفُكّ ربط شحنة النورس {$code} المحذوفة لديهم."
                : "، وحُذفت شحنة النورس {$code} لديهم.",
            false,
        ];
    }

    private function contextFor(Order $order): UndoContext
    {
        $parcel = $order->status === OrderStatus::OutForDelivery ? $this->carrier->openParcelFor($order) : null;

        return new UndoContext(
            carrierReportedDelivery: $order->status === OrderStatus::Delivered
                && $this->carrier->carrierReportedDelivery($order),
            parcelOnTheRoad: $parcel !== null,
            parcelCode: $parcel?->code,
            parcelGoneAtCarrier: $parcel !== null && $this->carrier->wasDeletedAtCarrier($parcel),
            parcelSharedWith: $parcel !== null ? $this->carrier->otherOrdersIn($parcel, $order) : [],
            shortagePurchasesRecorded: $order->status === OrderStatus::Shortage
                && $this->shortages->hasPurchasesForOrder((int) $order->getKey()),
        );
    }
}
