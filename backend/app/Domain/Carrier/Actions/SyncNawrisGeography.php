<?php

declare(strict_types=1);

namespace App\Domain\Carrier\Actions;

use App\Domain\Carrier\DTOs\NawrisGeographyFinding;
use App\Domain\Carrier\Enums\NawrisGeographyChangeKind as Kind;
use App\Domain\Carrier\Enums\NawrisGeographyChangeStatus as Status;
use App\Domain\Carrier\Events\NawrisGeographyChanged;
use App\Domain\Carrier\Exceptions\NawrisGeographyLooksIncomplete;
use App\Domain\Carrier\Models\NawrisGeographyChange;
use App\Domain\Carrier\Models\NawrisGeographyRun;
use App\Domain\Carrier\Queries\OrdersAwaitingNawrisDestination;
use App\Domain\Carrier\Support\NawrisClient;
use App\Domain\Carrier\Support\NawrisNameIndex;
use App\Domain\Delivery\Enums\FulfilmentType;
use App\Domain\Delivery\Models\City;
use App\Domain\Delivery\Models\Region;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;

/**
 * Compares Nawris's government and area lists with our cities and regions, applies what is safe
 * and queues the rest for a person (NAWRIS-GEOGRAPHY-SYNC-PLAN.md, "Decisions").
 *
 * **Their number is what tells a rename from a replacement.** Our Nawris columns hold their
 * *name*, because that is what `add-order` validates, and the name is precisely what they change.
 * So a linked row is looked up by number first, then by its exact stored name: one of the two
 * still agreeing is proof enough to update the other on our side without asking. Neither agreeing
 * is a guess — even when a near name exists — and a guess waits for review.
 *
 * **All the reading first, then one transaction.** Every HTTP call happens before anything is
 * written, so a carrier timeout halfway through a city loop leaves our rows exactly as they were
 * rather than half-synced. Two guards sit between the reading and the writing, both against the
 * same failure — an outage that answers 200 with too little in it:
 * - an empty or implausibly short government list refuses the whole run
 *   ({@see NawrisGeographyLooksIncomplete});
 * - an empty area list for a city we have linked regions in skips that city, reported under
 *   `skipped_cities`, instead of flagging every region in it as gone.
 *
 * **Only the Nawris columns are written.** Our own names never change, and parcels already sent
 * keep the destination they were sent with: `nawris_parcels` is not read or written here.
 *
 * Failures are not caught: the caller marks the run failed. A dry run produces the same report,
 * counts included, and writes nothing but the run itself.
 */
final class SyncNawrisGeography
{
    /** Verdicts after which their row can be trusted for this city or region today. */
    private const USABLE = ['same', 'fill', 'renamed', 'renumbered', 'linked'];

    /** @var list<NawrisGeographyFinding> */
    private array $findings = [];

    /** @var array<string, true> fingerprints already raised this run */
    private array $raised = [];

    /** @var array<string, int|string> fingerprints of rejected changes, which are never raised again */
    private array $rejected = [];

    /** @var list<array{City|Region, array<string, string>}> first numbers, written without a change row */
    private array $silent = [];

    /** @var array<int, City> */
    private array $cities = [];

    /** @var array<int, Region> */
    private array $regions = [];

    /** @var list<array{name: string, kind: 'city'|'region', orders: int}> missing cities and regions newly raised this run that strand orders */
    private array $newMissing = [];

    /** @var list<string> */
    private array $unmatchedCities = [];

    /** @var list<string> */
    private array $unmatchedRegions = [];

    /** @var list<string> */
    private array $skippedCities = [];

    /** @var list<int> */
    private array $skippedCityIds = [];

    /** @var list<int> cities whose areas were not read because the city itself is missing or only proposed */
    private array $heldCityIds = [];

    public function __construct(
        private readonly NawrisClient $client,
        private readonly OrdersAwaitingNawrisDestination $awaiting,
    ) {}

