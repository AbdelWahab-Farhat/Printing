<?php

declare(strict_types=1);

namespace App\Support\Exceptions;

/**
 * A failure that hands the client what it needs to recover, in the envelope's `data` — the new
 * prices when an instant order was sent at old ones, so the screen can show them without asking
 * again (INSTANT-PRICES-HANDOVER.md §4.7).
 *
 * Rendered by the same handler as {@see ProvidesApiFailure}; most failures carry nothing and
 * keep `data: null`.
 */
interface ProvidesApiFailureData extends ProvidesApiFailure
{
    /**
     * @return array<string, mixed>
     */
    public function failureData(): array;
}
