<?php

declare(strict_types=1);

namespace App\Domain\Notification\Listeners;

use App\Domain\Notification\DTOs\PendingNotification;
use App\Domain\Notification\Enums\NotificationType;
use App\Domain\Notification\NotificationService;
use App\Domain\Order\Events\OrderStatusUndone;
use App\Domain\Order\Models\Order;
use Illuminate\Contracts\Queue\ShouldQueue;

/**
 * Tells the shop an order was taken one step back. Queued and after commit, like
 * {@see NotifyWhenOrderStatusChanges}: a bell for an undo that then rolled back cannot be unrung.
 */
final class NotifyWhenOrderStatusIsUndone implements ShouldQueue
{
    public bool $afterCommit = true;

    public function __construct(private readonly NotificationService $notifications) {}

    public function handle(OrderStatusUndone $event): void
    {
        $order = Order::query()->with('customer')->find($event->orderId);

        if ($order === null) {
            return;
        }

        $this->notifications->publish(PendingNotification::about(
            type: NotificationType::OrderStatusUndone,
            subject: $order,
            payload: [
                'order_id' => (int) $order->getKey(),
                'order_code' => (string) $order->code,
                'customer_name' => (string) ($order->customer?->name ?? ''),
                'from_status' => $event->from->value,
                'to_status' => $event->to->value,
                'reason' => $event->reason,
            ],
            causerId: $event->actorId,
        ));
    }
}