    public function __invoke(NawrisGeographyRun $run): NawrisGeographyRun
    {
        $this->reset();

        $governments = NawrisNameIndex::of($this->client->governments());

        if ($governments->all() === []) {
            throw NawrisGeographyLooksIncomplete::emptyList();
        }

        $this->rejected = NawrisGeographyChange::query()
            ->where('status', Status::Rejected)
            ->pluck('fingerprint')
            ->flip()
            ->all();

        $cities = City::query()
            // A counter of ours wearing a city's clothes is not a destination, so it is neither
            // linked nor reported as unmatched.
            ->where('fulfilment_type', FulfilmentType::Delivery)
            ->with(['regions' => fn ($regions) => $regions->orderBy('name')])
            ->orderBy('name')
            ->get();

        $readable = [];
        $linked = 0;
        $missing = 0;

        foreach ($cities as $city) {
            $this->cities[$city->id] = $city;

            if (NawrisNameIndex::mapped($city->nawris_government_id) !== null) {
                $linked++;
            }

            [$verdict, $theirs, $kept] = $this->compareCity($city, $governments);

            if ($verdict === 'missing') {
                if ($kept) {
                    $missing++;
                } else {
                    // Rejected: the admin keeps it linked, so it is no evidence about the list.
                    $linked--;
                }
            }

            if (in_array($verdict, self::USABLE, true) && NawrisNameIndex::mapped($theirs['id'] ?? null) !== null) {
                $readable[] = [$city, $theirs['id']];
            }
        }

        // A city whose missing finding was rejected is left out of both counts, so one kept link
        // cannot block every nightly run. With very few linked cities one genuine loss refuses
        // every run; harmless at the ~90 cities linked in production.
        if ($missing * 3 > $linked) {
            throw NawrisGeographyLooksIncomplete::tooManyMissing($missing, $linked);
        }

        foreach ($readable as [$city, $governmentId]) {
            $this->compareRegions($city, $governmentId);
        }

        $counts = $run->dry_run
            ? $this->settle($run, write: false)
            : DB::transaction(fn (): array => $this->settle($run, write: true));

        $run->markFinished($this->report($counts));

        // After the transaction, and never for a preview: nobody is told about what was not written.
        if (! $run->dry_run && $counts['applied'] + $counts['pending'] > 0) {
            $missing = $this->newMissing;

            usort($missing, fn (array $a, array $b): int => $b['orders'] <=> $a['orders']);

            NawrisGeographyChanged::dispatch((int) $run->id, $counts['applied'], $counts['pending'], $missing);
        }

        return $run;
    }

    /**
     * @return array{string, array{id: string, name: string}|null, bool} the verdict, their row, and
     *                                                                     whether its finding was kept
     */
    private function compareCity(City $city, NawrisNameIndex $governments): array
    {
        $stored = NawrisNameIndex::mapped($city->nawris_government_id);
        $remote = NawrisNameIndex::mapped($city->nawris_government_remote_id);

        [$verdict, $theirs] = $this->compare($stored, $remote, (string) $city->name, $governments);

        $kind = match ($verdict) {
            'renamed' => Kind::CityRenamed,
            'renumbered' => Kind::CityRenumbered,
            'linked' => Kind::CityLinked,
            'proposed' => Kind::CityProposed,
            'missing' => Kind::CityMissing,
            default => null,
        };

        if ($verdict === 'unmatched') {
            $this->unmatchedCities[] = (string) $city->name;
        }

        if ($verdict === 'fill') {
            $this->silent[] = [$city, ['nawris_government_remote_id' => $theirs['id']]];
        }

        $kept = $kind !== null && $this->raise(new NawrisGeographyFinding(
            kind: $kind,
            cityId: $city->id,
            regionId: null,
            oldName: $stored,
            newName: $theirs['name'] ?? null,
            oldRemoteId: $remote,
            newRemoteId: NawrisNameIndex::mapped($theirs['id'] ?? null),
            affectedOrders: $kind === Kind::CityMissing ? $this->awaiting->forCity($city->id)->count() : 0,
        ));

        // Its areas are not read this run, so what is pending about them says nothing new.
        if ($verdict === 'missing' || $verdict === 'proposed') {
            $this->heldCityIds[] = $city->id;
        }

        return [$verdict, $theirs, $kept];
    }

