<?php

declare(strict_types=1);

namespace Tests\Feature\Orders;

use App\Domain\Carrier\Models\NawrisParcel;
use App\Domain\Carrier\Models\NawrisParcelOrder;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderStatusTransition;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Http;
use Illuminate\Testing\TestResponse;
use Spatie\Permission\Models\Permission;
use Tests\TestCase;

/**
 * Undoing «جاري التوصيل» takes the Nawris parcel off the road too — decision ٩ as revised on
 * 2026-12-06, Docs/orders/ORDER-STATUS-UNDO.md.
 *
 * > **The order goes back first and the parcel goes after it. A carrier that refuses does not
 * > undo the undo; it is told to the person instead.**
 *
 * Arrange - Act - Assert throughout.
 */
class OrderStatusUndoNawrisParcelTest extends TestCase
{
    use RefreshDatabase;

    /** @var array<string, string> */
    private array $headers;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }

        config()->set('services.nawris.authentication_key', 'key');
        config()->set('services.nawris.main_client_code', 'client');
        config()->set('services.nawris.base_url', 'https://carrier.test/external-api/');
        config()->set('services.nawris.log_channel', 'null');

        $user = User::factory()->create();
        $user->givePermissionTo([PermissionName::ViewOrders->value, PermissionName::UndoOrderStatus->value]);
        $this->headers = ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /**
     * An order out for delivery in its own open parcel.
     *
     * @param  array<string, mixed>  $parcel
     * @return array{Order, NawrisParcel}
     */
    private function onTheRoad(array $parcel = []): array
    {
        $order = Order::factory()->create(['status' => OrderStatus::OutForDelivery]);
        OrderItem::factory()->for($order)->create();
        OrderStatusTransition::factory()->create([
            'order_id' => $order->id, 'from_status' => OrderStatus::Ready, 'to_status' => OrderStatus::OutForDelivery,
        ]);

        $lodged = NawrisParcel::factory()->create(['code' => '4988883'] + $parcel);
        $this->lodge($lodged, $order);

        return [$order, $lodged];
    }

    private function lodge(NawrisParcel $parcel, Order $order): void
    {
        NawrisParcelOrder::factory()->create(['nawris_parcel_id' => $parcel->id, 'order_id' => $order->id]);
    }

    private function undo(Order $order): TestResponse
    {
        return $this->withHeaders($this->headers)->postJson("/api/v1/orders/{$order->id}/undo-status", [
            'reason' => 'خطأ في الإرسال',
            'from_status' => OrderStatus::OutForDelivery->value,
            'answers' => [],
        ]);
    }

    public function test_the_preview_says_the_parcel_will_be_deleted_and_what_a_refusal_means(): void
    {
        // Arrange
        Http::fake();
        [$order] = $this->onTheRoad();

        // Act
        $response = $this->withHeaders($this->headers)->getJson("/api/v1/orders/{$order->id}/undo-status");

        // Assert — no longer refused; named, and nothing sent while only looking.
        $response->assertOk()
            ->assertJsonPath('data.refusal', null)
            ->assertJsonPath('data.effects.0', 'تُحذف شحنة النورس 4988883 لديهم تلقائياً.');
        $this->assertStringContainsString('تبقى الشحنة لديهم', $response->json('data.warnings.0'));
        Http::assertNothingSent();
    }

    public function test_undoing_deletes_the_parcel_at_nawris_and_closes_ours(): void
    {
        // Arrange
        Http::fake(['*' => Http::response(['success' => 1, 'result' => []], 200)]);
        [$order, $parcel] = $this->onTheRoad();

        // Act
        $response = $this->undo($order);

        // Assert
        $response->assertOk()
            ->assertJsonPath('data.status', OrderStatus::Ready->value)
            ->assertJsonPath('meta.parcel_left_at_carrier', false);
        $this->assertStringContainsString('وحُذفت شحنة النورس 4988883 لديهم', $response->json('message'));
        $this->assertNotNull($parcel->fresh()->closed_at);
        Http::assertSent(fn ($request) => str_contains($request->url(), 'delete-order'));
    }

    public function test_a_parcel_nawris_already_deleted_is_only_unlinked_here(): void
    {
        // Arrange — deleted in their portal: code 9, «محذوفة», and still open on our side.
        Http::fake();
        [$order, $parcel] = $this->onTheRoad(['remote_status_code' => 9, 'remote_status_text' => 'محذوفة']);

        // Act
        $preview = $this->withHeaders($this->headers)->getJson("/api/v1/orders/{$order->id}/undo-status");
        $response = $this->undo($order);

        // Assert — no warning to give, and no call that could only fail.
        $preview->assertJsonPath('data.effects.0', 'شحنة النورس 4988883 محذوفة لديهم أصلاً — يُفكّ ربطها بالطلبية هنا.')
            ->assertJsonPath('data.warnings', []);
        $response->assertOk()->assertJsonPath('data.status', OrderStatus::Ready->value);
        $this->assertStringContainsString('فُكّ ربط شحنة النورس 4988883', $response->json('message'));
        $this->assertNotNull($parcel->fresh()->closed_at);
        $this->assertSame(0, NawrisParcelOrder::query()->where('nawris_parcel_id', $parcel->id)->count());
        Http::assertNothingSent();
    }

    public function test_a_refusal_from_nawris_still_undoes_and_says_the_parcel_is_still_there(): void
    {
        // Arrange — the courier already has it, so they will not delete it.
        Http::fake(['*' => Http::response(['success' => 0, 'message' => 'الشحنة مع المندوب'], 200)]);
        [$order, $parcel] = $this->onTheRoad();

        // Act
        $response = $this->undo($order);

        // Assert — back all the same; the parcel stays open so the order screen offers it.
        $response->assertOk()
            ->assertJsonPath('data.status', OrderStatus::Ready->value)
            ->assertJsonPath('meta.parcel_left_at_carrier', true);
        $this->assertStringContainsString('تعذّر حذف شحنة النورس 4988883', $response->json('message'));
        $this->assertStringContainsString('الشحنة مع المندوب', $response->json('message'));
        $this->assertNull($parcel->fresh()->closed_at);
        $this->assertSame(OrderStatus::Ready, $order->refresh()->status);
    }

    public function test_a_carrier_that_does_not_answer_still_undoes(): void
    {
        // Arrange
        Http::fake(fn () => throw new ConnectionException('timed out'));
        [$order, $parcel] = $this->onTheRoad();

        // Act
        $response = $this->undo($order);

        // Assert
        $response->assertOk()->assertJsonPath('data.status', OrderStatus::Ready->value);
        $this->assertStringContainsString('لم يردّ النورس', $response->json('message'));
        $this->assertNull($parcel->fresh()->closed_at);
    }

    public function test_a_parcel_shared_with_another_order_is_refused_and_nothing_is_sent(): void
    {
        // Arrange — deleting it would pull #other off the road too.
        Http::fake();
        [$order, $parcel] = $this->onTheRoad();
        $other = Order::factory()->create(['status' => OrderStatus::OutForDelivery]);
        $this->lodge($parcel, $other);

        // Act
        $response = $this->undo($order);

        // Assert
        $response->assertUnprocessable();
        $this->assertStringContainsString("#{$other->id}", (string) $response->json('message'));
        $this->assertSame(OrderStatus::OutForDelivery, $order->refresh()->status);
        $this->assertNull($parcel->fresh()->closed_at);
        Http::assertNothingSent();
    }
}
