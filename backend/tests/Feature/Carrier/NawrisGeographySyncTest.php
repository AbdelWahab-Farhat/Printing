<?php

declare(strict_types=1);

namespace Tests\Feature\Carrier;

use App\Domain\Carrier\Actions\SyncNawrisGeography;
use App\Domain\Carrier\CarrierService;
use App\Domain\Carrier\Enums\NawrisGeographyChangeKind;
use App\Domain\Carrier\Enums\NawrisGeographyChangeStatus;
use App\Domain\Carrier\Enums\NawrisGeographyTrigger;
use App\Domain\Carrier\Exceptions\NawrisGeographyLooksIncomplete;
use App\Domain\Carrier\Exceptions\NawrisGeographySyncAlreadyRunning;
use App\Domain\Carrier\Jobs\SyncNawrisGeographyJob;
use App\Domain\Carrier\Models\NawrisGeographyChange;
use App\Domain\Carrier\Models\NawrisGeographyRun;
use App\Domain\Carrier\Models\NawrisParcel;
use App\Domain\Carrier\Models\NawrisParcelOrder;
use App\Domain\Delivery\Models\City;
use App\Domain\Delivery\Models\Region;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use Illuminate\Console\Scheduling\Schedule;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Queue;
use Tests\TestCase;

/**
 * The nightly sync of Nawris's government and area lists onto our own cities and regions.
 *
 * **A change waiting for review is unique by fingerprint; a decided one is history.** Running the
 * sync twice over an unreviewed difference must not stack two identical rows in the queue, while
 * decided rows may share a fingerprint — so the unique index covers `pending` rows only. A
 * rejected fingerprint is never raised again.
 *
 * `Http::fake()` wherever a test reaches the carrier — none may reach it for real.
 *
 * Arrange - Act - Assert throughout.
 */
class NawrisGeographySyncTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        config()->set('services.nawris.authentication_key', 'key');
        config()->set('services.nawris.main_client_code', 'client');
        config()->set('services.nawris.base_url', 'https://carrier.test/external-api/');
        config()->set('services.nawris.log_channel', 'null');
    }

    private function run_(bool $dryRun = false): NawrisGeographyRun
    {
        return NawrisGeographyRun::forceCreate([
            'trigger' => NawrisGeographyTrigger::Console,
            'dry_run' => $dryRun,
            'status' => 'running',
            'started_at' => now(),
        ]);
    }

    private function change(NawrisGeographyRun $run, NawrisGeographyChangeStatus $status, string $fingerprint): NawrisGeographyChange
    {
        return NawrisGeographyChange::forceCreate([
            'run_id' => $run->id,
            'kind' => NawrisGeographyChangeKind::AreaNew,
            'status' => $status,
            'new_name' => 'السبعة',
            'new_remote_id' => 's7',
            'fingerprint' => $fingerprint,
        ]);
    }

    public function test_pending_fingerprint_is_unique_but_decided_ones_may_repeat(): void
    {
        // Arrange
        $run = $this->run_();
        $fingerprint = NawrisGeographyChange::fingerprintFor(NawrisGeographyChangeKind::AreaNew, 1, null, 's7', 'السبعة');
        $this->change($run, NawrisGeographyChangeStatus::Rejected, $fingerprint);

        // Act: a pending row may sit next to a rejected one with the same fingerprint.
        $first = $this->change($run, NawrisGeographyChangeStatus::Pending, $fingerprint);

        // Assert
        $this->assertSame(NawrisGeographyChangeStatus::Pending, $first->fresh()->status);

        $this->expectException(UniqueConstraintViolationException::class);

        // Act: a second pending row with the same fingerprint is refused.
        $this->change($run, NawrisGeographyChangeStatus::Pending, $fingerprint);
    }

    // ── the comparison ───────────────────────────────────────────────────────────────────

    /**
     * @param  list<array{id: int, name: string}>  $governments
     * @param  array<string, list<array{id: int, name: string}>>  $areas  keyed by government id
     */
    private function carrierAnswers(array $governments, array $areas = []): void
    {
        $fakes = ['*get-government*' => Http::response(['result' => $governments], 200)];

        foreach ($areas as $government => $rows) {
            $fakes['*get-area/'.$government.'*'] = Http::response(['result' => $rows], 200);
        }

        // Anything we did not name is a government with no areas, not a failure.
        $fakes['*'] = Http::response(['result' => []], 200);

        Http::fake($fakes);
    }

    private function sync(bool $dryRun = false): NawrisGeographyRun
    {
        return app(SyncNawrisGeography::class)($this->run_($dryRun));
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    private function linkedCity(string $name, string $theirName, ?string $theirId, array $attributes = []): City
    {
        return City::factory()->create([
            'name' => $name,
            'nawris_government_id' => $theirName,
            'nawris_government_remote_id' => $theirId,
            ...$attributes,
        ]);
    }

    private function linkedRegion(City $city, string $name, string $theirName, ?string $theirId): Region
    {
        return Region::factory()->create([
            'city_id' => $city->id,
            'name' => $name,
            'nawris_area_id' => $theirName,
            'nawris_area_remote_id' => $theirId,
        ]);
    }

    /** @return list<NawrisGeographyChange> */
    private function changesOf(NawrisGeographyChangeKind $kind, ?NawrisGeographyChangeStatus $status = null): array
    {
        return NawrisGeographyChange::query()
            ->where('kind', $kind)
            ->when($status !== null, fn ($query) => $query->where('status', $status))
            ->get()
            ->all();
    }

    public function test_a_renamed_government_updates_the_stored_name_and_is_logged_as_applied(): void
    {
        // Arrange — same number, new routing suffix.
        $this->carrierAnswers([['id' => 18, 'name' => 'الحشان(s19)']]);
        $city = $this->linkedCity('الحشان', 'الحشان(s18)', '18');

        // Act
        $this->sync();

        // Assert — their name moves, ours never does.
        $city->refresh();
        $this->assertSame('الحشان(s19)', $city->nawris_government_id);
        $this->assertSame('الحشان', $city->name);

        $changes = NawrisGeographyChange::all();
        $this->assertCount(1, $changes);
        $this->assertSame(NawrisGeographyChangeKind::CityRenamed, $changes[0]->kind);
        $this->assertSame(NawrisGeographyChangeStatus::Applied, $changes[0]->status);
        $this->assertSame('الحشان(s18)', $changes[0]->old_name);
        $this->assertSame('الحشان(s19)', $changes[0]->new_name);
    }

    public function test_a_renumbered_government_updates_the_number(): void
    {
        // Arrange
        $this->carrierAnswers([['id' => 232, 'name' => 'الحشان(s18)']]);
        $city = $this->linkedCity('الحشان', 'الحشان(s18)', '4');

        // Act
        $this->sync();

        // Assert
        $this->assertSame('232', $city->fresh()->nawris_government_remote_id);

        $changes = NawrisGeographyChange::all();
        $this->assertCount(1, $changes);
        $this->assertSame(NawrisGeographyChangeKind::CityRenumbered, $changes[0]->kind);
        $this->assertSame(NawrisGeographyChangeStatus::Applied, $changes[0]->status);
        $this->assertSame('4', $changes[0]->old_remote_id);
        $this->assertSame('232', $changes[0]->new_remote_id);
    }

    public function test_the_first_number_is_filled_silently(): void
    {
        // Arrange — linked by name before the number was stored at all.
        $this->carrierAnswers([['id' => 18, 'name' => 'الحشان(s18)']]);
        $city = $this->linkedCity('الحشان', 'الحشان(s18)', null);

        // Act
        $this->sync();

        // Assert — otherwise the first night would list every city as renumbered.
        $this->assertSame('18', $city->fresh()->nawris_government_remote_id);
        $this->assertSame(0, NawrisGeographyChange::count());
    }

    public function test_name_and_number_both_changed_is_proposed_not_applied(): void
    {
        // Arrange — nothing of ours identifies their row any more; only the name resembles it.
        $this->carrierAnswers([['id' => 19, 'name' => 'الحشان(s19)']]);
        $city = $this->linkedCity('الحشان', 'الحشان(s18)', '18');

        // Act
        $this->sync();

        // Assert
        $city->refresh();
        $this->assertSame('الحشان(s18)', $city->nawris_government_id);
        $this->assertSame('18', $city->nawris_government_remote_id);

        $changes = NawrisGeographyChange::all();
        $this->assertCount(1, $changes);
        $this->assertSame(NawrisGeographyChangeKind::CityProposed, $changes[0]->kind);
        $this->assertSame(NawrisGeographyChangeStatus::Pending, $changes[0]->status);
        $this->assertSame('الحشان(s19)', $changes[0]->new_name);
        $this->assertSame('19', $changes[0]->new_remote_id);
    }

    public function test_a_vanished_government_is_flagged_missing_and_left_linked(): void
    {
        // Arrange — one of three linked cities gone: under the loss guard's third.
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس'], ['id' => 6, 'name' => 'بنغازي']]);
        $this->linkedCity('طرابلس', 'طرابلس', '4');
        $this->linkedCity('بنغازي', 'بنغازي', '6');
        $gone = $this->linkedCity('الحشان', 'الحشان(s18)', '18');

        // Act
        $this->sync();

        // Assert — flagged for a person; the link stays until somebody approves removing it.
        $missing = $this->changesOf(NawrisGeographyChangeKind::CityMissing);
        $this->assertCount(1, $missing);
        $this->assertSame(NawrisGeographyChangeStatus::Pending, $missing[0]->status);
        $this->assertSame($gone->id, $missing[0]->city_id);
        $this->assertSame('الحشان(s18)', $gone->fresh()->nawris_government_id);
        $this->assertSame(1, NawrisGeographyChange::count());
    }

    public function test_an_unlinked_city_is_linked_on_an_exact_match_and_proposed_on_an_approximate_one(): void
    {
        // Arrange
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس'], ['id' => 9, 'name' => 'صلاح الدين']]);
        $exact = City::factory()->create(['name' => 'طرابلس', 'nawris_government_id' => null]);
        $guess = City::factory()->create(['name' => 'صلاج الدين', 'nawris_government_id' => null]);

        // Act
        $this->sync();

        // Assert — the exact one is linked by name and number at once.
        $exact->refresh();
        $this->assertSame('طرابلس', $exact->nawris_government_id);
        $this->assertSame('4', $exact->nawris_government_remote_id);
        $this->assertCount(1, $this->changesOf(NawrisGeographyChangeKind::CityLinked, NawrisGeographyChangeStatus::Applied));

        // Assert — a guess waits for somebody who knows the country.
        $this->assertNull($guess->fresh()->nawris_government_id);
        $proposed = $this->changesOf(NawrisGeographyChangeKind::CityProposed, NawrisGeographyChangeStatus::Pending);
        $this->assertCount(1, $proposed);
        $this->assertSame($guess->id, $proposed[0]->city_id);
        $this->assertSame('صلاح الدين', $proposed[0]->new_name);
    }

    public function test_a_new_area_is_suggested_once(): void
    {
        // Arrange
        $this->carrierAnswers(
            [['id' => 11, 'name' => 'مصراتة']],
            ['11' => [['id' => 900, 'name' => 'إقزير[S5]'], ['id' => 901, 'name' => 'الجزيره[S5]']]],
        );
        $city = $this->linkedCity('مصراتة', 'مصراتة', '11');
        $this->linkedRegion($city, 'إقزير', 'إقزير[S5]', '900');

        // Act — two nights in a row.
        $this->sync();
        $this->sync();

        // Assert
        $new = $this->changesOf(NawrisGeographyChangeKind::AreaNew, NawrisGeographyChangeStatus::Pending);
        $this->assertCount(1, $new);
        $this->assertSame($city->id, $new[0]->city_id);
        $this->assertSame('الجزيره[S5]', $new[0]->new_name);
        $this->assertSame('901', $new[0]->new_remote_id);
        $this->assertSame(1, NawrisGeographyChange::count());
    }

    public function test_a_rejected_change_is_not_proposed_again(): void
    {
        // Arrange
        $this->carrierAnswers(
            [['id' => 11, 'name' => 'مصراتة']],
            ['11' => [['id' => 900, 'name' => 'إقزير[S5]'], ['id' => 901, 'name' => 'الجزيره[S5]']]],
        );
        $city = $this->linkedCity('مصراتة', 'مصراتة', '11');
        $this->linkedRegion($city, 'إقزير', 'إقزير[S5]', '900');
        NawrisGeographyChange::forceCreate([
            'run_id' => $this->run_()->id,
            'kind' => NawrisGeographyChangeKind::AreaNew,
            'status' => NawrisGeographyChangeStatus::Rejected,
            'city_id' => $city->id,
            'new_name' => 'الجزيره[S5]',
            'new_remote_id' => '901',
            'fingerprint' => NawrisGeographyChange::fingerprintFor(NawrisGeographyChangeKind::AreaNew, $city->id, null, '901', 'الجزيره[S5]'),
        ]);

        // Act
        $run = $this->sync();

        // Assert — a rejection is final, and the report does not raise it either.
        $this->assertSame(0, NawrisGeographyChange::where('status', NawrisGeographyChangeStatus::Pending)->count());
        $this->assertSame([], $run->report['findings']);
    }

    public function test_a_bulk_ignored_area_whose_suffix_changes_is_not_raised_again(): void
    {
        // Arrange - last night's batch for the city was ignored; tonight the same area (same
        // number) comes back under another routing suffix.
        $this->carrierAnswers(
            [['id' => 11, 'name' => 'مصراتة']],
            ['11' => [['id' => 900, 'name' => 'إقزير[S5]'], ['id' => 901, 'name' => 'الجزيره[S6]']]],
        );
        $city = $this->linkedCity('مصراتة', 'مصراتة', '11');
        $this->linkedRegion($city, 'إقزير', 'إقزير[S5]', '900');
        NawrisGeographyChange::forceCreate([
            'run_id' => $this->run_()->id,
            'kind' => NawrisGeographyChangeKind::AreaNew,
            'status' => NawrisGeographyChangeStatus::Pending,
            'city_id' => $city->id,
            'new_name' => 'الجزيره[S5]',
            'new_remote_id' => '901',
            'fingerprint' => NawrisGeographyChange::fingerprintFor(NawrisGeographyChangeKind::AreaNew, $city->id, null, '901', 'الجزيره[S5]'),
        ]);
        app(CarrierService::class)->rejectNewAreasFor($city->id, User::factory()->create()->id);

        // Act
        $run = $this->sync();

        // Assert - the area is the number, not the suffix: still ignored, nobody notified.
        $this->assertSame(0, NawrisGeographyChange::where('status', NawrisGeographyChangeStatus::Pending)->count());
        $this->assertSame([], $run->report['findings']);
    }

    public function test_a_rejected_missing_city_does_not_silence_a_later_loss_of_another_link(): void
    {
        // Arrange - the city's old link vanished and the admin kept it; it was later relinked by
        // hand to another government, and that one has now vanished too.
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس'], ['id' => 6, 'name' => 'بنغازي'], ['id' => 7, 'name' => 'سرت']]);
        $this->linkedCity('طرابلس', 'طرابلس', '4');
        $this->linkedCity('بنغازي', 'بنغازي', '6');
        $this->linkedCity('سرت', 'سرت', '7');
        $city = $this->linkedCity('الحشان', 'الحشان(s18)', '18');
        NawrisGeographyChange::forceCreate([
            'run_id' => $this->run_()->id,
            'kind' => NawrisGeographyChangeKind::CityMissing,
            'status' => NawrisGeographyChangeStatus::Rejected,
            'city_id' => $city->id,
            'old_name' => 'الحشان(s18)',
            'old_remote_id' => '18',
            'fingerprint' => NawrisGeographyChange::fingerprintFor(NawrisGeographyChangeKind::CityMissing, $city->id, null, null, null, 'الحشان(s18)', '18'),
        ]);
        $city->forceFill(['nawris_government_id' => 'الحشان الجديدة', 'nawris_government_remote_id' => '19'])->save();

        // Act
        $this->sync();

        // Assert - a different link lost is a different finding.
        $missing = $this->changesOf(NawrisGeographyChangeKind::CityMissing, NawrisGeographyChangeStatus::Pending);
        $this->assertCount(1, $missing);
        $this->assertSame($city->id, $missing[0]->city_id);
        $this->assertSame('الحشان الجديدة', $missing[0]->old_name);
    }

    public function test_a_pending_change_that_no_longer_applies_is_superseded(): void
    {
        // Arrange — a new area raised last night that their list no longer carries.
        $this->carrierAnswers(
            [['id' => 11, 'name' => 'مصراتة']],
            ['11' => [['id' => 900, 'name' => 'إقزير[S5]']]],
        );
        $city = $this->linkedCity('مصراتة', 'مصراتة', '11');
        $this->linkedRegion($city, 'إقزير', 'إقزير[S5]', '900');
        $stale = NawrisGeographyChange::forceCreate([
            'run_id' => $this->run_()->id,
            'kind' => NawrisGeographyChangeKind::AreaNew,
            'status' => NawrisGeographyChangeStatus::Pending,
            'city_id' => $city->id,
            'new_name' => 'الجزيره[S5]',
            'new_remote_id' => '901',
            'fingerprint' => NawrisGeographyChange::fingerprintFor(NawrisGeographyChangeKind::AreaNew, $city->id, null, '901', 'الجزيره[S5]'),
        ]);

        // Act
        $run = $this->sync();

        // Assert
        $this->assertSame(NawrisGeographyChangeStatus::Superseded, $stale->fresh()->status);
        $this->assertSame(1, $run->report['superseded']);
    }

    public function test_dry_run_writes_nothing_but_reports_the_same_findings(): void
    {
        // Arrange — the rename test's fixtures.
        $this->carrierAnswers([['id' => 18, 'name' => 'الحشان(s19)']]);
        $city = $this->linkedCity('الحشان', 'الحشان(s18)', '18');

        // Act
        $run = $this->sync(dryRun: true);

        // Assert
        $this->assertSame('الحشان(s18)', $city->fresh()->nawris_government_id);
        $this->assertSame(0, NawrisGeographyChange::count());
        $this->assertSame('finished', $run->fresh()->status);
        $this->assertSame('city_renamed', $run->fresh()->report['findings'][0]['kind']);
        $this->assertSame('الحشان', $run->report['findings'][0]['city_name']);
        $this->assertSame('الحشان(s19)', $run->report['findings'][0]['new_name']);
    }

    public function test_an_empty_government_list_fails_the_run_and_writes_nothing(): void
    {
        // Arrange — an outage answering 200 with nothing in it.
        $this->carrierAnswers([]);
        $city = $this->linkedCity('الحشان', 'الحشان(s18)', '18');
        $unlinked = City::factory()->create(['name' => 'طرابلس', 'nawris_government_id' => null]);

        // Act + Assert
        $this->assertThrows(fn () => $this->sync(), NawrisGeographyLooksIncomplete::class);

        $this->assertSame(0, NawrisGeographyChange::count());
        $this->assertSame('الحشان(s18)', $city->fresh()->nawris_government_id);
        $this->assertSame('18', $city->fresh()->nawris_government_remote_id);
        $this->assertNull($unlinked->fresh()->nawris_government_id);
    }

    public function test_a_run_that_would_lose_over_a_third_of_linked_cities_is_refused(): void
    {
        // Arrange — three linked, their list carries one (and renames it, which must not land).
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس(s4)']]);
        $kept = $this->linkedCity('طرابلس', 'طرابلس', '4');
        $this->linkedCity('بنغازي', 'بنغازي', '6');
        $this->linkedCity('الحشان', 'الحشان(s18)', '18');

        // Act + Assert
        $this->assertThrows(fn () => $this->sync(), NawrisGeographyLooksIncomplete::class);

        $this->assertSame(0, NawrisGeographyChange::count());
        $this->assertSame('طرابلس', $kept->fresh()->nawris_government_id);
    }

    public function test_an_empty_area_list_skips_the_city_instead_of_flagging_its_regions(): void
    {
        // Arrange — their area list for one city comes back empty while ours has links in it.
        $this->carrierAnswers([['id' => 11, 'name' => 'مصراتة']], ['11' => []]);
        $city = $this->linkedCity('مصراتة', 'مصراتة', '11');
        $region = $this->linkedRegion($city, 'إقزير', 'إقزير[S5]', '900');
        $waiting = NawrisGeographyChange::forceCreate([
            'run_id' => $this->run_()->id,
            'kind' => NawrisGeographyChangeKind::AreaNew,
            'status' => NawrisGeographyChangeStatus::Pending,
            'city_id' => $city->id,
            'new_name' => 'الجزيره[S5]',
            'new_remote_id' => '901',
            'fingerprint' => NawrisGeographyChange::fingerprintFor(NawrisGeographyChangeKind::AreaNew, $city->id, null, '901', 'الجزيره[S5]'),
        ]);

        // Act
        $run = $this->sync();

        // Assert — noted, not flagged, and what was waiting keeps waiting.
        $this->assertSame(['مصراتة'], $run->report['skipped_cities']);
        $this->assertCount(0, $this->changesOf(NawrisGeographyChangeKind::RegionMissing));
        $this->assertSame('إقزير[S5]', $region->fresh()->nawris_area_id);
        $this->assertSame(NawrisGeographyChangeStatus::Pending, $waiting->fresh()->status);
    }

    public function test_a_rename_leaves_open_parcels_destination_alone(): void
    {
        // Arrange — a parcel already on the road under the old name.
        $this->carrierAnswers([['id' => 18, 'name' => 'الحشان(s19)']]);
        $this->linkedCity('الحشان', 'الحشان(s18)', '18');
        $parcel = NawrisParcel::factory()->create(['government' => 'الحشان(s18)']);

        // Act
        $this->sync();

        // Assert — frozen at dispatch.
        $this->assertSame('الحشان(s18)', $parcel->fresh()->government);
    }

    public function test_office_pickup_cities_are_ignored(): void
    {
        // Arrange — a counter of ours whose name happens to be on their list.
        $this->carrierAnswers([['id' => 30, 'name' => 'قرجي']]);
        $counter = City::factory()->officePickup()->create(['name' => 'قرجي', 'nawris_government_id' => null]);

        // Act
        $run = $this->sync();

        // Assert
        $this->assertNull($counter->fresh()->nawris_government_id);
        $this->assertSame(0, NawrisGeographyChange::count());
        $this->assertSame([], $run->report['findings']);
        $this->assertSame([], $run->report['unmatched_cities']);
    }

    /** A linked region of a linked city, gone from that city's area list. */
    private function missingAreaFixture(): Region
    {
        $this->carrierAnswers(
            [['id' => 4, 'name' => 'طرابلس']],
            ['4' => [['id' => 70, 'name' => 'الظهرة']]],
        );
        $city = $this->linkedCity('طرابلس', 'طرابلس', '4');
        $this->linkedRegion($city, 'الظهرة', 'الظهرة', '70');

        return $this->linkedRegion($city, 'السبعة', 'السبعة', '77');
    }

    private function orderOn(Region $region, OrderStatus $status): Order
    {
        return Order::factory()->status($status)->create([
            'city_id' => $region->city_id,
            'region_id' => $region->id,
            'region_name' => $region->name,
        ]);
    }

    public function test_missing_area_counts_only_orders_not_sent_yet(): void
    {
        // Arrange
        $region = $this->missingAreaFixture();
        $this->orderOn($region, OrderStatus::Ready);
        $this->orderOn($region, OrderStatus::Ready);
        $this->orderOn($region, OrderStatus::New);
        $this->orderOn($region, OrderStatus::OutForDelivery);
        $this->orderOn($region, OrderStatus::Delivered);
        NawrisParcelOrder::factory()->create([
            'order_id' => $this->orderOn($region, OrderStatus::Ready)->id,
            'nawris_parcel_id' => NawrisParcel::factory(),
        ]);

        // Act
        $run = $this->sync();

        // Assert — out, closed and already-in-a-parcel orders cannot be changed, so they don't count.
        $missing = $this->changesOf(NawrisGeographyChangeKind::RegionMissing, NawrisGeographyChangeStatus::Pending);
        $this->assertCount(1, $missing);
        $this->assertSame($region->id, $missing[0]->region_id);
        $this->assertSame(3, $missing[0]->affected_orders);

        $finding = collect($run->report['findings'])->firstWhere('kind', 'region_missing');
        $this->assertSame(3, $finding['affected_orders']);
        $this->assertSame('السبعة', $finding['region_name']);
        $this->assertSame('طرابلس', $finding['city_name']);
    }

    public function test_the_count_is_refreshed_on_the_next_run(): void
    {
        // Arrange
        $region = $this->missingAreaFixture();
        $this->orderOn($region, OrderStatus::Ready);
        $this->orderOn($region, OrderStatus::Ready);
        $this->orderOn($region, OrderStatus::New);
        $this->sync();
        $this->orderOn($region, OrderStatus::Ready);

        // Act
        $this->sync();

        // Assert — the fingerprint is the same, the count is live.
        $missing = $this->changesOf(NawrisGeographyChangeKind::RegionMissing);
        $this->assertCount(1, $missing);
        $this->assertSame(NawrisGeographyChangeStatus::Pending, $missing[0]->status);
        $this->assertSame(4, $missing[0]->affected_orders);
    }

    public function test_a_reused_city_number_does_not_overwrite_a_name_that_still_exists(): void
    {
        // Arrange - number 4 now belongs to another government, while ours still exists as 232.
        $this->carrierAnswers([['id' => 4, 'name' => 'بنغازي'], ['id' => 232, 'name' => 'الحشان(s18)']]);
        $city = $this->linkedCity('الحشان', 'الحشان(s18)', '4');

        // Act
        $this->sync();

        // Assert - the exact name wins: the number follows it, the name dispatch sends stays.
        $city->refresh();
        $this->assertSame('الحشان(s18)', $city->nawris_government_id);
        $this->assertSame('232', $city->nawris_government_remote_id);
        $this->assertCount(0, $this->changesOf(NawrisGeographyChangeKind::CityRenamed));
        $this->assertCount(1, $this->changesOf(NawrisGeographyChangeKind::CityRenumbered, NawrisGeographyChangeStatus::Applied));
    }

    public function test_a_reused_region_number_does_not_overwrite_a_name_that_still_exists(): void
    {
        // Arrange
        $this->carrierAnswers(
            [['id' => 4, 'name' => 'طرابلس']],
            ['4' => [['id' => 70, 'name' => 'الظهرة'], ['id' => 71, 'name' => 'السبعة']]],
        );
        $city = $this->linkedCity('طرابلس', 'طرابلس', '4');
        $region = $this->linkedRegion($city, 'السبعة', 'السبعة', '70');

        // Act
        $this->sync();

        // Assert
        $region->refresh();
        $this->assertSame('السبعة', $region->nawris_area_id);
        $this->assertSame('71', $region->nawris_area_remote_id);
        $this->assertCount(0, $this->changesOf(NawrisGeographyChangeKind::RegionRenamed));
        $this->assertCount(1, $this->changesOf(NawrisGeographyChangeKind::RegionRenumbered, NawrisGeographyChangeStatus::Applied));
    }

    public function test_pending_region_rows_of_a_missing_city_are_kept(): void
    {
        // Arrange - one of three linked cities goes missing, so its areas are not read this run.
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس'], ['id' => 6, 'name' => 'بنغازي']]);
        $this->linkedCity('طرابلس', 'طرابلس', '4');
        $this->linkedCity('بنغازي', 'بنغازي', '6');
        $gone = $this->linkedCity('الحشان', 'الحشان(s18)', '18');
        $region = $this->linkedRegion($gone, 'السبعة', 'السبعة', '77');
        $run = $this->run_();
        $areaNew = NawrisGeographyChange::forceCreate([
            'run_id' => $run->id,
            'kind' => NawrisGeographyChangeKind::AreaNew,
            'status' => NawrisGeographyChangeStatus::Pending,
            'city_id' => $gone->id,
            'new_name' => 'الجزيره',
            'new_remote_id' => '901',
            'fingerprint' => NawrisGeographyChange::fingerprintFor(NawrisGeographyChangeKind::AreaNew, $gone->id, null, '901', 'الجزيره'),
        ]);
        $regionMissing = NawrisGeographyChange::forceCreate([
            'run_id' => $run->id,
            'kind' => NawrisGeographyChangeKind::RegionMissing,
            'status' => NawrisGeographyChangeStatus::Pending,
            'city_id' => $gone->id,
            'region_id' => $region->id,
            'old_name' => 'السبعة',
            'affected_orders' => 2,
            'fingerprint' => NawrisGeographyChange::fingerprintFor(NawrisGeographyChangeKind::RegionMissing, $gone->id, $region->id, null, null, 'السبعة', '77'),
        ]);

        // Act
        $this->sync();

        // Assert - same rows, still pending, not re-created.
        $this->assertSame(NawrisGeographyChangeStatus::Pending, $areaNew->fresh()->status);
        $this->assertSame(NawrisGeographyChangeStatus::Pending, $regionMissing->fresh()->status);
        $this->assertCount(1, $this->changesOf(NawrisGeographyChangeKind::RegionMissing));
        $this->assertCount(1, $this->changesOf(NawrisGeographyChangeKind::AreaNew));
    }

    public function test_a_rejected_missing_city_does_not_count_toward_the_loss_guard(): void
    {
        // Arrange - four linked, two gone; one of the two has a rejected CityMissing (kept linked).
        // Counted, two of four is over a third; without the kept one it is one of three.
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس'], ['id' => 6, 'name' => 'بنغازي']]);
        $this->linkedCity('طرابلس', 'طرابلس', '4');
        $this->linkedCity('بنغازي', 'بنغازي', '6');
        $this->linkedCity('الحشان', 'الحشان(s18)', '18');
        $kept = $this->linkedCity('سبها', 'سبها', '8');
        NawrisGeographyChange::forceCreate([
            'run_id' => $this->run_()->id,
            'kind' => NawrisGeographyChangeKind::CityMissing,
            'status' => NawrisGeographyChangeStatus::Rejected,
            'city_id' => $kept->id,
            'old_name' => 'سبها',
            'old_remote_id' => '8',
            'fingerprint' => NawrisGeographyChange::fingerprintFor(NawrisGeographyChangeKind::CityMissing, $kept->id, null, null, null, 'سبها', '8'),
        ]);

        // Act
        $run = $this->sync();

        // Assert - the run finishes instead of being refused every night.
        $this->assertSame('finished', $run->fresh()->status);
        $this->assertSame(1, NawrisGeographyChange::where('status', NawrisGeographyChangeStatus::Pending)->count());
    }

    public function test_a_region_rename_is_applied_with_a_row(): void
    {
        // Arrange - same number, new routing suffix.
        $this->carrierAnswers(
            [['id' => 11, 'name' => 'مصراتة']],
            ['11' => [['id' => 900, 'name' => 'إقزير[S6]']]],
        );
        $city = $this->linkedCity('مصراتة', 'مصراتة', '11');
        $region = $this->linkedRegion($city, 'إقزير', 'إقزير[S5]', '900');

        // Act
        $this->sync();

        // Assert
        $this->assertSame('إقزير[S6]', $region->fresh()->nawris_area_id);
        $this->assertCount(1, $this->changesOf(NawrisGeographyChangeKind::RegionRenamed, NawrisGeographyChangeStatus::Applied));
    }

    public function test_a_dry_run_reports_the_same_counts_as_the_real_run_after_it(): void
    {
        // Arrange - one applied rename, one pending proposal, one stale pending row to supersede.
        $this->carrierAnswers([['id' => 18, 'name' => 'الحشان(s19)'], ['id' => 9, 'name' => 'صلاح الدين']]);
        $this->linkedCity('الحشان', 'الحشان(s18)', '18');
        City::factory()->create(['name' => 'صلاج الدين', 'nawris_government_id' => null]);
        $stale = City::factory()->create(['name' => 'قديمة', 'nawris_government_id' => null]);
        NawrisGeographyChange::forceCreate([
            'run_id' => $this->run_()->id,
            'kind' => NawrisGeographyChangeKind::AreaNew,
            'status' => NawrisGeographyChangeStatus::Pending,
            'city_id' => $stale->id,
            'new_name' => 'قديم',
            'new_remote_id' => '5',
            'fingerprint' => NawrisGeographyChange::fingerprintFor(NawrisGeographyChangeKind::AreaNew, $stale->id, null, '5', 'قديم'),
        ]);

        // Act
        $dry = $this->sync(dryRun: true);
        $real = $this->sync();

        // Assert
        foreach (['applied', 'pending', 'superseded'] as $key) {
            $this->assertSame($real->report[$key], $dry->report[$key], $key);
        }
        $this->assertSame(1, $real->report['applied']);
        $this->assertSame(1, $real->report['pending']);
        $this->assertSame(1, $real->report['superseded']);
    }

    // ── the job, the lock, the command and the schedule ───────────────────────────────────

    public function test_a_sync_starts_a_running_run_and_queues_the_job(): void
    {
        // Arrange
        Queue::fake();

        // Act
        $run = app(CarrierService::class)->startGeographySync(NawrisGeographyTrigger::Manual, false, null);

        // Assert
        $this->assertSame('running', $run->status);
        $this->assertSame(NawrisGeographyTrigger::Manual, $run->trigger);
        Queue::assertPushed(SyncNawrisGeographyJob::class);
    }

    public function test_a_second_sync_while_one_runs_is_refused(): void
    {
        // Arrange
        Queue::fake();
        $this->run_();

        // Act + Assert
        $this->assertThrows(
            fn () => app(CarrierService::class)->startGeographySync(NawrisGeographyTrigger::Manual, false, null),
            NawrisGeographySyncAlreadyRunning::class,
        );
        $this->assertSame(1, NawrisGeographyRun::count());
        Queue::assertNothingPushed();
    }

    public function test_a_stale_running_run_does_not_block_and_is_marked_failed(): void
    {
        // Arrange - a run whose worker died 16 minutes ago, without marking itself.
        Queue::fake();
        $stale = $this->run_();
        $stale->forceFill(['started_at' => now()->subMinutes(16)])->save();

        // Act
        $run = app(CarrierService::class)->startGeographySync(NawrisGeographyTrigger::Manual, false, null);

        // Assert - the new run starts, and the old one reads as failed rather than running.
        $this->assertNotSame($stale->id, $run->id);
        Queue::assertPushed(SyncNawrisGeographyJob::class);
        $stale->refresh();
        $this->assertSame('failed', $stale->status);
        $this->assertSame('توقفت المزامنة دون أن تكتمل', $stale->error);
        $this->assertNotNull($stale->finished_at);
    }

    public function test_the_job_runs_the_sync(): void
    {
        // Arrange
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس']]);
        $city = City::factory()->create(['name' => 'طرابلس', 'nawris_government_id' => null]);
        $run = $this->run_();

        // Act
        (new SyncNawrisGeographyJob($run->id))->handle(app(CarrierService::class));

        // Assert
        $this->assertSame('finished', $run->fresh()->status);
        $this->assertSame('طرابلس', $city->fresh()->nawris_government_id);
    }

    public function test_the_job_skips_a_run_that_is_no_longer_running(): void
    {
        // Arrange
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس']]);
        $run = $this->run_();
        $run->markFailed('توقفت المزامنة دون أن تكتمل');

        // Act
        (new SyncNawrisGeographyJob($run->id))->handle(app(CarrierService::class));

        // Assert
        $this->assertSame('failed', $run->fresh()->status);
        Http::assertNothingSent();
    }

    public function test_a_job_the_queue_gave_up_on_marks_a_running_run_failed_but_never_a_finished_one(): void
    {
        // Arrange
        $running = $this->run_();
        $finished = $this->run_();
        $finished->markFinished(['applied' => 0, 'pending' => 0, 'superseded' => 0]);

        // Act - what the worker calls after a timeout or a crash.
        (new SyncNawrisGeographyJob($running->id))->failed(new \RuntimeException('has timed out'));
        (new SyncNawrisGeographyJob($finished->id))->failed(new \RuntimeException('has timed out'));

        // Assert
        $running->refresh();
        $this->assertSame('failed', $running->status);
        // The app shows the error to people: Arabic, not the queue's own words (already logged).
        $this->assertSame('توقفت المزامنة دون أن تكتمل', $running->error);
        $this->assertNotNull($running->finished_at);
        $this->assertSame('finished', $finished->fresh()->status);
        $this->assertNull($finished->fresh()->error);
    }

    public function test_the_job_waits_less_than_the_lock_lives(): void
    {
        // The worker must kill a hung run before the 15-minute lock lets another one start.
        $this->assertSame(600, (new SyncNawrisGeographyJob(1))->timeout);
    }

    public function test_the_command_exits_with_failure_when_the_run_fails(): void
    {
        // Arrange - another run holds the lock.
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس']]);
        $lock = Cache::lock('nawris:geography-sync', 900);
        $this->assertTrue($lock->get());

        // Act + Assert
        $this->artisan('nawris:sync-geography')
            ->expectsOutputToContain('جارية')
            ->assertFailed();
        $lock->release();

        $this->assertSame('failed', NawrisGeographyRun::query()->sole()->status);
    }

    public function test_the_command_fails_and_marks_the_run_when_the_sync_throws(): void
    {
        // Arrange - an empty list refuses the run.
        $this->carrierAnswers([]);

        // Act + Assert - the exception reaches artisan, which prints it and exits non-zero.
        $this->assertThrows(fn () => $this->artisan('nawris:sync-geography')->run(), NawrisGeographyLooksIncomplete::class);

        $run = NawrisGeographyRun::query()->sole();
        $this->assertSame('failed', $run->status);
        $this->assertStringContainsString('ناقصة', (string) $run->error);
    }

    public function test_a_failed_run_is_marked_failed_with_the_reason(): void
    {
        // Arrange
        $this->carrierAnswers([]);
        $run = $this->run_();

        // Act + Assert
        $this->assertThrows(fn () => app(CarrierService::class)->runGeographySync($run), NawrisGeographyLooksIncomplete::class);

        $run->refresh();
        $this->assertSame('failed', $run->status);
        $this->assertStringContainsString('ناقصة', (string) $run->error);
    }

    public function test_a_run_that_cannot_take_the_lock_is_marked_failed(): void
    {
        // Arrange
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس']]);
        $run = $this->run_();
        $lock = Cache::lock('nawris:geography-sync', 900);
        $this->assertTrue($lock->get());

        // Act
        app(CarrierService::class)->runGeographySync($run);
        $lock->release();

        // Assert
        $run->refresh();
        $this->assertSame('failed', $run->status);
        $this->assertStringContainsString('جارية', (string) $run->error);
    }

    public function test_the_command_dry_run_prints_and_writes_nothing(): void
    {
        // Arrange
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس']]);
        City::factory()->create(['name' => 'طرابلس', 'nawris_government_id' => null]);

        // Act + Assert
        $this->artisan('nawris:sync-geography --dry-run')
            ->expectsOutputToContain('معاينة')
            ->assertSuccessful();

        $this->assertSame(0, NawrisGeographyChange::count());
        $this->assertSame(1, NawrisGeographyRun::where('dry_run', true)->count());
    }

    public function test_the_command_applies_and_lists_what_waits_for_review(): void
    {
        // Arrange
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس'], ['id' => 9, 'name' => 'صلاح الدين']]);
        $exact = City::factory()->create(['name' => 'طرابلس', 'nawris_government_id' => null]);
        City::factory()->create(['name' => 'صلاج الدين', 'nawris_government_id' => null]);
        City::factory()->create(['name' => 'مصراتة', 'nawris_government_id' => null]);

        // Act
        $this->artisan('nawris:sync-geography')
            ->expectsOutputToContain('تم التحديث')
            ->expectsOutputToContain('مطابقات تقريبية')
            ->expectsOutputToContain('مدن لا مقابل لها عندهم')
            ->expectsOutputToContain('بانتظار المراجعة: 1')
            ->assertSuccessful();

        // Assert
        $this->assertSame('طرابلس', $exact->fresh()->nawris_government_id);
    }

    public function test_the_old_command_name_still_works(): void
    {
        // Arrange
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس']]);

        // Act + Assert
        $this->artisan('nawris:map-geography --dry-run')->assertSuccessful();
    }

    public function test_the_nightly_sync_is_scheduled(): void
    {
        // The schedule is registered when the console application starts, which a test must do itself.
        Artisan::all();

        $this->assertTrue(
            collect(app(Schedule::class)->events())->contains(fn ($event) => $event->description === 'nawris:geography-sync'),
        );
    }

    // ── cases ported from the retired matcher's test ──────────────────────────────────────

    public function test_a_region_is_linked_within_its_own_city(): void
    {
        // Arrange
        $this->carrierAnswers(
            [['id' => 4, 'name' => 'طرابلس']],
            ['4' => [['id' => 204, 'name' => 'الظهرة'], ['id' => 205, 'name' => 'قرجي']]],
        );
        $city = $this->linkedCity('طرابلس', 'طرابلس', '4');
        $region = Region::factory()->create(['city_id' => $city->id, 'name' => 'الظهره', 'nawris_area_id' => null]);

        // Act
        $this->sync();

        // Assert
        $this->assertSame('الظهرة', $region->fresh()->nawris_area_id);
        $this->assertSame('204', $region->fresh()->nawris_area_remote_id);
    }

    public function test_regions_of_a_city_they_do_not_have_are_left_alone(): void
    {
        // Arrange
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس']]);
        $city = City::factory()->create(['name' => 'مصراتة', 'nawris_government_id' => null]);
        $region = Region::factory()->create(['city_id' => $city->id, 'name' => 'الظهرة', 'nawris_area_id' => null]);

        // Act
        $run = $this->sync();

        // Assert
        $this->assertNull($region->fresh()->nawris_area_id);
        $this->assertContains('مصراتة', $run->report['unmatched_cities']);
    }

    public function test_a_region_they_do_not_have_is_reported_by_its_city(): void
    {
        // Arrange
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس']], ['4' => [['id' => 205, 'name' => 'قرجي']]]);
        $city = $this->linkedCity('طرابلس', 'طرابلس', '4');
        Region::factory()->create(['city_id' => $city->id, 'name' => 'الظهرة', 'nawris_area_id' => null]);

        // Act
        $run = $this->sync();

        // Assert
        $this->assertContains('طرابلس — الظهرة', $run->report['unmatched_regions']);
    }

    public function test_a_link_made_by_hand_is_never_overwritten_by_a_name_match(): void
    {
        // Arrange - linked to something else; their list also has our name, but we are not re-pointed.
        $this->carrierAnswers([['id' => 4, 'name' => 'طرابلس'], ['id' => 5, 'name' => 'شيء آخر']]);
        $city = $this->linkedCity('طرابلس', 'شيء آخر', '5');

        // Act
        $this->sync();

        // Assert
        $this->assertSame('شيء آخر', $city->fresh()->nawris_government_id);
        $this->assertSame('5', $city->fresh()->nawris_government_remote_id);
    }
}