    /**
     * The regions of one city against the areas of their government, then every area of theirs
     * none of our regions points at.
     *
     * **"Points at" includes a pending proposal.** An area already offered as the match for one
     * of our regions is not suggested a second time as a region to create: the two proposals
     * would contradict each other, and approving both makes a duplicate. If the proposal is
     * rejected, the area comes back as new on the next run.
     */
    private function compareRegions(City $city, string $governmentId): void
    {
        $areas = NawrisNameIndex::of($this->client->areas($governmentId));

        $hasLinkedRegions = $city->regions->contains(
            fn (Region $region): bool => NawrisNameIndex::mapped($region->nawris_area_id) !== null,
        );

        if ($areas->all() === [] && $hasLinkedRegions) {
            $this->skippedCities[] = (string) $city->name;
            $this->skippedCityIds[] = $city->id;

            return;
        }

        $claimedIds = [];
        $claimedNames = [];

        foreach ($city->regions as $region) {
            $this->regions[$region->id] = $region;

            $stored = NawrisNameIndex::mapped($region->nawris_area_id);
            $remote = NawrisNameIndex::mapped($region->nawris_area_remote_id);

            [$verdict, $theirs] = $this->compare($stored, $remote, (string) $region->name, $areas);

            $kind = match ($verdict) {
                'renamed' => Kind::RegionRenamed,
                'renumbered' => Kind::RegionRenumbered,
                'linked' => Kind::RegionLinked,
                'proposed' => Kind::RegionProposed,
                'missing' => Kind::RegionMissing,
                default => null,
            };

            if ($verdict === 'unmatched') {
                // Named with its city, because «الظهرة» alone does not say which one.
                $this->unmatchedRegions[] = $city->name.' — '.$region->name;
            }

            if ($verdict === 'fill') {
                $this->silent[] = [$region, ['nawris_area_remote_id' => $theirs['id']]];
            }

            $kept = $kind !== null && $this->raise(new NawrisGeographyFinding(
                kind: $kind,
                cityId: $city->id,
                regionId: $region->id,
                oldName: $stored,
                newName: $theirs['name'] ?? null,
                oldRemoteId: $remote,
                newRemoteId: NawrisNameIndex::mapped($theirs['id'] ?? null),
                affectedOrders: $kind === Kind::RegionMissing ? $this->awaiting->forRegion($region->id)->count() : 0,
            ));

            $claims = in_array($verdict, self::USABLE, true) || ($verdict === 'proposed' && $kept);

            if ($claims && $theirs !== null) {
                if ($theirs['id'] !== '') {
                    $claimedIds[$theirs['id']] = true;
                }

                $claimedNames[$theirs['name']] = true;
            }
        }

        foreach ($areas->all() as $area) {
            if (isset($claimedIds[$area['id']]) || isset($claimedNames[$area['name']])) {
                continue;
            }

            $this->raise(new NawrisGeographyFinding(
                kind: Kind::AreaNew,
                cityId: $city->id,
                regionId: null,
                oldName: null,
                newName: $area['name'],
                oldRemoteId: null,
                newRemoteId: NawrisNameIndex::mapped($area['id']),
            ));
        }
    }

