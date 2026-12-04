<?php

declare(strict_types=1);

namespace App\Domain\Notification\Definitions;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Notification\Audience\NotificationAudience;
use App\Domain\Notification\Contracts\GroupNotification;
use App\Domain\Notification\Contracts\NotificationDefinition;
use App\Domain\Notification\Definitions\Concerns\OneSwitch;
use App\Domain\Notification\DTOs\RenderedNotification;
use App\Domain\Order\Enums\OrderStatus;

/**
 * «طلبية X — تراجع من «جاهزة» إلى «قيد الطباعة»» — to everybody who reads orders, never to the
 * customer and never to the person who did it (ORDER-STATUS-UNDO.md, decision ٤).
 *
 * One switch, like {@see OrderAwaitsReview}: it is rare, and a person who wants to hear about it
 * wants every one.
 */
final readonly class OrderStatusWasUndone implements GroupNotification, NotificationDefinition
{
    use OneSwitch;

    public function groupPermission(): PermissionName
    {
        return PermissionName::ViewOrders;
    }

    public function audience(array $payload): NotificationAudience
    {
        return NotificationAudience::permission($this->groupPermission());
    }

    public function render(array $payload): RenderedNotification
    {
        $code = (string) ($payload['order_code'] ?? '');
        $from = self::label($payload['from_status'] ?? null);
        $to = self::label($payload['to_status'] ?? null);
        $reason = trim((string) ($payload['reason'] ?? ''));

        return new RenderedNotification(
            title: "طلبية {$code} — تراجع من «{$from}» إلى «{$to}»",
            body: $reason !== '' ? "السبب: {$reason}" : "من «{$from}» إلى «{$to}»",
            route: '/orders/'.($payload['order_id'] ?? ''),
        );
    }

    public function notifiesCauser(): bool
    {
        return false;
    }

    private static function label(mixed $value): string
    {
        $value = is_string($value) ? $value : '';

        return OrderStatus::tryFrom($value)?->label() ?? $value;
    }
}
