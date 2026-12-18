<?php

declare(strict_types=1);

namespace Tests\Feature\PrintSchedule;

use App\Domain\Catalog\Enums\PricingUnit;
use App\Domain\Catalog\Models\Product;
use App\Domain\Catalog\Models\ProductCategory;
use App\Domain\Identity\Enums\PermissionName;
use App\Domain\Identity\Models\User;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\PrintSchedule\Models\PrintSchedule;
use App\Domain\PrintSchedule\Models\PrintScheduleEntry;
use Spatie\Permission\Models\Permission;

/**
 * Shared arrangement for the print schedule read tests.
 */
trait PrintScheduleTestHelpers
{
    protected function seedPermissions(): void
    {
        foreach (PermissionName::cases() as $permission) {
            Permission::findOrCreate($permission->value, 'web');
        }
    }

    /**
     * @param  list<PermissionName>  $permissions
     * @return array<string, string>
     */
    protected function as(array $permissions): array
    {
        $user = User::factory()->create();
        $user->givePermissionTo(array_map(fn (PermissionName $p) => $p->value, $permissions));

        return ['Authorization' => 'Bearer '.$user->createToken('test')->plainTextToken];
    }

    /**
     * An order in [$status] with one line per [$lines] item: [quantity, 'piece'|'kilogram', printed?].
     *
     * @param  list<array{0: string, 1?: string, 2?: bool}>  $lines
     */
    protected function orderWith(OrderStatus $status, array $lines = []): Order
    {
        $order = Order::factory()->status($status)->create();

        foreach ($lines as $line) {
            $this->lineOn($order, $line[0], $line[1] ?? 'piece', $line[2] ?? true);
        }

        return $order;
    }

    protected function lineOn(Order $order, string $quantity, string $unit = 'piece', bool $printed = true, array $extra = []): OrderItem
    {
        $category = $printed
            ? ProductCategory::factory()->create()
            : ProductCategory::factory()->skipsProduction()->create();
        $product = Product::factory()->create(['product_category_id' => $category->id]);

        return OrderItem::factory()->create([
            'order_id' => $order->id,
            'product_id' => $product->id,
            'quantity' => $quantity,
            'pricing_unit' => $unit === 'kilogram' ? PricingUnit::Kilogram : PricingUnit::Piece,
        ] + $extra);
    }

    protected function entryFor(PrintSchedule $schedule, Order $order, int $position): PrintScheduleEntry
    {
        return PrintScheduleEntry::factory()->create([
            'print_schedule_id' => $schedule->id,
            'order_id' => $order->id,
            'position' => $position,
        ]);
    }
}
