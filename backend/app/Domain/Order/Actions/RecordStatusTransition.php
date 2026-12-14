<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderStatusTransition;
use App\Domain\Order\Support\TransitionEffects;

/**
 * Writes one row of an order's timeline.
 *
 * Its own action because two callers need it and neither should own it: creating an order
 * records the move into `new` with no `from`, and every status change afterwards records a pair.
 * A history written in two places is a history with two shapes.
 *
 * **Two optional facts for walking the timeline backwards** (ORDER-STATUS-UNDO.md §٣٫١):
 * `$effects` — what a forward move did, so an undo can reverse exactly that — and `$undoes`, the
 * row an undo takes back, so the next walk skips both.
 */
final class RecordStatusTransition
{
    public function __invoke(
        Order $order,
        ?OrderStatus $from,
        OrderStatus $to,
        ?string $reason = null,
        ?User $actor = null,
        ?TransitionEffects $effects = null,
        ?OrderStatusTransition $undoes = null,
    ): OrderStatusTransition {
        /** @var OrderStatusTransition $transition */
        $transition = $order->transitions()->create([
            'from_status' => $from,
            'to_status' => $to,
            'reason' => $reason,
            'user_id' => $actor?->getKey(),
            'effects' => $effects?->toArray(),
            'undoes_transition_id' => $undoes?->getKey(),
        ]);

        return $transition;
    }
}
