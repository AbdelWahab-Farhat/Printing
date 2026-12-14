<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Events;

use Illuminate\Contracts\Events\ShouldDispatchAfterCommit;
use Illuminate\Foundation\Events\Dispatchable;

/**
 * A real sync run applied changes or raised new ones for review. Never fired for a preview or for
 * a run that found nothing.
 */
final class NawrisGeographyChanged implements ShouldDispatchAfterCommit
{
    use Dispatchable;

    /**
     * @param  int  $applied  changes the run applied by itself
     * @param  int  $pending  pending changes newly raised by this run
     * @param  list<array{name: string, kind: 'city'|'region', orders: int}>  $missingWithOrders  newly missing
     *                                                                     cities or regions that strand unsent
     *                                                                     orders, most orders first
     */
    public function __construct(
        public readonly int $runId,
        public readonly int $applied,
        public readonly int $pending,
        public readonly array $missingWithOrders,
    ) {}
}
