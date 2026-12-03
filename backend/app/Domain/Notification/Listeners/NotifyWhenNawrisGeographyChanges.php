<?php

declare(strict_types=1);

namespace App\Domain\Notification\Listeners;

use App\Domain\Carrier\Events\NawrisGeographyChanged;
use App\Domain\Notification\DTOs\PendingNotification;
use App\Domain\Notification\Enums\NotificationType;
use App\Domain\Notification\NotificationService;
use Illuminate\Contracts\Queue\ShouldQueue;

/**
 * Tells whoever manages delivery locations that the Nawris sync changed something or needs a
 * decision. One notification per run; queued and after commit, like
 * {@see NotifyWhenInstantPricesChange}.
 */
final class NotifyWhenNawrisGeographyChanges implements ShouldQueue
{
    /** Wait for any surrounding transaction to commit. */
    public bool $afterCommit = true;

    public function __construct(private readonly NotificationService $notifications) {}

    public function handle(NawrisGeographyChanged $event): void
    {
        // No subject: a run is a log row with no morph alias, and the run id travels in the payload.
        $this->notifications->publish(new PendingNotification(
            type: NotificationType::NawrisGeographyChanged,
            payload: [
                'run_id' => $event->runId,
                'applied' => $event->applied,
                'pending' => $event->pending,
                'missing' => $event->missingWithOrders,
            ],
            causerId: null,
            dedupeKey: 'nawris_geography_run:'.$event->runId,
        ));
    }
}
