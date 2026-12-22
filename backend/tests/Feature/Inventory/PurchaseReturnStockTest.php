<?php

declare(strict_types=1);

namespace Tests\Feature\Inventory;

use App\Domain\Identity\Models\User;
use App\Domain\Inventory\DTOs\StockMovementData;
use App\Domain\Inventory\Enums\MovementType;
use App\Domain\Inventory\Exceptions\NotEnoughOnArrivalLayers;
use App\Domain\Inventory\InventoryService;
use App\Domain\Inventory\Models\StockBatch;
use App\Domain\Inventory\Models\StockBatchConsumption;
use App\Domain\Inventory\Models\StockItem;
use App\Domain\Inventory\Models\StockMovement;
use App\Domain\Inventory\Models\Warehouse;
use App\Domain\Inventory\Models\WarehouseStock;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * A purchase return draws N units from the cost layers of the arrival it names — never FIFO —
 * and reversing it puts the same layers back.
 *
 * Arrange - Act - Assert throughout.
 */
class PurchaseReturnStockTest extends TestCase
{
    use RefreshDatabase;

    private User $user;

    private InventoryService $inventory;

    protected function setUp(): void
    {
        parent::setUp();

        $this->user = User::factory()->create();
        $this->inventory = app(InventoryService::class);
    }

    private function arrive(Warehouse $warehouse, StockItem $item, string $quantity, string $unitCost): StockMovement
    {
        return $this->inventory->recordMovement(StockMovementData::arrival([
            'stock_item_id' => $item->id,
            'to_warehouse_id' => $warehouse->id,
            'quantity' => $quantity,
            'unit_cost' => $unitCost,
        ], (int) $this->user->id));
    }

    private function giveBack(Warehouse $warehouse, StockItem $item, string $quantity, StockMovement $arrival): StockMovement
    {
        return $this->inventory->recordMovement(StockMovementData::purchaseReturn(
            $item->id, $warehouse->id, $quantity, $arrival->id, 1, (int) $this->user->id,
        ));
    }

    private function layerOf(StockMovement $arrival, Warehouse $warehouse): StockBatch
    {
        return StockBatch::query()
            ->where('stock_movement_id', $arrival->id)
            ->where('warehouse_id', $warehouse->id)
            ->firstOrFail();
    }

    private function balanceOf(Warehouse $warehouse, StockItem $item): string
    {
        return (string) (WarehouseStock::query()
            ->where('warehouse_id', $warehouse->id)
            ->where('stock_item_id', $item->id)
            ->first()?->quantity ?? '0.000');
    }

    private function assertLayersReconcile(): void
    {
        $remaining = (string) StockBatch::query()->sum('quantity_remaining');
        $received = (string) StockBatch::query()->sum('quantity_received');
        // Live consumption only: a draw whose movement has been reversed was credited back.
        $consumed = (string) StockBatchConsumption::query()
            ->whereNotIn('stock_movement_id', StockMovement::query()->whereNotNull('reverses_movement_id')->select('reverses_movement_id'))
            ->sum('quantity');

        $this->assertSame(0, bccomp($remaining, bcsub($received, $consumed, 3), 3));
    }

    public function test_a_return_draws_only_the_named_arrival_layers(): void
    {
        // Arrange
        $warehouse = Warehouse::factory()->create();
        $item = StockItem::factory()->create();
        $older = $this->arrive($warehouse, $item, '50', '5');
        $newer = $this->arrive($warehouse, $item, '50', '13');

        // Act
        $return = $this->giveBack($warehouse, $item, '4', $newer);

        // Assert
        $this->assertSame('46.000', (string) $this->layerOf($newer, $warehouse)->quantity_remaining);
        $this->assertSame('50.000', (string) $this->layerOf($older, $warehouse)->quantity_remaining);
        $this->assertSame('96.000', $this->balanceOf($warehouse, $item));

        $consumption = StockBatchConsumption::query()->where('stock_movement_id', $return->id)->sole();
        $this->assertSame('52.00', (string) $consumption->total_cost);
        $this->assertSame(MovementType::PurchaseReturn, $return->movement_type);
        $this->assertNull($return->reverses_movement_id);
        $this->assertLayersReconcile();
    }

