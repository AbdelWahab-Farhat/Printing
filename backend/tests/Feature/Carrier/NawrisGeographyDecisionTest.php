<?php

declare(strict_types=1);

namespace Tests\Feature\Carrier;

use App\Domain\Carrier\Actions\SyncNawrisGeography;
use App\Domain\Carrier\CarrierService;
use App\Domain\Carrier\Enums\NawrisGeographyChangeKind as Kind;
use App\Domain\Carrier\Enums\NawrisGeographyChangeStatus as Status;
use App\Domain\Carrier\Enums\NawrisGeographyTrigger;
use App\Domain\Carrier\Events\NawrisGeographyChanged;
use App\Domain\Carrier\Exceptions\CityHasNoNawrisMapping;
use App\Domain\Carrier\Exceptions\NawrisGeographyChangeAlreadyDecided;
use App\Domain\Carrier\Exceptions\NawrisGeographyRegionNameTaken;
use App\Domain\Carrier\Models\NawrisGeographyChange;
use App\Domain\Carrier\Models\NawrisGeographyRun;
use App\Domain\Delivery\Enums\FulfilmentType;
use App\Domain\Delivery\Models\City;
use App\Domain\Delivery\Models\Region;
use App\Domain\Identity\Models\User;
use App\Domain\Notification\Enums\NotificationType;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Event;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

/**
 * An admin deciding on what the Nawris sync raised, and the notification that tells them it did.
 *
 * `Http::fake()` wherever a test could reach the carrier.
 */
