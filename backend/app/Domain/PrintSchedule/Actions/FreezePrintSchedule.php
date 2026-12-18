<?php

declare(strict_types=1);

namespace App\Domain\PrintSchedule\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\Order\Models\Order;
use App\Domain\PrintSchedule\Enums\PrintScheduleStatus;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use App\Domain\PrintSchedule\Support\PrintScheduleFigures;
use Illuminate\Database\Eloquent\Collection;

/**
 * Turns an active schedule into history: every figure the live reads computed is written down.
 *
 * Each non-trashed entry keeps what its order looked like at this moment (status, completed,
 * bags, kilos) and whether it is being carried into the next schedule; the schedule keeps the
 * totals and who closed it, and bumps its version. After this the live values no longer matter,
 * so a later status change on an order never moves a closed schedule. Orders are only read.
 * Runs inside the caller's transaction on the row it locked, before it stops being active.
 */
final class FreezePrintSchedule
{
    /**
     * The entries as the freeze reads them: non-trashed, in position order, each with its order
     * (archived ones included) and the lines the figures need.
     *
     * @return Collection<int, PrintScheduleEntry>
     */
    public function entriesOf(PrintSchedule $locked): Collection
    {
        return $locked->entries()->with(['order' => fn ($order) => $order->with([
            'items.product.productCategory.parent',
            'items.archivedProduct.productCategory.parent',
        ])])->get();
    }

    /**
     * @param  list<int>  $carriedEntryIds
     * @param  Collection<int, PrintScheduleEntry>|null  $entries  from {@see entriesOf()}, when the caller already has them
     */
    public function __invoke(PrintSchedule $locked, User $actor, array $carriedEntryIds, ?Collection $entries = null): void
    {
        $entries ??= $this->entriesOf($locked);

        // Figures are read while the schedule is still active, i.e. live.
        $figures = PrintScheduleFigures::live($entries);

        foreach ($entries as $entry) {
            /** @var Order|null $order */
            $order = $entry->order;

            $entry->forceFill([
                'status_at_close' => $order?->status->value,
                'completed_at_close' => $entry->isCompleted(),
                'bags_at_close' => $entry->liveBags(),
                'kilos_at_close' => $entry->liveKilos(),
                'carried_over' => in_array($entry->getKey(), $carriedEntryIds, true),
            ])->save();
        }

        $locked->forceFill([
            'status' => PrintScheduleStatus::Closed,
            'orders_total' => $figures->ordersTotal,
            'orders_completed' => $figures->ordersCompleted,
            'bags_total' => $figures->bagsTotal,
            'bags_printed' => $figures->bagsPrinted,
            'kilos_total' => $figures->kilosTotal,
            'kilos_printed' => $figures->kilosPrinted,
            'carried_over_count' => count($carriedEntryIds),
            'closed_at' => now(),
            'closed_by' => $actor->getKey(),
            'version' => $locked->version + 1,
        ])->save();
    }
}
