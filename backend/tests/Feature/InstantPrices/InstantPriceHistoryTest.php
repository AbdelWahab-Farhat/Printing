<?php

declare(strict_types=1);

namespace Tests\Feature\InstantPrices;

use App\Domain\Catalog\Models\ProductPriceTier;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Actions\RecordInstantPriceRevisions;
use App\Domain\Order\Events\InstantPricesChanged;
use App\Domain\Order\Models\InstantPriceRevision;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Event;
use Tests\Support\SellsAtTheCounter;
use Tests\Support\WatchesInstantPrices;
use Tests\TestCase;

/**
 * The price history every comparison on the home screen is made against
 * (INSTANT-PRICES-HANDOVER.md §4.3; spec §6, §11).
 */
class InstantPriceHistoryTest extends TestCase
{
    use RefreshDatabase;
    use SellsAtTheCounter;
    use WatchesInstantPrices;

    protected function setUp(): void
    {
        parent::setUp();

        $this->registerPermissions();
    }

    private function record(?int $actorId = null): void
    {
        app(RecordInstantPriceRevisions::class)($actorId);
    }

    /**
     * @return list<list<string>>
     */
    private function pricesOf(InstantPriceRevision $revision): array
    {
        return array_map(fn (array $size): array => [$size['label'], $size['price']], $revision->snapshot['sizes']);
    }

    public function test_the_first_run_rebuilds_history_from_deleted_tiers_with_their_real_times_and_authors(): void
    {
        // Arrange — the local catalogue's own story: 32, then 32/35/37/40, then 32 again.
        $editor = User::factory()->create();
        Auth::setUser($editor);
        $this->travelTo(Carbon::parse('2026-08-23 10:00:00'));
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $this->travelTo(Carbon::parse('2026-08-25 11:30:00'));
        $this->reprice($sizes[1], '35.000');
        $this->reprice($sizes[2], '37.000');
        $this->travelTo(Carbon::parse('2026-08-25 11:30:03'));
        $this->reprice($sizes[3], '40.000');
        $this->travelTo(Carbon::parse('2026-08-27 08:00:00'));
        $this->repriceAll($sizes, '32.000');
        Auth::forgetUser();
        $this->travelTo(Carbon::parse('2026-12-02 09:00:00'));

        // Act
        $this->record();

        // Assert
        $revisions = InstantPriceRevision::query()->where('product_id', $product->id)->orderBy('id')->get();
        $this->assertCount(3, $revisions);
        $this->assertSame(
            ['2026-08-23 10:00:00', '2026-08-25 11:30:03', '2026-08-27 08:00:00'],
            $revisions->map(fn (InstantPriceRevision $revision) => $revision->created_at?->toDateTimeString())->all(),
        );
        $this->assertSame([true, false, false], $revisions->pluck('is_initial')->all());
        $this->assertSame([$editor->id, $editor->id, $editor->id], $revisions->pluck('changed_by')->all());
        $this->assertSame(
            [['صغير', '32.000'], ['متوسط', '35.000'], ['كبير', '37.000'], ['إكسترا', '40.000']],
            $this->pricesOf($revisions[1]),
        );
        $this->assertSame('32.000', $revisions[2]->snapshot['sizes'][3]['price']);
    }

    public function test_a_save_that_changes_no_price_records_nothing(): void
    {
        // Arrange — a product save deletes and recreates every tier even when nothing moved.
        $this->travelTo(Carbon::parse('2026-11-01 09:00:00'));
        [$product, $sizes] = $this->shippingBags();
        $this->record();
        $this->travel(1)->hours();
        $this->repriceAll($sizes, '36.000');

        // Act
        $this->record();

        // Assert
        $this->assertSame(1, InstantPriceRevision::query()->where('product_id', $product->id)->count());
    }

    public function test_history_with_no_real_change_collapses_to_one_initial_revision(): void
    {
        // Arrange
        $this->travelTo(Carbon::parse('2026-11-01 09:00:00'));
        [$product, $sizes] = $this->shippingBags();
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');

        // Act
        $this->record();

        // Assert
        $revision = InstantPriceRevision::query()->where('product_id', $product->id)->sole();
        $this->assertTrue($revision->is_initial);
        $this->assertSame('2026-11-01 09:00:00', $revision->created_at?->toDateTimeString());
    }

    public function test_a_change_after_the_first_run_is_recorded_now_with_its_author(): void
    {
        // Arrange
        $this->travelTo(Carbon::parse('2026-11-01 09:00:00'));
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $this->record();
        $this->travelTo(Carbon::parse('2026-11-05 12:00:00'));
        $this->repriceAll($sizes, '36.000');
        $admin = User::factory()->create();

        // Act
        $this->record($admin->id);

        // Assert
        $latest = InstantPriceRevision::query()->where('product_id', $product->id)->latest('id')->firstOrFail();
        $this->assertFalse($latest->is_initial);
        $this->assertSame($admin->id, $latest->changed_by);
        $this->assertSame('2026-11-05 12:00:00', $latest->created_at?->toDateTimeString());
        $this->assertSame('36.000', $latest->snapshot['sizes'][0]['price']);
        $this->assertSame('kilogram', $latest->snapshot['unit']);
        $this->assertSame(25, $latest->snapshot['sizes'][0]['width_cm']);
    }

    public function test_recording_twice_adds_nothing(): void
    {
        // Arrange
        $this->shippingBags();
        $this->record();

        // Act
        $this->record();

        // Assert
        $this->assertSame(1, InstantPriceRevision::query()->count());
    }

    public function test_a_live_change_is_announced_and_rebuilt_history_is_not(): void
    {
        // Arrange
        Event::fake([InstantPricesChanged::class]);
        $this->travelTo(Carbon::parse('2026-11-01 09:00:00'));
        [$product, $sizes] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '34.000');
        $this->record();
        Event::assertNotDispatched(InstantPricesChanged::class);
        $this->travel(1)->days();
        $this->repriceAll($sizes, '36.000');
        $admin = User::factory()->create();

        // Act
        $this->record($admin->id);

        // Assert
        $latest = InstantPriceRevision::query()->where('product_id', $product->id)->latest('id')->firstOrFail();
        Event::assertDispatched(
            InstantPricesChanged::class,
            fn (InstantPricesChanged $event) => $event->revisionIds === [$latest->id] && $event->actorId === $admin->id,
        );
    }

    public function test_a_size_added_later_enters_history_from_its_own_save(): void
    {
        // Arrange — a size added on a later save has no price before that save.
        $this->travelTo(Carbon::parse('2026-11-01 09:00:00'));
        [$product] = $this->shippingBags();
        $this->travelTo(Carbon::parse('2026-11-03 09:00:00'));
        $this->sizeOf($product, 'جامبو', 60, 70, '36.000', 4);

        // Act
        $this->record();

        // Assert
        $revisions = InstantPriceRevision::query()->where('product_id', $product->id)->orderBy('id')->get();
        $this->assertCount(2, $revisions);
        $this->assertCount(4, $revisions[0]->snapshot['sizes']);
        $this->assertCount(5, $revisions[1]->snapshot['sizes']);
        $this->assertSame(0, ProductPriceTier::onlyTrashed()->count());
    }
}