    /**
     * One of our rows against one list of theirs, the same way for a city and for a region.
     *
     * - **Unlinked**: an exact name match is `linked`, a nearest-name guess is `proposed`, and
     *   nothing at all is `unmatched`.
     * - **Linked**: found by number is `same` or `renamed`; found by exact stored name is `same`,
     *   `fill` (no number stored yet) or `renumbered`. Found by both but as different rows, the
     *   exact name wins and the verdict is `renumbered`. Found by neither, a resembling name is
     *   `proposed` and no name at all is `missing`.
     *
     * @return array{string, array{id: string, name: string}|null}
     */
    private function compare(?string $stored, ?string $remote, string $ours, NawrisNameIndex $theirs): array
    {
        if ($stored === null) {
            $match = $theirs->find($ours);

            return match (true) {
                $match === null => ['unmatched', null],
                $match['approximate'] => ['proposed', $match],
                default => ['linked', $match],
            };
        }

        $byId = $theirs->byId($remote);
        $byName = $theirs->byExactName($stored);

        // A number reused by another row must not rename ours onto it while our name still exists
        // under a different number: the exact name wins, and only the number follows it.
        if ($byId !== null && ($byName === null || $byName === $byId)) {
            return [$byId['name'] === $stored ? 'same' : 'renamed', $byId];
        }

        if ($byName !== null) {
            return [match (true) {
                $byName['id'] === '' => 'same',
                $remote === null => 'fill',
                default => 'renumbered',
            }, $byName];
        }

        $guess = $theirs->find($stored);

        return $guess === null ? ['missing', null] : ['proposed', $guess];
    }

    /**
     * Keeps a finding unless it was rejected before or already raised this run.
     *
     * A rejection is final: Nawris disagreeing again tomorrow is not new information.
     */
    private function raise(NawrisGeographyFinding $finding): bool
    {
        $fingerprint = $finding->fingerprint();

        if (isset($this->rejected[$fingerprint]) || isset($this->raised[$fingerprint])) {
            return false;
        }

        $this->raised[$fingerprint] = true;
        $this->findings[] = $finding;

        return true;
    }

    /**
     * Applies the automatic findings, queues the rest, and supersedes what this run no longer sees.
     *
     * One pass for both kinds of run, so a preview's counts are the ones the real run would give;
     * `$write` false only skips the writes. The real run locks the pending rows it reads, so an
     * approval landing mid-sync cannot be superseded under the admin.
     *
     * **Superseding spares the skipped cities.** Their regions were not compared, so a proposal
     * about them not being seen says nothing about whether it still holds. The same goes for the
     * region-level rows of a city that is itself missing or proposed this run: its areas were not
     * read either, and re-creating them later would notify again.
     *
     * @return array{applied: int, pending: int, superseded: int}
     */
    private function settle(NawrisGeographyRun $run, bool $write): array
    {
        $pending = NawrisGeographyChange::query()
            ->where('status', Status::Pending)
            // The same order as every other locker of several rows, so none of them deadlock.
            ->orderBy('id')
            ->when($write, fn ($query) => $query->lockForUpdate())
            ->get()
            ->keyBy('fingerprint');

        if ($write) {
            foreach ($this->silent as [$row, $columns]) {
                $row->forceFill($columns)->save();
            }
        }

        $applied = 0;
        $created = 0;
        $seen = [];

        foreach ($this->findings as $finding) {
            if ($finding->kind->isAutomatic()) {
                $applied++;

                if ($write) {
                    $this->target($finding)->forceFill($this->columns($finding))->save();
                    $this->record($run, $finding, Status::Applied);
                }

                continue;
            }

            $fingerprint = $finding->fingerprint();
            $seen[$fingerprint] = true;
            $existing = $pending->get($fingerprint);

            if ($existing === null) {
                $created++;

                if ($write) {
                    $this->record($run, $finding, Status::Pending);
                    $this->noteMissing($finding);
                }

                continue;
            }

            // The fingerprint is the same difference; the number of orders it strands is live.
            if ($write) {
                $existing->forceFill(['affected_orders' => $finding->affectedOrders])->save();
            }
        }

        /** @var Collection<string, NawrisGeographyChange> $stale */
        $stale = $pending->reject(
            fn (NawrisGeographyChange $change): bool => isset($seen[$change->fingerprint])
                || in_array($change->city_id, $this->skippedCityIds, true)
                || (in_array($change->city_id, $this->heldCityIds, true)
                    && ($change->region_id !== null || $change->kind === Kind::AreaNew)),
        );

        if ($write) {
            $stale->each(fn (NawrisGeographyChange $change) => $change->forceFill(['status' => Status::Superseded])->save());
        }

        return ['applied' => $applied, 'pending' => $created, 'superseded' => $stale->count()];
    }

