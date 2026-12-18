<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule;

use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Queries\OrderListQuery;
use App\Domain\PrintSchedule\Actions\AddOrdersToPrintSchedule;
use App\Domain\PrintSchedule\Actions\ClosePrintSchedule;
use App\Domain\PrintSchedule\Actions\CreatePrintSchedule;
use App\Domain\PrintSchedule\Actions\RemovePrintScheduleEntry;
use App\Domain\PrintSchedule\Actions\ReorderPrintSchedule;
use App\Domain\PrintSchedule\Actions\RollOverPrintSchedule;
use App\Domain\PrintSchedule\Enums\PrintScheduleStatus;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use App\Domain\PrintSchedule\Queries\PrintScheduleCandidatesQuery;
use App\Domain\PrintSchedule\Support\PrintScheduleFigures;
use Illuminate\Database\Eloquent\Collection as EloquentCollection;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;

/**
 * Reads and (in later tasks) writes of the print schedule.
 *
 * The domain reads orders and never writes them: no schedule operation changes an order.
 */
class PrintScheduleService
{
    public function __construct(
        private readonly CreatePrintSchedule $createSchedule,
        private readonly AddOrdersToPrintSchedule $addOrders,
        private readonly RemovePrintScheduleEntry $removeEntry,
        private readonly ReorderPrintSchedule $reorder,
        private readonly ClosePrintSchedule $closeSchedule,
        private readonly RollOverPrintSchedule $rollOverSchedule,
        private readonly PrintScheduleCandidatesQuery $candidatesQuery,
    ) {}

    /** The active schedule with everything its screen draws, or null when there is none. */
    public function active(): ?PrintSchedule
    {
        $schedule = PrintSchedule::query()->active()->first();

        return $schedule === null ? null : $this->load($schedule);
    }

    /**
     * Load a schedule for display, one query per relation however many entries it has.
     *
     * An active schedule loads each order as the order list draws it; a closed one is a frozen
     * record, so only the order's code and customer are needed and the lines are skipped.
     */
    public function load(PrintSchedule $schedule): PrintSchedule
    {
        $schedule->load(['opener', 'closer']);

        if (! $schedule->isActive()) {
            return $schedule->load('entries.order.customer');
        }

        $schedule->load(['entries.order' => fn ($order) => $order->with($this->orderRelations())]);
        (new EloquentCollection($schedule->entries->pluck('order')->filter()->all()))
            ->loadCount(OrderListQuery::counts());

        return $schedule;
    }

    /**
     * Open a schedule from [$orderIds], in that order.
     *
     * @param  list<int>  $orderIds
     */
    public function create(array $orderIds, User $actor): PrintSchedule
    {
        return ($this->createSchedule)($orderIds, $actor);
    }

    /**
     * Append [$orderIds] to the schedule, which the caller last read at [$version].
     *
     * @param  list<int>  $orderIds
     */
    public function add(PrintSchedule $schedule, int $version, array $orderIds, User $actor): PrintSchedule
    {
        return ($this->addOrders)($schedule, $version, $orderIds, $actor);
    }

    /** Take [$entry] out of the schedule, which the caller last read at [$version]. */
    public function remove(PrintSchedule $schedule, int $version, PrintScheduleEntry $entry, User $actor): PrintSchedule
    {
        return ($this->removeEntry)($schedule, $version, $entry, $actor);
    }

    /**
     * Save [$entryIds] as the new order of every entry, printed ones staying where they are.
     *
     * @param  list<int>  $entryIds
     */
    public function reorder(PrintSchedule $schedule, int $version, array $entryIds, User $actor): PrintSchedule
    {
        return ($this->reorder)($schedule, $version, $entryIds, $actor);
    }

    /** Close the schedule, which the caller last read at [$version]; unfinished orders are released. */
    public function close(PrintSchedule $schedule, int $version, User $actor): PrintSchedule
    {
        return ($this->closeSchedule)($schedule, $version, $actor);
    }

    /**
     * Close the schedule and open the next with its unfinished orders, then [$newOrderIds].
     *
     * @param  list<int>  $newOrderIds
     * @return PrintSchedule the new schedule
     */
    public function rollOver(PrintSchedule $schedule, int $version, array $newOrderIds, User $actor): PrintSchedule
    {
        return ($this->rollOverSchedule)($schedule, $version, $newOrderIds, $actor);
    }

    /**
     * Closed schedules, newest first, without entries; their figures are the frozen ones.
     *
     * @return LengthAwarePaginator<int, PrintSchedule>
     */
    public function closed(int $perPage): LengthAwarePaginator
    {
        return PrintSchedule::query()
            ->where('status', PrintScheduleStatus::Closed)
            ->with(['opener', 'closer'])
            ->orderByDesc('closed_at')
            ->orderByDesc('id')
            ->paginate($perPage);
    }

    /**
     * Orders that could be scheduled: in [$statuses] (only the two eligible ones count; none
     * left means both), not archived, and not already in the active schedule.
     *
     * @param  list<OrderStatus>  $statuses
     * @return LengthAwarePaginator<int, Order>
     */
    public function candidates(array $statuses, ?string $search, int $perPage): LengthAwarePaginator
    {
        return ($this->candidatesQuery)($statuses, $search, $perPage);
    }

    /**
     * Where each of [$orderIds] sits in the active schedule, in one query.
     *
     * Only a live entry of a live, active schedule counts, so a closed schedule tags nothing.
     * Orders that are not scheduled are absent from the result.
     *
     * @param  list<int>  $orderIds
     * @return array<int, array{id: int, number: int, position: int}>
     */
    public function placementsFor(array $orderIds): array
    {
        if ($orderIds === []) {
            return [];
        }

        $placements = [];

        $rows = DB::table('print_schedule_entries as e')
            ->join('print_schedules as s', 's.id', '=', 'e.print_schedule_id')
            ->whereIn('e.order_id', $orderIds)
            ->whereNull('e.deleted_at')
            ->whereNull('s.deleted_at')
            ->where('s.status', PrintScheduleStatus::Active->value)
            ->get(['e.order_id', 'e.position', 's.id', 's.number']);

        foreach ($rows as $row) {
            $placements[(int) $row->order_id] = [
                'id' => (int) $row->id,
                'number' => (int) $row->number,
                'position' => (int) $row->position,
            ];
        }

        return $placements;
    }

    public function figures(PrintSchedule $schedule): PrintScheduleFigures
    {
        return $schedule->isActive()
            ? PrintScheduleFigures::live($schedule->entries)
            : PrintScheduleFigures::frozen($schedule);
    }

    /**
     * The order list's relations plus the product category chain `OrderItem::isPrinted()` reads.
     *
     * @return array<int|string, mixed>
     */
    private function orderRelations(): array
    {
        return [
            ...OrderListQuery::relations(),
            'items.product.productCategory.parent',
            'items.archivedProduct.productCategory.parent',
        ];
    }
}
