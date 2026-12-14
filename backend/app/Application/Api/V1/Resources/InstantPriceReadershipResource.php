<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Resources;

use App\Domain\Order\DTOs\InstantPriceReader;
use App\Domain\Order\DTOs\InstantPriceReadership;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * «الاطلاع على الأسعار» on the product page: the latest instant-sale price change and, for each
 * employee who sells at the counter, `seen` (with `seen_at`), `not_seen` or `not_required`
 * (INSTANT-PRICES-HANDOVER.md §4.9).
 *
 * @property InstantPriceReadership $resource
 */
class InstantPriceReadershipResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $readership = $this->resource;
        $revision = $readership->revision;
        $change = $readership->change;

        return [
            // Null when the product has never been on instant sale.
            'revision' => $revision === null || $change === null ? null : [
                'id' => (int) $revision->getKey(),
                'created_at' => $revision->created_at?->toJSON(),
                'changed_by' => $revision->changer === null ? null : [
                    'id' => (int) $revision->changer->getKey(),
                    'name' => (string) $revision->changer->name,
                ],
                /** @var array{min: string, max: string} */
                'price' => $change->price,
                /** @var array{min: string, max: string}|null */
                'previous' => $change->previous,
                // What the change was, in the words of the home screen's alert — null when it
                // is the first price on record.
                'summary' => $readership->summary,
            ],
            'counts' => [
                'seen' => $readership->count(InstantPriceReader::SEEN),
                'not_seen' => $readership->count(InstantPriceReader::NOT_SEEN),
                'not_required' => $readership->count(InstantPriceReader::NOT_REQUIRED),
            ],
            'employees' => array_map(fn (InstantPriceReader $reader): array => [
                'id' => $reader->id,
                'name' => $reader->name,
                // seen · not_seen · not_required
                'status' => $reader->status,
                'seen_at' => $reader->seenAt?->toJSON(),
            ], $readership->readers),
        ];
    }
}
