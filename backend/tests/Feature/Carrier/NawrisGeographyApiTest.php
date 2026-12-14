<?php

declare(strict_types=1);

namespace Tests\Feature\Carrier;

use App\Domain\Carrier\Enums\NawrisGeographyChangeKind as Kind;
use App\Domain\Carrier\Enums\NawrisGeographyChangeStatus as Status;
use App\Domain\Carrier\Enums\NawrisGeographyTrigger;
use App\Domain\Carrier\Jobs\SyncNawrisGeographyJob;
use App\Domain\Carrier\Models\NawrisGeographyChange;
use App\Domain\Carrier\Models\NawrisGeographyRun;
use App\Domain\Delivery\Models\City;
use App\Domain\Delivery\Models\Region;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Queue;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * The HTTP surface of the Nawris geography sync: starting a run, reading what it found, deciding.
 *
 * Nothing here may reach the carrier: the queue and HTTP are faked.
 */
class NawrisGeographyApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        Http::fake();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    /**
     * @return array<string, string>
     */
    private function auth(PermissionName ...$permissions): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, $permissions));

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    private function run_(string $status = 'finished', ?array $report = null): NawrisGeographyRun
    {
        return NawrisGeographyRun::forceCreate([
            'trigger' => NawrisGeographyTrigger::Console,
            'dry_run' => false,
            'status' => $status,
            'report' => $report,
            'started_at' => now(),
        ]);
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    private function change(Kind $kind, array $attributes = [], Status $status = Status::Pending): NawrisGeographyChange
    {
        $attributes += ['new_name' => null, 'new_remote_id' => null, 'city_id' => null, 'region_id' => null];

        return NawrisGeographyChange::forceCreate([
            'run_id' => $this->run_()->id,
            'kind' => $kind,
            'status' => $status,
            // Salted so two pending rows of one kind in a test never collide on the unique index.
            'fingerprint' => hash('sha256', NawrisGeographyChange::fingerprintFor(
                $kind,
                $attributes['city_id'],
                $attributes['region_id'],
                $attributes['new_remote_id'],
                $attributes['new_name'],
            ).random_int(0, 999999)),
            ...$attributes,
        ]);
    }

    public function test_viewer_without_cities_manage_cannot_start_a_sync(): void
    {
        Queue::fake();

        $this->withHeaders($this->auth(PermissionName::ViewCarrierParcels))
            ->postJson('/api/v1/carrier/geography/sync')
            ->assertForbidden();

        Queue::assertNothingPushed();
    }

    public function test_sync_returns_202_and_queues_the_job(): void
    {
        Queue::fake();
        $headers = $this->auth(PermissionName::ManageDeliveryLocations);

        $response = $this->withHeaders($headers)->postJson('/api/v1/carrier/geography/sync', ['dry_run' => 1]);

        $response->assertStatus(202)
            ->assertJsonPath('message', 'بدأت المزامنة')
            ->assertJsonPath('data.status', 'running')
            ->assertJsonPath('data.dry_run', true)
            ->assertJsonPath('data.trigger', 'manual');
        Queue::assertPushed(SyncNawrisGeographyJob::class);
        $this->assertDatabaseCount('nawris_geography_runs', 1);
    }

    public function test_sync_while_running_answers_with_the_arabic_message(): void
    {
        Queue::fake();
        $this->run_('running');

        $response = $this->withHeaders($this->auth(PermissionName::ManageDeliveryLocations))
            ->postJson('/api/v1/carrier/geography/sync');

        $response->assertStatus(422)->assertJsonPath('message', 'مزامنة مناطق نورس جارية الآن');
        Queue::assertNothingPushed();
    }

    public function test_changes_default_to_pending(): void
    {
        $city = City::factory()->create();
        $pending = $this->change(Kind::CityMissing, ['city_id' => $city->id]);
        $this->change(Kind::CityRenamed, ['city_id' => $city->id], Status::Applied);
        $this->change(Kind::CityProposed, ['city_id' => $city->id], Status::Rejected);
        $headers = $this->auth(PermissionName::ViewCarrierParcels);

        $default = $this->withHeaders($headers)->getJson('/api/v1/carrier/geography/changes');
        $applied = $this->withHeaders($headers)->getJson('/api/v1/carrier/geography/changes?status=applied');
        $decided = $this->withHeaders($headers)->getJson('/api/v1/carrier/geography/changes?status=decided');

        $default->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $pending->id)
            ->assertJsonPath('data.0.kind', 'city_missing')
            ->assertJsonPath('data.0.kind_label', Kind::CityMissing->label())
            ->assertJsonPath('data.0.status', 'pending')
            ->assertJsonPath('data.0.city.id', $city->id)
            ->assertJsonPath('data.0.region', null)
            ->assertJsonPath('data.0.decided_by', null);
        $applied->assertOk()->assertJsonCount(1, 'data');
        $decided->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.status', 'rejected');
        $this->withHeaders($headers)->getJson('/api/v1/carrier/geography/changes?status=bogus')
            ->assertStatus(422);
    }

    public function test_pending_changes_list_new_areas_after_every_other_kind(): void
    {
        // Arrange - a first run raises the city-level rows first, so they hold the lowest ids.
        $city = City::factory()->create();
        $missing = $this->change(Kind::CityMissing, ['city_id' => $city->id]);
        $olderArea = $this->change(Kind::AreaNew, ['city_id' => $city->id, 'new_name' => 'a', 'new_remote_id' => '1']);
        $proposed = $this->change(Kind::CityProposed, ['city_id' => $city->id, 'new_name' => 'b', 'new_remote_id' => '2']);
        $newerArea = $this->change(Kind::AreaNew, ['city_id' => $city->id, 'new_name' => 'c', 'new_remote_id' => '3']);

        // Act
        $response = $this->withHeaders($this->auth(PermissionName::ViewCarrierParcels))
            ->getJson('/api/v1/carrier/geography/changes');

        // Assert - other kinds newest first, then new areas newest first.
        $response->assertOk();
        $this->assertSame(
            [$proposed->id, $missing->id, $newerArea->id, $olderArea->id],
            array_column($response->json('data'), 'id'),
        );
    }

    public function test_approving_a_new_area_under_a_taken_name_answers_422(): void
    {
        $city = City::factory()->create();
        Region::factory()->create(['city_id' => $city->id, 'name' => 'إقزير']);
        $change = $this->change(Kind::AreaNew, ['city_id' => $city->id, 'new_name' => 'إقزير[S5]', 'new_remote_id' => '900']);

        $this->withHeaders($this->auth(PermissionName::ManageDeliveryLocations))
            ->postJson("/api/v1/carrier/geography/changes/{$change->id}/approve")
            ->assertStatus(422)
            ->assertJsonPath('message', 'توجد منطقة بهذا الاسم في المدينة — اكتب اسماً آخر');

        $this->assertSame(Status::Pending, $change->fresh()->status);
    }

    public function test_approve_and_reject_routes_need_cities_manage(): void
    {
        $city = City::factory()->create();
        $change = $this->change(Kind::CityMissing, ['city_id' => $city->id]);
        $headers = $this->auth(PermissionName::ViewCarrierParcels);

        $this->withHeaders($headers)->postJson("/api/v1/carrier/geography/changes/{$change->id}/approve")
            ->assertForbidden();
        $this->withHeaders($headers)->postJson("/api/v1/carrier/geography/changes/{$change->id}/reject")
            ->assertForbidden();

        $manager = $this->auth(PermissionName::ManageDeliveryLocations);
        $this->withHeaders($manager)->postJson("/api/v1/carrier/geography/changes/{$change->id}/reject")
            ->assertOk()
            ->assertJsonPath('data.status', 'rejected')
            ->assertJsonPath('data.decided_by.id', fn ($id) => $id !== null);
    }

    public function test_run_show_includes_the_report(): void
    {
        $run = $this->run_('finished', ['applied' => 3, 'pending' => 1]);
        $headers = $this->auth(PermissionName::ViewCarrierParcels);

        $this->withHeaders($headers)->getJson("/api/v1/carrier/geography/runs/{$run->id}")
            ->assertOk()
            ->assertJsonPath('data.report.applied', 3)
            ->assertJsonPath('data.status', 'finished');

        $list = $this->withHeaders($headers)->getJson('/api/v1/carrier/geography/runs');
        $list->assertOk()->assertJsonPath('data.0.id', $run->id);
        $this->assertArrayNotHasKey('report', $list->json('data.0'));
    }

    public function test_change_orders_lists_only_orders_not_sent_yet(): void
    {
        $city = City::factory()->create();
        $change = $this->change(Kind::CityMissing, ['city_id' => $city->id]);
        $waiting = Order::factory()->create(['city_id' => $city->id]);
        Order::factory()->create(['city_id' => $city->id, 'status' => OrderStatus::OutForDelivery]);
        Order::factory()->create(['city_id' => City::factory()->create()->id]);
        $headers = $this->auth(PermissionName::ViewCarrierParcels);

        $this->withHeaders($headers)->getJson("/api/v1/carrier/geography/changes/{$change->id}/orders")
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $waiting->id);

        $other = $this->change(Kind::AreaNew, ['city_id' => $city->id, 'new_name' => 'x', 'new_remote_id' => '1']);
        $this->withHeaders($headers)->getJson("/api/v1/carrier/geography/changes/{$other->id}/orders")
            ->assertOk()
            ->assertJsonCount(0, 'data');
    }

    public function test_reject_new_areas_needs_cities_manage_and_answers_the_count(): void
    {
        $city = City::factory()->create();
        $this->change(Kind::AreaNew, ['city_id' => $city->id, 'new_name' => 'a', 'new_remote_id' => '1']);
        $this->change(Kind::AreaNew, ['city_id' => $city->id, 'new_name' => 'b', 'new_remote_id' => '2']);
        $url = "/api/v1/carrier/geography/cities/{$city->id}/reject-new-areas";

        $this->withHeaders($this->auth(PermissionName::ViewCarrierParcels))->postJson($url)->assertForbidden();

        $this->withHeaders($this->auth(PermissionName::ManageDeliveryLocations))->postJson($url)
            ->assertOk()
            ->assertJsonPath('data.rejected', 2);
        $this->assertSame(0, NawrisGeographyChange::where('status', Status::Pending)->count());
    }
}
