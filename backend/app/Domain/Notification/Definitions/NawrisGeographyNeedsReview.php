<?php

declare(strict_types=1);

namespace App\Domain\Notification\Definitions;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Notification\Audience\NotificationAudience;
use App\Domain\Notification\Contracts\GroupNotification;
use App\Domain\Notification\Contracts\NotificationDefinition;
use App\Domain\Notification\Definitions\Concerns\OneSwitch;
use App\Domain\Notification\DTOs\RenderedNotification;

/**
 * The Nawris sync applied changes or raised some for review.
 *
 * To everybody who manages delivery locations. When a vanished area strands unsent orders the body
 * leads with it, because that is the one thing somebody has to act on today.
 */
final readonly class NawrisGeographyNeedsReview implements GroupNotification, NotificationDefinition
{
    use OneSwitch;

    public function groupPermission(): PermissionName
    {
        return PermissionName::ManageDeliveryLocations;
    }

    /**
     * @param  array<string, mixed>  $payload
     */
    public function audience(array $payload): NotificationAudience
    {
        return NotificationAudience::permission($this->groupPermission());
    }

    /**
     * @param  array<string, mixed>  $payload
     */
    public function render(array $payload): RenderedNotification
    {
        $applied = (int) ($payload['applied'] ?? 0);
        $pending = (int) ($payload['pending'] ?? 0);
        /** @var list<array{name: string, kind?: string, orders: int}> $missing */
        $missing = array_values((array) ($payload['missing'] ?? []));

        if ($missing !== []) {
            $first = $missing[0];
            $others = $applied + $pending - 1;

            $word = ($first['kind'] ?? 'region') === 'city' ? 'مدينة' : 'منطقة';
            $body = $word.' '.$first['name'].' اختفت من نورس — '.$this->orders((int) $first['orders']);

            if ($others > 0) {
                $body .= ' … و'.$others.' '.($others === 1 ? 'تغيير آخر' : 'تغييرات أخرى');
            }
        } else {
            $body = 'طُبّق '.$applied.' تحديثات، و'.$pending.' بانتظار مراجعتك';
        }

        return new RenderedNotification(title: 'تحديث مناطق نورس', body: $body, route: '/nawris-geography');
    }

    /** A scheduled run has no one who caused it. */
    public function notifiesCauser(): bool
    {
        return false;
    }

    private function orders(int $count): string
    {
        return match (true) {
            $count === 1 => 'طلبية واحدة لم تُرسل بعد تستخدمها',
            $count === 2 => 'طلبيتان لم تُرسلا بعد تستخدمانها',
            $count <= 10 => $count.' طلبيات لم تُرسل بعد تستخدمها',
            default => $count.' طلبية لم تُرسل بعد تستخدمها',
        };
    }
}