class NawrisGeographyDecisionTest extends TestCase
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

    private function carrier(): CarrierService
    {
        return app(CarrierService::class);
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
            'fingerprint' => NawrisGeographyChange::fingerprintFor(
                $kind,
                $attributes['city_id'],
                $attributes['region_id'],
                $attributes['new_remote_id'],
                $attributes['new_name'],
            ),
            ...$attributes,
        ]);
    }

    private function newArea(City $city, string $name, string $remoteId, Status $status = Status::Pending): NawrisGeographyChange
    {
        return $this->change(Kind::AreaNew, [
            'city_id' => $city->id,
            'new_name' => $name,
            'new_remote_id' => $remoteId,
        ], $status);
    }

    public function test_approving_a_proposal_links_the_city(): void
    {
        // Arrange
        $admin = User::factory()->create();
        $city = City::factory()->create(['name' => 'الحشان', 'nawris_government_id' => null]);
        $change = $this->change(Kind::CityProposed, ['city_id' => $city->id, 'new_name' => 'الحشان(s19)', 'new_remote_id' => '19']);

        // Act
        $decided = $this->carrier()->approveGeographyChange($change, $admin->id);

        // Assert
        $city->refresh();
        $this->assertSame('الحشان(s19)', $city->nawris_government_id);
        $this->assertSame('19', $city->nawris_government_remote_id);
        $this->assertSame('الحشان', $city->name);
        $this->assertSame(Status::Approved, $decided->status);
        $this->assertSame($admin->id, $decided->decided_by);
        $this->assertNotNull($decided->decided_at);
    }

    public function test_approving_missing_unlinks_so_dispatch_refuses_by_name(): void
    {
        // Arrange
        Http::fake();
        $admin = User::factory()->create();
        $city = City::factory()->create([
            'fulfilment_type' => FulfilmentType::Delivery,
            'nawris_government_id' => 'الحشان(s18)',
            'nawris_government_remote_id' => '18',
        ]);
        $order = Order::factory()->create([
            'city_id' => $city->id,
            'city_name' => $city->name,
            'status' => OrderStatus::Ready,
            'fulfilment_type' => FulfilmentType::Delivery,
        ]);
        $change = $this->change(Kind::CityMissing, ['city_id' => $city->id]);

        // Act
        $this->carrier()->approveGeographyChange($change, $admin->id);

        // Assert
        $city->refresh();
        $this->assertNull($city->nawris_government_id);
        $this->assertNull($city->nawris_government_remote_id);
        $this->assertThrows(fn () => $this->carrier()->dispatchOrder($order), CityHasNoNawrisMapping::class);
        Http::assertNothingSent();
    }

    public function test_approving_a_new_area_creates_the_region_with_a_clean_name(): void
    {
        // Arrange
        $admin = User::factory()->create();
        $city = City::factory()->create();
        $change = $this->newArea($city, 'إقزير[S5]', '900');

        // Act
        $this->carrier()->approveGeographyChange($change, $admin->id);

        // Assert
        $region = Region::query()->where('city_id', $city->id)->firstOrFail();
        $this->assertSame('إقزير', $region->name);
        $this->assertSame('إقزير[S5]', $region->nawris_area_id);
        $this->assertSame('900', $region->nawris_area_remote_id);
        $this->assertSame(Status::Approved, $change->fresh()->status);
    }

    public function test_approving_a_new_area_uses_the_name_the_admin_typed(): void
    {
        // Arrange
        $admin = User::factory()->create();
        $city = City::factory()->create();
        $change = $this->newArea($city, 'إقزير[S5]', '900');

        // Act
        $this->carrier()->approveGeographyChange($change, $admin->id, 'حي إقزير');

        // Assert
        $region = Region::query()->where('city_id', $city->id)->firstOrFail();
        $this->assertSame('حي إقزير', $region->name);
        $this->assertSame('إقزير[S5]', $region->nawris_area_id);
    }

    public function test_approving_a_new_area_under_a_name_a_live_region_uses_is_refused(): void
    {
        // Arrange - the city already has a region called what the admin chose.
        $admin = User::factory()->create();
        $city = City::factory()->create();
        Region::factory()->create(['city_id' => $city->id, 'name' => 'إقزير']);
        $change = $this->newArea($city, 'إقزير[S5]', '900');

        // Act + Assert
        $this->assertThrows(
            fn () => $this->carrier()->approveGeographyChange($change, $admin->id),
            NawrisGeographyRegionNameTaken::class,
            'توجد منطقة بهذا الاسم في المدينة — اكتب اسماً آخر',
        );

        // Assert - nothing created, and the suggestion still waits.
        $this->assertSame(1, Region::query()->where('city_id', $city->id)->count());
        $this->assertSame(Status::Pending, $change->fresh()->status);
    }

    public function test_a_deleted_region_does_not_block_its_name(): void
    {
        // Arrange
        $admin = User::factory()->create();
        $city = City::factory()->create();
        Region::factory()->create(['city_id' => $city->id, 'name' => 'إقزير'])->delete();
        $change = $this->newArea($city, 'إقزير[S5]', '900');

        // Act
        $this->carrier()->approveGeographyChange($change, $admin->id);

        // Assert
        $this->assertSame(Status::Approved, $change->fresh()->status);
        $this->assertSame(1, Region::query()->where('city_id', $city->id)->count());
    }

    public function test_rejecting_keeps_our_rows_untouched(): void
    {
        // Arrange
        $admin = User::factory()->create();
        $city = City::factory()->create(['nawris_government_id' => 'الحشان(s18)', 'nawris_government_remote_id' => '18']);
        $change = $this->change(Kind::CityMissing, ['city_id' => $city->id]);

        // Act
        $decided = $this->carrier()->rejectGeographyChange($change, $admin->id);

        // Assert
        $city->refresh();
        $this->assertSame('الحشان(s18)', $city->nawris_government_id);
        $this->assertSame('18', $city->nawris_government_remote_id);
        $this->assertSame(Status::Rejected, $decided->status);
        $this->assertSame($admin->id, $decided->decided_by);
        $this->assertNotNull($decided->decided_at);
    }

    public function test_a_decided_change_cannot_be_decided_again(): void
    {
        // Arrange
        $admin = User::factory()->create();
        $city = City::factory()->create();
        $change = $this->change(Kind::CityMissing, ['city_id' => $city->id]);
        $this->carrier()->rejectGeographyChange($change, $admin->id);

        // Act + Assert — a stale copy of the row in another admin's hands is refused too.
        $this->assertThrows(fn () => $this->carrier()->approveGeographyChange($change, $admin->id), NawrisGeographyChangeAlreadyDecided::class);
        $this->assertThrows(fn () => $this->carrier()->rejectGeographyChange($change, $admin->id), NawrisGeographyChangeAlreadyDecided::class);
        $this->assertSame(Status::Rejected, $change->fresh()->status);
    }

    // ── rejecting every new area of a city ───────────────────────────────────────────────

    public function test_bulk_reject_takes_only_that_citys_pending_new_areas(): void
    {
        // Arrange
        $admin = User::factory()->create();
        $city = City::factory()->create();
        $other = City::factory()->create();
        $mine = [$this->newArea($city, 'أ[S1]', '1'), $this->newArea($city, 'ب[S1]', '2')];
        $otherCity = $this->newArea($other, 'ج[S1]', '3');
        $decided = $this->newArea($city, 'د[S1]', '4', Status::Approved);
        $proposal = $this->change(Kind::RegionProposed, ['city_id' => $city->id, 'new_name' => 'هـ', 'new_remote_id' => '5']);

        // Act
        $count = $this->carrier()->rejectNewAreasFor($city->id, $admin->id);

        // Assert
        $this->assertSame(2, $count);

        foreach ($mine as $change) {
            $fresh = $change->fresh();
            $this->assertSame(Status::Rejected, $fresh->status);
            $this->assertSame($admin->id, $fresh->decided_by);
            $this->assertNotNull($fresh->decided_at);
        }

        $this->assertSame(Status::Pending, $otherCity->fresh()->status);
        $this->assertSame(Status::Approved, $decided->fresh()->status);
        $this->assertSame(Status::Pending, $proposal->fresh()->status);
    }

    public function test_a_following_sync_does_not_raise_bulk_rejected_areas_again(): void
    {
        // Arrange
        Http::fake([
            '*get-government*' => Http::response(['result' => [['id' => 11, 'name' => 'مصراتة']]], 200),
            '*get-area/11*' => Http::response(['result' => [['id' => 900, 'name' => 'إقزير[S5]'], ['id' => 901, 'name' => 'الجزيره[S5]']]], 200),
            '*' => Http::response(['result' => []], 200),
        ]);
        $admin = User::factory()->create();
        $city = City::factory()->create(['name' => 'مصراتة', 'nawris_government_id' => 'مصراتة', 'nawris_government_remote_id' => '11']);
        app(SyncNawrisGeography::class)($this->run_());
        $this->assertSame(2, NawrisGeographyChange::where('status', Status::Pending)->count());

        // Act
        $this->assertSame(2, $this->carrier()->rejectNewAreasFor($city->id, $admin->id));
        $run = app(SyncNawrisGeography::class)($this->run_());

        // Assert
        $this->assertSame(0, NawrisGeographyChange::where('status', Status::Pending)->count());
        $this->assertSame([], $run->report['findings']);
    }

    // ── the notification ─────────────────────────────────────────────────────────────────

    public function test_a_run_with_changes_notifies_location_managers_once(): void
    {
        // Arrange — a rename is applied, so the run changed something.
        Event::fake([NawrisGeographyChanged::class]);
        Http::fake([
            '*get-government*' => Http::response(['result' => [['id' => 18, 'name' => 'الحشان(s19)']]], 200),
            '*' => Http::response(['result' => []], 200),
        ]);
        City::factory()->create(['name' => 'الحشان', 'nawris_government_id' => 'الحشان(s18)', 'nawris_government_remote_id' => '18']);

        // Act
        $run = app(SyncNawrisGeography::class)($this->run_());

        // Assert
        Event::assertDispatchedTimes(NawrisGeographyChanged::class, 1);
        Event::assertDispatched(
            NawrisGeographyChanged::class,
            fn (NawrisGeographyChanged $event): bool => $event->runId === $run->id
                && $event->applied === 1
                && $event->pending === 0
                && $event->missingWithOrders === [],
        );

        // Act — the same list again finds nothing, and a preview of a change is silent.
        app(SyncNawrisGeography::class)($this->run_());
        City::query()->update(['nawris_government_id' => 'الحشان(s18)']);
        app(SyncNawrisGeography::class)($this->run_(dryRun: true));

        // Assert
        Event::assertDispatchedTimes(NawrisGeographyChanged::class, 1);
    }

    public function test_a_new_missing_area_with_orders_is_listed_most_orders_first(): void
    {
        // Arrange — two of three regions are gone; the government itself is still listed.
        Event::fake([NawrisGeographyChanged::class]);
        Http::fake([
            '*get-government*' => Http::response(['result' => [['id' => 4, 'name' => 'طرابلس']]], 200),
            '*get-area/4*' => Http::response(['result' => [['id' => 1, 'name' => 'الهضبة']]], 200),
            '*' => Http::response(['result' => []], 200),
        ]);
        $city = City::factory()->create(['name' => 'طرابلس', 'nawris_government_id' => 'طرابلس', 'nawris_government_remote_id' => '4']);
        $kept = Region::factory()->create(['city_id' => $city->id, 'name' => 'الهضبة', 'nawris_area_id' => 'الهضبة', 'nawris_area_remote_id' => '1']);
        $few = Region::factory()->create(['city_id' => $city->id, 'name' => 'السبعة', 'nawris_area_id' => 'السبعة', 'nawris_area_remote_id' => '7']);
        $many = Region::factory()->create(['city_id' => $city->id, 'name' => 'الظهرة', 'nawris_area_id' => 'الظهرة', 'nawris_area_remote_id' => '8']);

        foreach ([[$few, 1], [$many, 3]] as [$region, $orders]) {
            Order::factory()->count($orders)->status(OrderStatus::Ready)->create([
                'city_id' => $city->id,
                'region_id' => $region->id,
                'fulfilment_type' => FulfilmentType::Delivery,
            ]);
        }

        // Act
        app(SyncNawrisGeography::class)($this->run_());

        // Assert
        Event::assertDispatched(
            NawrisGeographyChanged::class,
            fn (NawrisGeographyChanged $event): bool => $event->missingWithOrders === [
                ['name' => 'الظهرة (طرابلس)', 'kind' => 'region', 'orders' => 3],
                ['name' => 'السبعة (طرابلس)', 'kind' => 'region', 'orders' => 1],
            ],
        );
        $this->assertNotNull($kept);
    }

    public function test_the_notification_says_city_for_a_missing_city(): void
    {
        // Arrange
        $definition = app(NotificationType::NawrisGeographyChanged->definition());

        // Act
        $rendered = $definition->render([
            'run_id' => 1,
            'applied' => 0,
            'pending' => 1,
            'missing' => [['name' => 'الحشان', 'kind' => 'city', 'orders' => 4]],
        ]);

        // Assert
        $this->assertStringContainsString('مدينة الحشان اختفت من نورس', $rendered->body);
        $this->assertStringContainsString('4 طلبيات لم تُرسل بعد تستخدمها', $rendered->body);
        $this->assertStringNotContainsString('منطقة', $rendered->body);
    }

    public function test_the_notification_names_the_missing_area_and_its_orders(): void
    {
        // Arrange
        $definition = app(NotificationType::NawrisGeographyChanged->definition());

        // Act
        $rendered = $definition->render([
            'run_id' => 1,
            'applied' => 1,
            'pending' => 2,
            'missing' => [['name' => 'السبعة (طرابلس)', 'kind' => 'region', 'orders' => 4]],
        ]);
        $plain = $definition->render(['run_id' => 1, 'applied' => 3, 'pending' => 2, 'missing' => []]);

        // Assert
        $this->assertSame('تحديث مناطق نورس', $rendered->title);
        $this->assertStringContainsString('السبعة (طرابلس)', $rendered->body);
        $this->assertStringContainsString('4 طلبيات', $rendered->body);
        $this->assertStringContainsString('و2 تغييرات أخرى', $rendered->body);
        $this->assertSame('/nawris-geography', $rendered->route);
        $this->assertSame('طُبّق 3 تحديثات، و2 بانتظار مراجعتك', $plain->body);
    }
}
