<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Models;

use App\Domain\Audit\Concerns\Auditable;
use App\Domain\Carrier\Enums\NawrisGeographyChangeKind;
use App\Domain\Carrier\Enums\NawrisGeographyChangeStatus;
use App\Domain\Delivery\Models\City;
use App\Domain\Delivery\Models\Region;
use App\Domain\Identity\Models\User;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * One difference between Nawris's lists and ours, either applied by the sync or waiting for review.
 *
 * **Nothing here is fillable.** Rows are written by the sync and decided through one action, never
 * from a request body.
 *
 * The `fingerprint` identifies *what is being proposed*, not when: the same difference found on
 * two nights has the same fingerprint, which is what lets the database refuse a second pending
 * copy.
 */
#[Fillable([])]
class NawrisGeographyChange extends Model
{
    use Auditable, SoftDeletes;

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'kind' => NawrisGeographyChangeKind::class,
            'status' => NawrisGeographyChangeStatus::class,
            'affected_orders' => 'integer',
            'decided_at' => 'datetime',
        ];
    }

    /**
     * The one rule for what counts as "the same change", used both when the sync raises a finding
     * and wherever a row is written by hand.
     *
     * - **A new area is its number.** Their routing suffix ("(s18)" to "(s19)") is part of the
     *   name and moves on its own; were the name fingerprinted, every ignored area would come back
     *   as new after a reshuffle. The name stands in only when they send no number.
     * - **A missing city or region is the link that vanished**, our stored name and number. A
     *   rejection keeps that link; a different link lost later is a different finding.
     * - Every other kind is what is proposed: where, and their number and name.
     */
    public static function fingerprintFor(
        NawrisGeographyChangeKind $kind,
        ?int $cityId,
        ?int $regionId,
        ?string $newRemoteId,
        ?string $newName,
        ?string $oldName = null,
        ?string $oldRemoteId = null,
    ): string {
        $parts = match ($kind) {
            NawrisGeographyChangeKind::AreaNew => [
                $kind->value,
                $cityId,
                ($newRemoteId ?? '') !== '' ? 'id:'.$newRemoteId : 'name:'.$newName,
            ],
            NawrisGeographyChangeKind::CityMissing, NawrisGeographyChangeKind::RegionMissing => [
                $kind->value,
                $cityId,
                $regionId,
                $oldName,
                $oldRemoteId,
            ],
            default => [$kind->value, $cityId, $regionId, $newRemoteId, $newName],
        };

        return hash('sha256', implode('|', $parts));
    }

    /**
     * @return BelongsTo<NawrisGeographyRun, $this>
     */
    public function run(): BelongsTo
    {
        return $this->belongsTo(NawrisGeographyRun::class, 'run_id');
    }

    /**
     * @return BelongsTo<City, $this>
     */
    public function city(): BelongsTo
    {
        return $this->belongsTo(City::class)->withTrashed();
    }

    /**
     * @return BelongsTo<Region, $this>
     */
    public function region(): BelongsTo
    {
        return $this->belongsTo(Region::class)->withTrashed();
    }

    /**
     * @return BelongsTo<User, $this>
     */
    public function decidedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'decided_by');
    }
}
