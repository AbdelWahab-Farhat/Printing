<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use App\Domain\Order\Actions\PlanStatusUndo;
use App\Domain\Order\Actions\UndoOrderStatus;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\OrderStatusTransition;

/**
 * What «تراجع عن الحالة» would do to one order, worked out before anything moves.
 *
 * Built by {@see PlanStatusUndo} and read twice: by the preview the
 * dialog draws, and by {@see UndoOrderStatus} under the order's lock —
 * so what the person was shown and what runs cannot disagree.
 */
final class StatusUndoPlan
{
    public ?OrderStatus $to = null;

    public ?OrderStatusTransition $move = null;

    /** What the move did, or null for a move written before effects were kept. */
    public ?TransitionEffects $effects = null;

    /** @var list<string> sentences: what will be reversed */
    public array $consequences = [];

    /** @var list<string> sentences: what the person should know before confirming */
    public array $warnings = [];

    /** @var list<UndoQuestion> */
    public array $questions = [];

    public ?string $refusal = null;

    // ── facts the undo acts on ──────────────────────────────────────────────────────────

    /** The move drew stock, and it goes back. */
    public bool $returnsStock = false;

    /** @var list<int> production cost entries the move booked that are still standing */
    public array $costEntryIds = [];

    /** The payment the move recorded that is still standing — asked about, or (deposit) reversed. */
    public ?int $paymentId = null;

    public function __construct(public readonly OrderStatus $from) {}

    public function refuse(string $reason): void
    {
        $this->refusal = $reason;
    }

    public function isRefused(): bool
    {
        return $this->refusal !== null;
    }

    /** @return array<string, mixed> */
    public function toArray(): array
    {
        return [
            'from' => $this->from->value,
            'from_label' => $this->from->label(),
            'to' => $this->to?->value,
            'to_label' => $this->to?->label(),
            'effects' => $this->consequences,
            'warnings' => $this->warnings,
            'questions' => array_map(fn (UndoQuestion $question): array => $question->toArray(), $this->questions),
            'refusal' => $this->refusal,
        ];
    }
}
