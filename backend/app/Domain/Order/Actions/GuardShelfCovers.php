<?php

declare(strict_types=1);

namespace App\Domain\Order\Actions;

use App\Domain\Inventory\InventoryService;
use App\Domain\Order\DTOs\StockShortfall;
use App\Domain\Order\Exceptions\OrderStockShortfall;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;

/**
 * Weighs a plan of redraws against the order's warehouse before anything moves.
 *
 * Per shelf, like {@see DeductOrderStock}: two lines on one pile add up. What the plan puts back
 * counts as available, because it is put back first. {@see RedrawOrderLineStock}'s own movement
 * is still the real guard, under its lock; this one refuses a shortfall by name before the first
 * movement is written.
 *
 * Shared by the two doors that redraw a drawn order's lines — {@see SyncOrderItems} and
 * {@see ManageOrderLines} — so both refuse the same plan with the same sentence.
 */
final class GuardShelfCovers
{
    public function __construct(private readonly InventoryService $inventory) {}

    /**
     * @param  list<array{item: OrderItem, figure: string, field?: string}>  $plan  what each line
     *                                                                              should now
     *                                                                              draw; `field`
     *                                                                              names the box
     *                                                                              that asked for
     *                                                                              it
     * @param  string  $field  where the refusal is reported when no step on the short shelf names
     *                         its own box
     *
     * @throws OrderStockShortfall
     */
    public function __invoke(Order $order, array $plan, string $field): void
    {
        $refusal = $this->refusal($order, $plan, $field);

        if ($refusal !== null) {
            throw $refusal;
        }
    }

    /**
     * The same judgement, returned rather than thrown — for a preview that reports a refusal as
     * a sentence (`PlanStatusUndo`) instead of stopping on it.
     *
     * @param  list<array{item: OrderItem, figure: string, field?: string}>  $plan
     */
    public function refusal(Order $order, array $plan, string $field): ?OrderStockShortfall
    {
        $shelves = [];
        $returned = [];
        $required = [];
        $askedBy = [];

        foreach ($plan as $step) {
            $shelf = $this->inventory->stockItemFor($step['item']->variant);
            $key = (int) $shelf->getKey();

            $shelves[$key] = $shelf;
            $returned[$key] = bcadd($returned[$key] ?? '0', $step['item']->drawnStockQuantity(), 3);
            $required[$key] = bcadd($required[$key] ?? '0', $step['figure'], 3);

            // The first box on this shelf that asks for more than its line holds is the one the
            // refusal is drawn under.
            $grows = bccomp($step['figure'], $step['item']->drawnStockQuantity(), 3) > 0;

            if ($grows && isset($step['field']) && ! isset($askedBy[$key])) {
                $askedBy[$key] = $step['field'];
            }
        }

        $balances = $this->inventory->balancesFor((int) $order->fulfillment_warehouse_id, array_keys($shelves));

        $shortfalls = [];
        $reportedUnder = null;

        foreach ($shelves as $key => $shelf) {
            $available = bcadd($balances[$key] ?? '0', $returned[$key], 3);

            if (bccomp($available, $required[$key], 3) >= 0) {
                continue;
            }

            $shortfalls[] = new StockShortfall(
                name: $shelf->displayName(),
                available: $available,
                required: $required[$key],
            );

            $reportedUnder ??= $askedBy[$key] ?? null;
        }

        return $shortfalls === []
            ? null
            : OrderStockShortfall::make($shortfalls, $reportedUnder ?? $field);
    }
}
