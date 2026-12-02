<?php

declare(strict_types=1);

namespace App\Domain\Notification\Listeners;

use App\Domain\Notification\DTOs\PendingNotification;
use App\Domain\Notification\Enums\NotificationType;
use App\Domain\Notification\NotificationService;
use App\Domain\Order\Events\InstantPricesChanged;
use App\Domain\Order\Models\InstantPriceRevision;
use App\Domain\Order\Support\InstantPriceChangeSummary;
use App\Domain\Order\Support\InstantPriceComparison;
use Illuminate\Contracts\Queue\ShouldQueue;

/**
 * Tells branch staff that what they sell at changed (INSTANT-PRICES-HANDOVER.md §4.8).
 *
 * One notification per revision, comparing it with the revision before it. A revision nobody
 * needs to read — a size taken off sale — says nothing.
 *
 * Queued and after commit, like {@see NotifyWhenOrderEntersShortage}: a failed push must not undo
 * a price change, and a price change that rolled back must not be announced.
 */
final class NotifyWhenInstantPricesChange implements ShouldQueue
{
    /** Wait for the transaction that recorded the revisions to commit. */
    public bool $afterCommit = true;

    public function __construct(private readonly NotificationService $notifications) {}

    public function handle(InstantPricesChanged $event): void
    {
        $revisions = InstantPriceRevision::query()
            ->with('product')
            ->whereKey($event->revisionIds)
            ->orderBy('id')
            ->get();

        foreach ($revisions as $revision) {
            $before = InstantPriceRevision::query()
                ->where('product_id', $revision->product_id)
                ->where('id', '<', $revision->getKey())
                ->latest('id')
                ->first();

            $current = $revision->prices();
            $summary = InstantPriceChangeSummary::sentence(
                (string) $revision->product?->name,
                $current,
                InstantPriceComparison::between($before?->prices(), $current),
            );

            if ($summary === null) {
                continue;
            }

            $this->notifications->publish(PendingNotification::about(
                type: NotificationType::InstantPriceChanged,
                subject: $revision,
                // Frozen now: the next change must not rewrite what this one said.
                payload: [
                    'product_id' => (int) $revision->product_id,
                    'product_name' => (string) $revision->product?->name,
                    'revision_id' => (int) $revision->getKey(),
                    'summary' => $summary,
                ],
                causerId: $event->actorId,
                dedupeKey: 'instant_price:'.$revision->getKey(),
            ));
        }
    }
}