    public function test_a_return_may_draw_a_layer_already_used_by_an_order(): void
    {
        // Arrange
        $warehouse = Warehouse::factory()->create();
        $item = StockItem::factory()->create();
        $arrival = $this->arrive($warehouse, $item, '100', '5');
        $this->inventory->recordMovement(StockMovementData::fulfillment([
            'stock_item_id' => $item->id,
            'from_warehouse_id' => $warehouse->id,
            'quantity' => '30',
        ], (int) $this->user->id));

        // Act
        $this->giveBack($warehouse, $item, '70', $arrival);

        // Assert
        $this->assertSame('0.000', (string) $this->layerOf($arrival, $warehouse)->quantity_remaining);
        $this->assertSame('0.000', $this->balanceOf($warehouse, $item));
        $this->assertLayersReconcile();
    }

    public function test_a_return_beyond_the_layers_is_refused(): void
    {
        // Arrange
        $warehouse = Warehouse::factory()->create();
        $item = StockItem::factory()->create();
        $arrival = $this->arrive($warehouse, $item, '10', '5');
        $movements = StockMovement::query()->count();

        // Act
        try {
            $this->giveBack($warehouse, $item, '11', $arrival);
            $this->fail('The return should have been refused.');
        } catch (NotEnoughOnArrivalLayers $e) {
            // Assert
            $this->assertSame(['quantity'], array_keys($e->fieldErrors()));
        }

        $this->assertSame($movements, StockMovement::query()->count());
        $this->assertSame('10.000', (string) $this->layerOf($arrival, $warehouse)->quantity_remaining);
        $this->assertSame('10.000', $this->balanceOf($warehouse, $item));
        $this->assertSame(0, StockBatchConsumption::query()->count());
    }

    public function test_a_return_only_draws_in_its_own_warehouse(): void
    {
        // Arrange
        $a = Warehouse::factory()->create();
        $b = Warehouse::factory()->create();
        $item = StockItem::factory()->create();
        $arrival = $this->arrive($a, $item, '100', '5');
        $this->inventory->recordMovement(StockMovementData::transfer([
            'stock_item_id' => $item->id,
            'from_warehouse_id' => $a->id,
            'to_warehouse_id' => $b->id,
            'quantity' => '40',
        ], (int) $this->user->id));

        // Act + Assert: only 60 are left in A
        try {
            $this->giveBack($a, $item, '70', $arrival);
            $this->fail('The return should have been refused.');
        } catch (NotEnoughOnArrivalLayers) {
            // expected
        }

        $this->giveBack($a, $item, '60', $arrival);

        $this->assertSame('0.000', $this->balanceOf($a, $item));
        $this->assertSame('40.000', $this->balanceOf($b, $item));
        $this->assertSame('40.000', (string) StockBatch::query()->where('warehouse_id', $b->id)->sum('quantity_remaining'));
        $this->assertLayersReconcile();
    }

    public function test_reversing_a_return_credits_the_same_layers(): void
    {
        // Arrange
        $warehouse = Warehouse::factory()->create();
        $item = StockItem::factory()->create();
        $older = $this->arrive($warehouse, $item, '30', '5');
        $arrival = $this->arrive($warehouse, $item, '100', '13');
        $return = $this->giveBack($warehouse, $item, '20', $arrival);
        $this->assertSame('80.000', (string) $this->layerOf($arrival, $warehouse)->quantity_remaining);

        // Act
        $reversal = $this->inventory->recordMovement(StockMovementData::returnReversal(
            $item->id, $warehouse->id, '20', $return->id, 1, (int) $this->user->id,
        ));

        // Assert
        $this->assertSame(MovementType::ReturnReversal, $reversal->movement_type);
        $this->assertSame($return->id, (int) $reversal->reverses_movement_id);
        $this->assertSame('100.000', (string) $this->layerOf($arrival, $warehouse)->quantity_remaining);
        $this->assertSame('30.000', (string) $this->layerOf($older, $warehouse)->quantity_remaining);
        $this->assertSame('130.000', $this->balanceOf($warehouse, $item));
        $this->assertLayersReconcile();
    }
}
