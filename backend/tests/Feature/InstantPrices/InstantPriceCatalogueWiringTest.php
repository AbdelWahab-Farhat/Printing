<?php

declare(strict_types=1);

namespace Tests\Feature\InstantPrices;

use App\Domain\Catalog\Events\CatalogueChanged;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Identity\Enums\RoleName;
use App\Domain\Identity\Models\Role;
use App\Domain\Identity\Models\User;
use App\Domain\Notification\Listeners\NotifyWhenInstantPricesChange;
use App\Domain\Order\Actions\RecordInstantPriceRevisions;
use App\Domain\Order\Events\InstantPricesChanged;
use App\Domain\Order\Listeners\RecordInstantPricesWhenCatalogueChanges;
use App\Domain\Order\Models\InstantPriceRevision;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Event;
use Tests\Support\SellsAtTheCounter;
use Tests\Support\WatchesInstantPrices;
use Tests\TestCase;

/**
 * A price saved on the product screen reaches the instant-sale history at once, with its author
 * (INSTANT-PRICES-HANDOVER.md §4.3).
 */
class InstantPriceCatalogueWiringTest extends TestCase
{
    use RefreshDatabase;
    use SellsAtTheCounter;
    use WatchesInstantPrices;

    protected function setUp(): void
    {
        parent::setUp();

        $this->registerPermissions();
        $this->travelTo(Carbon::parse('2026-11-01 09:00:00'));
    }

    private function admin(): User
    {
        Role::findOrCreate(RoleName::Admin->value, 'web');

        $user = User::factory()->create();
        $user->assignRole(RoleName::Admin->value);

        return $user;
    }

    /**
     * The product form as the app sends it, every size at one new price.
     *
     * @return array<string, mixed>
     */
    private function save(Product $product, string $price): array
    {
        return [
            'product_category_id' => $product->product_category_id,
            'name' => $product->name,
            'pricing_unit' => $product->pricing_unit->value,
            'pricing_mode' => 'tiered',
            'min_order_quantity' => 1,
            'variants' => $product->variants()->get()->map(fn (ProductVariant $variant): array => [
                'id' => $variant->id,
                'stock_item_id' => $variant->stock_item_id,
                'label' => $variant->label,
                'width_cm' => $variant->width_cm,
                'height_cm' => $variant->height_cm,
                'sort_order' => $variant->sort_order,
                'price_tiers' => [['min_quantity' => 1, 'unit_price' => $price]],
            ])->all(),
        ];
    }

    public function test_a_price_saved_on_the_product_screen_is_recorded_with_its_author(): void
    {
        // Arrange
        [$product] = $this->shippingBags(['32.000', '32.000', '32.000', '32.000']);
        app(RecordInstantPriceRevisions::class)();
        $admin = $this->admin();
        $this->travel(1)->days();

        // Act
        $response = $this->withHeaders($this->headersFor($admin))
            ->putJson("/api/v1/products/{$product->id}", $this->save($product, '36'));

        // Assert
        $response->assertOk();
        $latest = InstantPriceRevision::query()->where('product_id', $product->id)->latest('id')->firstOrFail();
        $this->assertSame('36.000', $latest->snapshot['sizes'][0]['price']);
        $this->assertSame($admin->id, $latest->changed_by);
        $this->assertSame('2026-11-02 09:00:00', $latest->created_at?->toDateTimeString());
    }

    public function test_a_save_that_moves_no_price_records_nothing(): void
    {
        // Arrange
        [$product] = $this->shippingBags();
        app(RecordInstantPriceRevisions::class)();
        $admin = $this->admin();

        // Act
        $response = $this->withHeaders($this->headersFor($admin))
            ->putJson("/api/v1/products/{$product->id}", $this->save($product, '36.000'));

        // Assert
        $response->assertOk();
        $this->assertSame(1, InstantPriceRevision::query()->count());
    }

    public function test_switching_a_product_off_announces_a_catalogue_change(): void
    {
        // Arrange
        Event::fake([CatalogueChanged::class]);
        [$product] = $this->shippingBags();
        $admin = $this->admin();

        // Act
        $response = $this->withHeaders($this->headersFor($admin))
            ->patchJson("/api/v1/products/{$product->id}/activation", ['is_active' => false]);

        // Assert
        $response->assertOk();
        Event::assertDispatched(CatalogueChanged::class, fn (CatalogueChanged $event) => $event->actorId === $admin->id);
    }

    public function test_the_listeners_are_wired(): void
    {
        // Act & Assert
        Event::fake();
        Event::assertListening(CatalogueChanged::class, RecordInstantPricesWhenCatalogueChanges::class);
        Event::assertListening(InstantPricesChanged::class, NotifyWhenInstantPricesChange::class);
    }
}
