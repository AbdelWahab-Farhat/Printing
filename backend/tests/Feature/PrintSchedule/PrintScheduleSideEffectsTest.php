<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Inventory\Enums\MovementType;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\StockMovement;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderPayment;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

/**
 * The schedule reads orders and never writes them (design section 11): whatever it does, the
 * rest of the database stays exactly as it was.
 */
class PrintScheduleSideEffectsTest extends TestCase
{
    use PrintScheduleTestHelpers, RefreshDatabase;

    private const URL = '/api/v1/print-schedules';

    /** Written by the request machinery itself on every call, not by any schedule action. */
    private const NOT_SCHEDULE_WRITES = [
        'print_schedules',
        'print_schedule_entries',
        'activity_log',
    ];

    protected function setUp(): void
    {
        parent::setUp();

        $this->seedPermissions();
    }

    /** @return array<string, int> */
    private function counts(array $skip): array
    {
        $counts = [];

        foreach (Schema::getTableListing(schema: 'public', schemaQualified: false) as $table) {
            if (! in_array($table, $skip, true)) {
                $counts[$table] = DB::table($table)->count();
            }
        }

        ksort($counts);

        return $counts;
    }

    /** @return array{order: array<string, mixed>, items: list<array<string, mixed>>} */
    private function snapshot(Order $order): array
    {
        return [
            'order' => Order::query()->withTrashed()->findOrFail($order->id)->getAttributes(),
            'items' => $order->items()->orderBy('id')->get()->map->getAttributes()->all(),
        ];
    }

    public function test_no_schedule_action_touches_anything_else(): void
    {
        $headers = $this->as([PermissionName::ManagePrintSchedule]);

        // An order with stock drawn and a deposit recorded, plus a few companions to move around.
        $order = $this->orderWith(OrderStatus::ReadyToPrint, [['10'], ['5', 'kilogram']]);
        $order->forceFill(['stock_deducted_at' => now(), 'paid_amount' => '100.00'])->save();
        OrderPayment::factory()->forOrder($order)->create();
        StockMovement::factory()->create([
            'stock_item_id' => StockItem::factory()->create(['name' => 'side-effects-'.uniqid()])->id,
            'movement_type' => MovementType::OrderFulfillment,
            'reference_id' => $order->id,
        ]);
        $others = collect(range(1, 4))->map(fn () => $this->orderWith(OrderStatus::ReadyToPrint, [['10']]));
        $again = $this->orderWith(OrderStatus::ReadyToPrint, [['10']]);

        $this->travel(2)->hours();

        $skip = self::NOT_SCHEDULE_WRITES;
        // One warm-up read first: the very first bearer request may stamp the token's last use.
        $this->getJson(self::URL.'/active', $headers)->assertOk();
        $before = $this->counts($skip);
        $orderBefore = $this->snapshot($order);

        $id = $this->postJson(self::URL, ['order_ids' => [$order->id, $others[0]->id, $others[1]->id]], $headers)
            ->assertCreated()->json('data.id');
        $this->postJson(self::URL."/{$id}/entries", ['version' => 1, 'order_ids' => [$others[2]->id]], $headers)->assertOk();
        $entries = $this->getJson(self::URL.'/active', $headers)->json('data.entries');
        $this->putJson(self::URL."/{$id}/sequence", ['version' => 2, 'entry_ids' => collect($entries)->pluck('id')->reverse()->values()->all()], $headers)->assertOk();
        $this->deleteJson(self::URL."/{$id}/entries/{$entries[3]['id']}?version=3", [], $headers)->assertOk();
        $this->postJson(self::URL."/{$id}/entries", ['version' => 4, 'order_ids' => [$entries[3]['order_id']]], $headers)->assertOk();
        $new = $this->postJson(self::URL."/{$id}/roll-over", ['version' => 5, 'order_ids' => [$again->id]], $headers)
            ->assertCreated()->json('data.id');
        $this->postJson(self::URL."/{$new}/close", ['version' => 1], $headers)->assertOk();

        $this->assertSame($before, $this->counts($skip));
        $this->assertSame($orderBefore, $this->snapshot($order));
    }
}
