<?php

declare(strict_types=1);

namespace App\Domain\Carrier\DTOs;

use App\Domain\Carrier\Enums\NawrisGeographyChangeKind;
use App\Domain\Carrier\Models\NawrisGeographyChange;

/**
 * One difference the geography sync found, before anything is written.
 *
 * `old_*` is what our row holds today and `new_*` is what their list says. Either half may be
 * null: a city never linked has no old name, and a city gone from their list has no new one.
 *
 * **`affectedOrders` is not part of the fingerprint.** It counts orders still waiting to be sent,
 * which moves every day while the difference itself does not; were it fingerprinted, every new
 * order would raise the same proposal a second time.
 */
final readonly class NawrisGeographyFinding
{
    public function __construct(
        public NawrisGeographyChangeKind $kind,
        public ?int $cityId,
        public ?int $regionId,
        public ?string $oldName,
        public ?string $newName,
        public ?string $oldRemoteId,
        public ?string $newRemoteId,
        public int $affectedOrders = 0,
    ) {}

    /** Delegates to {@see NawrisGeographyChange::fingerprintFor()}, so there is one rule. */
    public function fingerprint(): string
    {
        return NawrisGeographyChange::fingerprintFor(
            $this->kind,
            $this->cityId,
            $this->regionId,
            $this->newRemoteId,
            $this->newName,
            $this->oldName,
            $this->oldRemoteId,
        );
    }
}
