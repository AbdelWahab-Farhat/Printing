<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Carrier\Models\NawrisParcel;
use App\Domain\Carrier\Models\NawrisParcelOrder;
use App\Domain\Catalog\Enums\PricingMode;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductPriceTier;
use App\Domain\Catalog\Models\ProductVariant;
use App\Domain\Customer\Models\Customer;
use App\Domain\Delivery\Enums\FulfilmentType;
use App\Domain\Delivery\Models\City;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\DeliveryPayer;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderBundle;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Spatie\Activitylog\Models\Activity;
use Spatie\Permission\Models\Permission;
use Tests\Support\GivesPrintableArtwork;
use Tests\TestCase;

/**
 * Every order of a bundle keeps the same delivery details (ORDER-BUNDLES-DESIGN.md §11).
 *
 * Arrange - Act - Assert throughout.
 */
class OrderBundleDeliverySyncTest extends TestCase
{
    use GivesPrintableArtwork;
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }

        Http::fake();
    }

    /**
     * @param  list<PermissionName>  $extra
     * @return array<string, string>
     */
    private function clerk(array $extra = [PermissionName::ResendOrders]): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo([
            PermissionName::ViewOrders->value,
            PermissionName::ManageOrders->value,
            ...array_map(fn (PermissionName $permission): string => $permission->value, $extra),
        ]);

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    private function bundle(): OrderBundle
    {
        return OrderBundle::factory()->create(['customer_id' => Customer::factory()]);
    }

    /**
     * @param  array<string, mixed>  $attributes
     */
    private function orderIn(?OrderBundle $bundle, OrderStatus $status = OrderStatus::New, array $attributes = [], bool $pickup = false, ?City $city = null): Order
    {
        $factory = $pickup ? Order::factory()->officePickup() : Order::factory();

        $order = $factory->status($status)->create([
            'customer_id' => $bundle?->customer_id ?? Customer::factory(),
            'recipient_name' => 'سالم',
            'recipient_phone' => '0911111111',
            'address_details' => 'شارع الجمهورية',
            'delivery_paid_by' => DeliveryPayer::Recipient,
            ...($city === null ? [] : ['city_id' => $city->getKey(), 'city_name' => $city->name]),
            ...$attributes,
        ]);

        if ($bundle !== null) {
            $order->forceFill(['order_bundle_id' => $bundle->getKey()])->save();
        }

        return $order->refresh();
    }

    /**
     * @param  array<string, mixed>  $changes
     * @return array<string, mixed>
     */
    private function edit(Order $order, array $changes): array
    {
        return [
            'city_id' => $order->city_id,
            'region_id' => $order->region_id,
            'recipient_name' => $order->recipient_name,
            'recipient_phone' => $order->recipient_phone,
            'address_details' => $order->address_details,
            ...$changes,
        ];
    }

    private function inOpenParcel(Order $order): void
    {
        $parcel = NawrisParcel::factory()->create(['closed_at' => null]);
        NawrisParcelOrder::factory()->create(['nawris_parcel_id' => $parcel->getKey(), 'order_id' => $order->getKey()]);
    }

    // ── an edit ─────────────────────────────────────────────────────────────────────────

    public function test_an_address_edit_is_copied_to_the_other_orders(): void
    {
        // Arrange
        $city = City::factory()->create();
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle, city: $city);
        $other = $this->orderIn($bundle, OrderStatus::Printing, city: $city);
        $newCity = City::factory()->create(['name' => 'مصراتة']);

        // Act
        $response = $this->withHeaders($this->clerk())->putJson("/api/v1/orders/{$edited->id}", $this->edit($edited, [
            'city_id' => $newCity->id,
            'address_details' => 'قرب الميناء',
            'recipient_name' => 'خالد',
            'recipient_phone' => '0922222222',
        ]));

        // Assert
        $response->assertOk()
            ->assertJsonPath('meta.bundle_sync.bundle_code', $bundle->code)
            ->assertJsonPath('meta.bundle_sync.updated', [$other->code])
            ->assertJsonPath('meta.bundle_sync.skipped', []);

        $other->refresh();
        $this->assertSame($newCity->id, $other->city_id);
        $this->assertSame('مصراتة', $other->city_name);
        $this->assertSame('قرب الميناء', $other->address_details);
        $this->assertSame('خالد', $other->recipient_name);
        $this->assertSame('0922222222', $other->recipient_phone);
    }

    public function test_only_the_fields_the_edit_moved_are_copied(): void
    {
        // Arrange — the other order has its own street; the edit changes only the name.
        $city = City::factory()->create();
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle, city: $city);
        $other = $this->orderIn($bundle, city: $city, attributes: ['address_details' => 'شارع آخر']);

        // Act
        $this->withHeaders($this->clerk())
            ->putJson("/api/v1/orders/{$edited->id}", $this->edit($edited, ['recipient_name' => 'خالد']))
            ->assertOk();

        // Assert
        $other->refresh();
        $this->assertSame('خالد', $other->recipient_name);
        $this->assertSame('شارع آخر', $other->address_details);
    }

    public function test_an_edit_that_moves_no_delivery_detail_reports_nothing(): void
    {
        // Arrange
        $city = City::factory()->create();
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle, city: $city);
        $this->orderIn($bundle, city: $city);

        // Act
        $response = $this->withHeaders($this->clerk())
            ->putJson("/api/v1/orders/{$edited->id}", $this->edit($edited, ['notes' => 'ملاحظة']));

        // Assert
        $response->assertOk()->assertJsonMissingPath('meta');
    }

    public function test_an_order_in_no_bundle_is_edited_as_before(): void
    {
        // Arrange
        $order = $this->orderIn(null);
        $stranger = $this->orderIn(null, city: City::find($order->city_id));

        // Act
        $response = $this->withHeaders($this->clerk())
            ->putJson("/api/v1/orders/{$order->id}", $this->edit($order, ['recipient_name' => 'خالد']));

        // Assert
        $response->assertOk()->assertJsonMissingPath('meta');
        $this->assertSame('سالم', $stranger->fresh()->recipient_name);
    }

    public function test_an_order_out_for_delivery_keeps_its_address_and_phone_and_is_named(): void
    {
        // Arrange
        $city = City::factory()->create();
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle, city: $city);
        $out = $this->orderIn($bundle, OrderStatus::OutForDelivery, city: $city);
        $newCity = City::factory()->create();

        // Act
        $response = $this->withHeaders($this->clerk())->putJson("/api/v1/orders/{$edited->id}", $this->edit($edited, [
            'city_id' => $newCity->id,
            'recipient_phone' => '0922222222',
            'recipient_name' => 'خالد',
        ]));

        // Assert — the name still follows; the frozen address and phone do not.
        $response->assertOk()
            ->assertJsonPath('meta.bundle_sync.updated', [$out->code])
            ->assertJsonPath('meta.bundle_sync.skipped.0.code', $out->code);

        $out->refresh();
        $this->assertSame($city->id, $out->city_id);
        $this->assertSame('0911111111', $out->recipient_phone);
        $this->assertSame('خالد', $out->recipient_name);
        $this->assertSame($newCity->id, $edited->fresh()->city_id);
    }

    public function test_a_closed_order_keeps_everything_and_is_named(): void
    {
        // Arrange
        $city = City::factory()->create();
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle, city: $city);
        $delivered = $this->orderIn($bundle, OrderStatus::Delivered, city: $city);

        // Act
        $response = $this->withHeaders($this->clerk())
            ->putJson("/api/v1/orders/{$edited->id}", $this->edit($edited, ['recipient_name' => 'خالد']));

        // Assert
        $response->assertOk()
            ->assertJsonPath('meta.bundle_sync.updated', [])
            ->assertJsonPath('meta.bundle_sync.skipped.0.code', $delivered->code);
        $this->assertSame('سالم', $delivered->fresh()->recipient_name);
    }

    public function test_the_copies_are_in_the_audit_trail_of_each_order(): void
    {
        // Arrange
        $city = City::factory()->create();
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle, city: $city);
        $other = $this->orderIn($bundle, city: $city);

        // Act
        $this->withHeaders($this->clerk())
            ->putJson("/api/v1/orders/{$edited->id}", $this->edit($edited, ['recipient_name' => 'خالد']))
            ->assertOk();

        // Assert
        $this->assertTrue(
            $other->activities()->get()->contains(
                fn (Activity $row): bool => ($row->attribute_changes?->get('attributes')['recipient_name'] ?? null) === 'خالد',
            ),
        );
    }

    // ── office pickup to delivery ───────────────────────────────────────────────────────

    public function test_moving_another_order_to_resend_needs_the_yes(): void
    {
        // Arrange — both at the counter; the edit gives a delivery city.
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle, OrderStatus::Printing, pickup: true);
        $atCounter = $this->orderIn($bundle, OrderStatus::OfficePickup, pickup: true, city: City::find($edited->city_id));
        $deliveryCity = City::factory()->create();

        // Act
        $response = $this->withHeaders($this->clerk())
            ->putJson("/api/v1/orders/{$edited->id}", $this->edit($edited, ['city_id' => $deliveryCity->id]));

        // Assert — refused whole, naming the order that would move.
        $response->assertStatus(422)
            ->assertJsonPath('data.reason', 'bundle_resend_needs_confirmation')
            ->assertJsonPath('data.orders.0.code', $atCounter->code);

        $this->assertSame($edited->city_id, $edited->fresh()->city_id);
        $this->assertSame(OrderStatus::OfficePickup, $atCounter->fresh()->status);
    }

    public function test_with_the_yes_the_order_at_the_counter_moves_to_resend(): void
    {
        // Arrange
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle, OrderStatus::Printing, pickup: true);
        $atCounter = $this->orderIn($bundle, OrderStatus::OfficePickup, pickup: true, city: City::find($edited->city_id));
        $deliveryCity = City::factory()->create();

        // Act
        $response = $this->withHeaders($this->clerk())->putJson("/api/v1/orders/{$edited->id}", $this->edit($edited, [
            'city_id' => $deliveryCity->id,
            'confirm_bundle_resend' => true,
        ]));

        // Assert
        $response->assertOk()->assertJsonPath('meta.bundle_sync.updated', [$atCounter->code]);

        $atCounter->refresh();
        $this->assertSame(OrderStatus::Resend, $atCounter->status);
        $this->assertSame($deliveryCity->id, $atCounter->city_id);
        $this->assertSame(FulfilmentType::Delivery, $atCounter->fulfilment_type);
    }

    public function test_without_the_resend_permission_the_order_at_the_counter_is_skipped(): void
    {
        // Arrange — no resend grant: nothing to confirm, the order keeps its pickup.
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle, OrderStatus::Printing, pickup: true);
        $atCounter = $this->orderIn($bundle, OrderStatus::OfficePickup, pickup: true, city: City::find($edited->city_id));
        $deliveryCity = City::factory()->create();

        // Act
        $response = $this->withHeaders($this->clerk(extra: []))
            ->putJson("/api/v1/orders/{$edited->id}", $this->edit($edited, ['city_id' => $deliveryCity->id]));

        // Assert
        $response->assertOk()->assertJsonPath('meta.bundle_sync.skipped.0.code', $atCounter->code);
        $this->assertSame(OrderStatus::OfficePickup, $atCounter->fresh()->status);
        $this->assertSame($deliveryCity->id, $edited->fresh()->city_id);
    }

    public function test_an_order_alone_at_the_counter_moves_without_a_question(): void
    {
        // Arrange — the only order that moves is the edited one: today's behaviour.
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle, OrderStatus::OfficePickup, pickup: true);
        $this->orderIn($bundle, OrderStatus::Printing, pickup: true, city: City::find($edited->city_id));
        $deliveryCity = City::factory()->create();

        // Act
        $response = $this->withHeaders($this->clerk())
            ->putJson("/api/v1/orders/{$edited->id}", $this->edit($edited, ['city_id' => $deliveryCity->id]));

        // Assert
        $response->assertOk()->assertJsonPath('data.status', 'resend');
    }

    // ── the delivery payer ──────────────────────────────────────────────────────────────

    public function test_the_delivery_payer_follows_across_the_bundle(): void
    {
        // Arrange
        $bundle = $this->bundle();
        $edited = $this->orderIn($bundle);
        $other = $this->orderIn($bundle);
        $parcelled = $this->orderIn($bundle, OrderStatus::Ready);
        $this->inOpenParcel($parcelled);

        // Act
        $response = $this->withHeaders($this->clerk())
            ->patchJson("/api/v1/orders/{$edited->id}/delivery-payer", ['delivery_paid_by' => DeliveryPayer::Us->value]);

        // Assert — the parcelled order keeps its payer: its parcel changes as one.
        $response->assertOk()
            ->assertJsonPath('meta.bundle_sync.updated', [$other->code])
            ->assertJsonPath('meta.bundle_sync.skipped.0.code', $parcelled->code);

        $this->assertSame(DeliveryPayer::Us, $other->fresh()->delivery_paid_by);
        $this->assertSame(DeliveryPayer::Recipient, $parcelled->fresh()->delivery_paid_by);
    }

    // ── joining ─────────────────────────────────────────────────────────────────────────

    public function test_an_attached_order_takes_the_bundles_details(): void
    {
        // Arrange
        $bundle = $this->bundle();
        $first = $this->orderIn($bundle, attributes: ['recipient_name' => 'خالد', 'delivery_paid_by' => DeliveryPayer::Us]);
        $joining = $this->orderIn(null, attributes: ['customer_id' => $bundle->customer_id]);

        // Act
        $this->withHeaders($this->clerk())
            ->postJson("/api/v1/order-bundles/{$bundle->id}/attach", ['order_ids' => [$joining->id]])
            ->assertOk();

        // Assert
        $joining->refresh();
        $this->assertSame($bundle->id, $joining->order_bundle_id);
        $this->assertSame($first->city_id, $joining->city_id);
        $this->assertSame('خالد', $joining->recipient_name);
        $this->assertSame(DeliveryPayer::Us, $joining->delivery_paid_by);
    }

    public function test_an_order_that_cannot_take_the_address_is_not_attached(): void
    {
        // Arrange — out for delivery with its own courier, so its city is frozen.
        $bundle = $this->bundle();
        $this->orderIn($bundle);
        $joining = $this->orderIn(null, OrderStatus::OutForDelivery, attributes: ['customer_id' => $bundle->customer_id]);

        // Act
        $response = $this->withHeaders($this->clerk())
            ->postJson("/api/v1/order-bundles/{$bundle->id}/attach", ['order_ids' => [$joining->id]]);

        // Assert
        $response->assertStatus(422)->assertJsonValidationErrors('order_ids', 'errors');
        $this->assertNull($joining->fresh()->order_bundle_id);
    }

    public function test_an_attached_order_at_the_counter_needs_the_yes(): void
    {
        // Arrange
        $bundle = $this->bundle();
        $this->orderIn($bundle);
        $joining = $this->orderIn(null, OrderStatus::OfficePickup, pickup: true, attributes: ['customer_id' => $bundle->customer_id]);

        // Act
        $refused = $this->withHeaders($this->clerk())
            ->postJson("/api/v1/order-bundles/{$bundle->id}/attach", ['order_ids' => [$joining->id]]);
        $confirmed = $this->withHeaders($this->clerk())
            ->postJson("/api/v1/order-bundles/{$bundle->id}/attach", ['order_ids' => [$joining->id], 'confirm_bundle_resend' => true]);

        // Assert
        $refused->assertStatus(422)->assertJsonPath('data.reason', 'bundle_resend_needs_confirmation');
        $confirmed->assertOk();
        $this->assertSame(OrderStatus::Resend, $joining->fresh()->status);
    }

    public function test_a_new_order_in_a_bundle_takes_the_bundles_details(): void
    {
        // Arrange — the request names another city and recipient; the bundle's win.
        $bundle = $this->bundle();
        $first = $this->orderIn($bundle, attributes: ['recipient_name' => 'خالد']);
        $variant = $this->variant();

        // Act
        $response = $this->withHeaders($this->clerk())->postJson("/api/v1/order-bundles/{$bundle->id}/orders", [
            'city_id' => City::factory()->create()->id,
            'recipient_name' => 'غريب',
            'orders' => [[
                'items' => [[
                    'product_id' => $variant->product_id,
                    'product_variant_id' => $variant->getKey(),
                    'quantity' => '10',
                ]],
                'design_ids' => [$this->printableDesignId((int) $bundle->customer_id)],
            ]],
        ]);

        // Assert
        $response->assertCreated();
        $created = Order::query()->whereKeyNot($first->id)->where('order_bundle_id', $bundle->id)->sole();
        $this->assertSame($first->city_id, $created->city_id);
        $this->assertSame('خالد', $created->recipient_name);
    }

    private function variant(): ProductVariant
    {
        $product = Product::factory()->create(['pricing_mode' => PricingMode::Tiered, 'min_order_quantity' => '10']);
        $variant = ProductVariant::factory()->create(['product_id' => $product->getKey(), 'label' => '25*35']);
        ProductPriceTier::factory()->create([
            'product_variant_id' => $variant->getKey(),
            'min_quantity' => '10',
            'unit_price' => '1.100',
        ]);

        return $variant;
    }
}
