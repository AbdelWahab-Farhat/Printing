<?php

declare(strict_types=1);

namespace App\Domain\Preview\Actions;

use App\Domain\Preview\Models\PreviewMockup;
use Illuminate\Support\Facades\DB;

/**
 * Writes the order somebody just dragged the items into: `sort_order` 0..n in the order given.
 *
 * The whole order arrives at once, so a dropped connection cannot leave the list half-sorted.
 * Ids the caller did not mention keep the position they had.
 */
final class ReorderPreviewMockups
{
    /**
     * @param  list<int>  $orderedIds  in the order they should appear
     */
    public function __invoke(array $orderedIds): void
    {
        if ($orderedIds === []) {
            return;
        }

        DB::transaction(function () use ($orderedIds): void {
            foreach (array_values($orderedIds) as $position => $id) {
                PreviewMockup::query()->whereKey($id)->update(['sort_order' => $position]);
            }
        });
    }
}
