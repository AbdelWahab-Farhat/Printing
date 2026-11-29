<?php

declare(strict_types=1);

namespace App\Domain\Followup\DTOs;

use App\Domain\Followup\Enums\FollowupOutcome;

/**
 * What an employee records after a contact attempt: the outcome, an optional note, and the next
 * contact day when one was agreed.
 */
final readonly class FollowupAttemptData
{
    public function __construct(
        public FollowupOutcome $outcome,
        public ?string $note = null,
        /** A Tripoli date, `Y-m-d`. */
        public ?string $callbackOn = null,
        /** The order a «تم إنشاء طلب» names — the direct link (D11). */
        public ?int $orderId = null,
    ) {}

    /**
     * @param  array<string, mixed>  $validated
     */
    public static function fromArray(array $validated): self
    {
        $note = isset($validated['note']) ? trim((string) $validated['note']) : '';

        return new self(
            outcome: FollowupOutcome::from((string) $validated['outcome']),
            note: $note !== '' ? $note : null,
            callbackOn: isset($validated['callback_on']) ? (string) $validated['callback_on'] : null,
            orderId: isset($validated['order_id']) ? (int) $validated['order_id'] : null,
        );
    }
}