    /**
     * Remembers a newly raised missing city or region that strands orders, named for the
     * notification: a region reads "region (city)" because the region's name alone is ambiguous.
     */
    private function noteMissing(NawrisGeographyFinding $finding): void
    {
        if ($finding->affectedOrders <= 0 || ! in_array($finding->kind, [Kind::CityMissing, Kind::RegionMissing], true)) {
            return;
        }

        $city = (string) ($this->cities[(int) $finding->cityId]->name ?? '');
        $region = $finding->regionId !== null ? (string) ($this->regions[$finding->regionId]->name ?? '') : null;

        $this->newMissing[] = [
            'name' => $region !== null ? $region.' ('.$city.')' : $city,
            'kind' => $region !== null ? 'region' : 'city',
            'orders' => $finding->affectedOrders,
        ];
    }

    private function target(NawrisGeographyFinding $finding): City|Region
    {
        return $finding->regionId !== null
            ? $this->regions[$finding->regionId]
            : $this->cities[(int) $finding->cityId];
    }

    /**
     * The Nawris columns an automatic finding writes: the name, the number, or both for a link.
     *
     * @return array<string, string|null>
     */
    private function columns(NawrisGeographyFinding $finding): array
    {
        $name = $finding->regionId === null ? 'nawris_government_id' : 'nawris_area_id';
        $number = $finding->regionId === null ? 'nawris_government_remote_id' : 'nawris_area_remote_id';

        return match ($finding->kind) {
            Kind::CityRenamed, Kind::RegionRenamed => [$name => $finding->newName],
            Kind::CityRenumbered, Kind::RegionRenumbered => [$number => $finding->newRemoteId],
            default => [$name => $finding->newName, $number => $finding->newRemoteId],
        };
    }

    private function record(NawrisGeographyRun $run, NawrisGeographyFinding $finding, Status $status): void
    {
        NawrisGeographyChange::forceCreate([
            'run_id' => $run->id,
            'kind' => $finding->kind,
            'status' => $status,
            'city_id' => $finding->cityId,
            'region_id' => $finding->regionId,
            'old_name' => $finding->oldName,
            'new_name' => $finding->newName,
            'old_remote_id' => $finding->oldRemoteId,
            'new_remote_id' => $finding->newRemoteId,
            'affected_orders' => $finding->affectedOrders,
            'fingerprint' => $finding->fingerprint(),
        ]);
    }

    /**
     * @param  array{applied: int, pending: int, superseded: int}  $counts
     * @return array<string, mixed>
     */
    private function report(array $counts): array
    {
        return [
            'findings' => array_map(fn (NawrisGeographyFinding $finding): array => [
                'kind' => $finding->kind->value,
                'city_id' => $finding->cityId,
                'city_name' => $finding->cityId !== null ? $this->cities[$finding->cityId]->name ?? null : null,
                'region_id' => $finding->regionId,
                'region_name' => $finding->regionId !== null ? $this->regions[$finding->regionId]->name ?? null : null,
                'old_name' => $finding->oldName,
                'new_name' => $finding->newName,
                'affected_orders' => $finding->affectedOrders,
            ], $this->findings),
            'unmatched_cities' => $this->unmatchedCities,
            'unmatched_regions' => $this->unmatchedRegions,
            'skipped_cities' => $this->skippedCities,
            ...$counts,
        ];
    }

    /** The container may hand out one instance twice; nothing of a previous run may leak in. */
    private function reset(): void
    {
        $this->findings = [];
        $this->raised = [];
        $this->rejected = [];
        $this->silent = [];
        $this->cities = [];
        $this->regions = [];
        $this->newMissing = [];
        $this->unmatchedCities = [];
        $this->unmatchedRegions = [];
        $this->skippedCities = [];
        $this->skippedCityIds = [];
        $this->heldCityIds = [];
    }
}
