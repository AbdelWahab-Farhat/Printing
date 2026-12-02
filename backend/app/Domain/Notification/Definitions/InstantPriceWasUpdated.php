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
 * What the counter sells at changed — «أكياس شحن سادة: 32 ← 36 د.ل للكيلو»
 * (INSTANT-PRICES-HANDOVER.md §4.8; spec §6).
 *
 * To everybody who may take an instant order: they are the ones a customer asks. The sentence is
 * frozen when the change is recorded, so it still says what changed after the next change. Tapping
 * it opens the home screen, where the change waits for «تم الاطلاع على السعر الجديد» — the
 * notification itself never counts as reading it.
 */
final readonly class InstantPriceWasUpdated implements GroupNotification, NotificationDefinition
{
    use OneSwitch;

    public function groupPermission(): PermissionName
    {
        return PermissionName::CreateInstantOrders;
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
        return new RenderedNotification(
            title: 'تحديث سعر البيع الفوري',
            body: (string) ($payload['summary'] ?? ''),
            route: '/',
        );
    }

    /** Whoever changed the price knows what they changed it to. */
    public function notifiesCauser(): bool
    {
        return false;
    }
}
