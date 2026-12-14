<?php

declare(strict_types=1);

namespace App\Domain\Order\Events;

use Illuminate\Contracts\Events\ShouldDispatchAfterCommit;
use Illuminate\Foundation\Events\Dispatchable;

/**
 * New instant-sale price revisions were recorded for a live change — not for history rebuilt
 * on the first run (INSTANT-PRICES-HANDOVER.md §4.3). Heard after the commit, so a listener
 * never announces a revision that was rolled back.
 */
final class InstantPricesChanged implements ShouldDispatchAfterCommit
{
    use Dispatchable;

    /**
     * @param  list<int>  $revisionIds
     */
    public function __construct(
        public readonly array $revisionIds,
        public readonly ?int $actorId,
    ) {}
}
