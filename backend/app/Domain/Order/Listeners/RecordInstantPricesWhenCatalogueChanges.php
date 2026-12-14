<?php

declare(strict_types=1);

namespace App\Domain\Order\Listeners;

use App\Domain\Catalog\Events\CatalogueChanged;
use App\Domain\Order\Actions\RecordInstantPriceRevisions;

/**
 * A catalogue save may have moved an instant-sale price: record it now, under the name of
 * whoever saved it (INSTANT-PRICES-HANDOVER.md §4.3).
 *
 * Synchronous, and after the catalogue's commit: the new revision exists by the time the save's
 * response is sent, so the next home screen read already compares against it.
 */
final class RecordInstantPricesWhenCatalogueChanges
{
    public function __construct(private readonly RecordInstantPriceRevisions $record) {}

    public function handle(CatalogueChanged $event): void
    {
        ($this->record)($event->actorId);
    }
}
