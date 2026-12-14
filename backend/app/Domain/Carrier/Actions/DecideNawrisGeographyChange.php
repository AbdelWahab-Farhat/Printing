<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Actions;

use App\Domain\Carrier\Enums\NawrisGeographyChangeKind as Kind;
use App\Domain\Carrier\Enums\NawrisGeographyChangeStatus as Status;
use App\Domain\Carrier\Exceptions\NawrisGeographyChangeAlreadyDecided;
use App\Domain\Carrier\Exceptions\NawrisGeographyRegionNameTaken;
use App\Domain\Carrier\Models\NawrisGeographyChange;
use App\Domain\Delivery\DeliveryService;
use App\Domain\Delivery\DTOs\RegionData;
use App\Domain\Delivery\Models\City;
use App\Domain\Delivery\Models\Region;
use Illuminate\Support\Facades\DB;

/**
 * An admin's yes or no on one pending change.
 *
 * The row is locked and re-read inside the transaction, so two admins pressing at once cannot both
 * win, and a change the sync superseded meanwhile is refused. Only the Nawris columns are written
 * on approval; our own names never change, except that an approved new area creates a region.
 */
final class DecideNawrisGeographyChange
{
    public function __construct(private readonly DeliveryService $delivery) {}

    /**
     * @throws NawrisGeographyChangeAlreadyDecided
     * @throws NawrisGeographyRegionNameTaken
     */
    public function approve(NawrisGeographyChange $change, int $userId, ?string $regionName = null): NawrisGeographyChange
    {
        return DB::transaction(function () use ($change, $userId, $regionName): NawrisGeographyChange {
            $locked = $this->lock($change);

            match ($locked->kind) {
                Kind::CityProposed => $this->city($locked)->forceFill([
                    'nawris_government_id' => $locked->new_name,
                    'nawris_government_remote_id' => $locked->new_remote_id,
                ])->save(),
                Kind::RegionProposed => $this->region($locked)->forceFill([
                    'nawris_area_id' => $locked->new_name,
                    'nawris_area_remote_id' => $locked->new_remote_id,
                ])->save(),
                // Unlinking makes dispatch refuse by name instead of sending a name they dropped.
                Kind::CityMissing => $this->city($locked)->forceFill([
                    'nawris_government_id' => null,
                    'nawris_government_remote_id' => null,
                ])->save(),
                Kind::RegionMissing => $this->region($locked)->forceFill([
                    'nawris_area_id' => null,
                    'nawris_area_remote_id' => null,
                ])->save(),
                Kind::AreaNew => $this->createRegion($locked, $regionName),
                default => null,
            };

            return $this->close($locked, Status::Approved, $userId);
        });
    }

    /**
     * @throws NawrisGeographyChangeAlreadyDecided
     */
    public function reject(NawrisGeographyChange $change, int $userId): NawrisGeographyChange
    {
        return DB::transaction(fn (): NawrisGeographyChange => $this->close($this->lock($change), Status::Rejected, $userId));
    }

    /**
     * Rejects every pending new area of one city, remembering each so none comes back.
     */
    public function rejectNewAreas(int $cityId, int $userId): int
    {
        return DB::transaction(function () use ($cityId, $userId): int {
            $changes = NawrisGeographyChange::query()
                ->where('city_id', $cityId)
                ->where('kind', Kind::AreaNew)
                ->where('status', Status::Pending)
                // Always the same order, so two lockers of several rows cannot deadlock.
                ->orderBy('id')
                ->lockForUpdate()
                ->get();

            foreach ($changes as $change) {
                $this->close($change, Status::Rejected, $userId);
            }

            return $changes->count();
        });
    }

    private function lock(NawrisGeographyChange $change): NawrisGeographyChange
    {
        $locked = NawrisGeographyChange::query()->lockForUpdate()->findOrFail($change->getKey());

        if ($locked->status !== Status::Pending) {
            throw NawrisGeographyChangeAlreadyDecided::make();
        }

        return $locked;
    }

    private function close(NawrisGeographyChange $change, Status $status, int $userId): NawrisGeographyChange
    {
        $change->forceFill(['status' => $status, 'decided_by' => $userId, 'decided_at' => now()])->save();

        return $change;
    }

    private function city(NawrisGeographyChange $change): City
    {
        return City::query()->findOrFail($change->city_id);
    }

    private function region(NawrisGeographyChange $change): Region
    {
        return Region::query()->findOrFail($change->region_id);
    }

    /**
     * @throws NawrisGeographyRegionNameTaken when a live region of the city has that name, which
     *                                        the unique index would otherwise answer with a 500
     */
    private function createRegion(NawrisGeographyChange $change, ?string $regionName): void
    {
        $typed = trim((string) $regionName);
        $name = $typed !== '' ? $typed : $this->withoutSuffix((string) $change->new_name);
        $city = $this->city($change);

        // `regions()` leaves soft-deleted rows out, exactly as the partial unique index does.
        if ($city->regions()->where('name', $name)->exists()) {
            throw NawrisGeographyRegionNameTaken::make();
        }

        $region = $this->delivery->createRegion(
            $city,
            new RegionData(name: $name, nawrisAreaId: $change->new_name),
        );

        $region->forceFill(['nawris_area_remote_id' => $change->new_remote_id])->save();
    }

    /** Their routing suffix, such as "(s18)" or "[S5]", is theirs and not part of our region's name. */
    private function withoutSuffix(string $name): string
    {
        return trim((string) preg_replace('/\s*[\(\[][sS]\d+[\)\]]\s*$/u', '', $name));
    }
}
