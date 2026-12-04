<?php

declare(strict_types=1);

namespace App\Domain\Catalog\Events;

use Illuminate\Contracts\Events\ShouldDispatchAfterCommit;
use Illuminate\Foundation\Events\Dispatchable;

/**
 * Something that decides what can be sold, and at what price, was saved: a product, its sizes
 * and prices, its activation, a category, or which shelf a size draws from.
 *
 * Catalog must never import Order (RULES.md §3), so it announces rather than calls; the instant
 * sale's price history listens (INSTANT-PRICES-HANDOVER.md §4.3). Heard after the commit, so a
 * listener reads what was saved, never a save that was rolled back.
 */
final class CatalogueChanged implements ShouldDispatchAfterCommit
{
    use Dispatchable;

    /** @param  int|null  $actorId  who saved it — null for a console command or a seeder */
    public function __construct(public readonly ?int $actorId) {}
}
