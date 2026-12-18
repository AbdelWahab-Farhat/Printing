<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Requests\PrintSchedule\AddPrintScheduleOrdersRequest;
use App\Application\Api\V1\Requests\PrintSchedule\ReorderPrintScheduleRequest;
use App\Application\Api\V1\Requests\PrintSchedule\RollOverPrintScheduleRequest;
use App\Application\Api\V1\Requests\PrintSchedule\StorePrintScheduleRequest;
use App\Application\Api\V1\Requests\PrintSchedule\VersionedPrintScheduleRequest;
use App\Application\Api\V1\Resources\OrderResource;
use App\Application\Api\V1\Resources\PrintScheduleResource;
use App\Application\Controller;
use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Order\Queries\OrderFilters;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use App\Domain\PrintSchedule\PrintScheduleService;
use App\Domain\PrintSchedule\Support\PrintCompletion;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Print schedule
 *
 * The one active run of orders the press works through, and the closed ones as history.
 */
class PrintScheduleController extends Controller
{
    use ResponseTrait;

    public function __construct(private readonly PrintScheduleService $schedules) {}

    /**
     * Get the active schedule
     *
     * `data` is `null` when no schedule is active. Otherwise the schedule with its live
     * figures and its entries in position order, each carrying the order as the orders list
     * draws it when the reader also has `orders.view`. Figures follow the orders' current statuses, so undoing "Ready" lowers them on
     * the next read.
     */
    public function active(): JsonResponse
    {
        $schedule = $this->schedules->active();

        return $this->success($schedule === null ? null : new PrintScheduleResource($schedule));
    }

    /**
     * Get one schedule
     *
     * An active schedule reads like {@see active()}. A closed one is history: it needs the
     * manage permission, and its entries carry the frozen result with no order card.
     */
    public function show(Request $request, PrintSchedule $printSchedule): JsonResponse
    {
        if (! $printSchedule->isActive() && ! $request->user()?->can(PermissionName::ManagePrintSchedule->value)) {
            abort(403);
        }

        return $this->success(new PrintScheduleResource($this->schedules->load($printSchedule)));
    }

    /**
     * Orders that can be scheduled
     *
     * "Ready to print" and "Printing" orders that are not in the active schedule, the longest
     * waiting first. `status` (repeatable) narrows to one of the two; any other value is
     * ignored. `search` matches the order code and the customer's name, code or phone. Each order
     * also carries `print_bags` and `print_kilos`: what the press would make for it.
     */
    public function candidates(Request $request): JsonResponse
    {
        $filters = OrderFilters::fromArray($request->only(['search', 'status']));
        $perPage = min(max((int) $request->integer('per_page', 15), 1), 100);

        $page = $this->schedules->candidates($filters->statuses ?? [], $filters->search, $perPage);

        // The selection bar totals what the press would make, by the same rule as an entry's
        // live figures. Attached here because `Order` may not know the schedule exists.
        foreach ($page->items() as $order) {
            $order->setAttribute('print_bags', PrintCompletion::printQuantity($order, PricingUnit::Piece));
            $order->setAttribute('print_kilos', PrintCompletion::printQuantity($order, PricingUnit::Kilogram));
        }

        return $this->successWithPagination(OrderResource::collection($page));
    }

    /**
     * Create the schedule
     *
     * Refused while another is active. `order_ids` become positions 1..n in the order sent.
     */
    public function store(StorePrintScheduleRequest $request): JsonResponse
    {
        $schedule = $this->schedules->create(
            array_map('intval', $request->validated('order_ids')),
            $request->user(),
        );

        return $this->created(new PrintScheduleResource($this->schedules->load($schedule)), 'تم إنشاء جدول الطباعة');
    }

    /**
     * Add orders to the schedule
     *
     * Appended after the last entry. `version` is the one the app last read; a stale one is a 409.
     */
    public function addOrders(AddPrintScheduleOrdersRequest $request, PrintSchedule $printSchedule): JsonResponse
    {
        $schedule = $this->schedules->add(
            $printSchedule,
            (int) $request->validated('version'),
            array_map('intval', $request->validated('order_ids')),
            $request->user(),
        );

        return $this->success(new PrintScheduleResource($this->schedules->load($schedule)), 'تمت إضافة الطلبيات إلى الجدول');
    }

    /**
     * Remove an order from the schedule
     *
     * Any order that is not yet printed may go, including archived ones; the remaining entries
     * close up to 1..n. A printed order is refused. `version` is a query parameter.
     */
    public function removeEntry(VersionedPrintScheduleRequest $request, PrintSchedule $printSchedule, PrintScheduleEntry $entry): JsonResponse
    {
        $schedule = $this->schedules->remove(
            $printSchedule,
            (int) $request->validated('version'),
            $entry,
            $request->user(),
        );

        return $this->success(new PrintScheduleResource($this->schedules->load($schedule)), 'تمت إزالة الطلبية من الجدول');
    }

    /**
     * Reorder the schedule
     *
     * `entry_ids` lists every entry of the schedule in the wanted order. Printed entries must keep
     * their position; a list that is not exactly the schedule's entries is refused.
     */
    public function reorder(ReorderPrintScheduleRequest $request, PrintSchedule $printSchedule): JsonResponse
    {
        $schedule = $this->schedules->reorder(
            $printSchedule,
            (int) $request->validated('version'),
            array_map('intval', $request->validated('entry_ids')),
            $request->user(),
        );

        return $this->success(new PrintScheduleResource($this->schedules->load($schedule)), 'تم حفظ الترتيب');
    }

    /**
     * Past schedules
     *
     * Closed schedules, newest first (closed time, then id), with their frozen figures and no
     * entries; open one with the show endpoint. `per_page` is clamped to 1-50.
     */
    public function closed(Request $request): JsonResponse
    {
        $perPage = min(max((int) $request->integer('per_page', 15), 1), 50);

        return $this->successWithPagination(PrintScheduleResource::collection($this->schedules->closed($perPage)));
    }

    /**
     * Close the schedule
     *
     * Freezes every figure. Orders that were not printed are released (they can be scheduled
     * again); nothing is carried over and no order changes.
     */
    public function close(VersionedPrintScheduleRequest $request, PrintSchedule $printSchedule): JsonResponse
    {
        $schedule = $this->schedules->close($printSchedule, (int) $request->validated('version'), $request->user());

        return $this->success(new PrintScheduleResource($this->schedules->load($schedule)), 'تم إغلاق الجدول');
    }

    /**
     * Close and open the next schedule
     *
     * The unfinished orders move into the new schedule at positions 1..k, then `order_ids`
     * (optional) follow. All or nothing. Responds with the **new** schedule.
     */
    public function rollOver(RollOverPrintScheduleRequest $request, PrintSchedule $printSchedule): JsonResponse
    {
        $schedule = $this->schedules->rollOver(
            $printSchedule,
            (int) $request->validated('version'),
            array_map('intval', $request->validated('order_ids') ?? []),
            $request->user(),
        );

        return $this->created(new PrintScheduleResource($this->schedules->load($schedule)), 'تم إنشاء جدول جديد وترحيل المتبقي');
    }
}
