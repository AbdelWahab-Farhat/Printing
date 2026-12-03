<?php

declare(strict_types=1);

namespace App\Domain\Reporting\Queries;

use App\Domain\Order\Actions\RecalculateOrderTotals;
use App\Domain\Order\Enums\DesignSource;
use App\Domain\Order\Enums\ManufacturingCostType;
use App\Domain\Order\Enums\OrderPaymentType;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Models\OrderPayment;
use App\Domain\Order\Models\ProductionCostEntry;
use App\Domain\Order\Support\Money;
use App\Domain\Reporting\Support\Percent;
use App\Domain\Treasury\TreasuryService;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;

/**
 * [Gross sales (product + service + additional charge)] − [Discounts] = Net revenue,
 * − [Total COGS (material + manufacturing)] − [Delivery on us] = Gross Profit, over a date range —
 * plus cash actually collected in the same window, reported alongside rather than netted against
 * COGS.
 *
 * **Reads across `Order` directly rather than through `OrderService`** — a deliberate, documented
 * exception to RULES.md §3. This context's entire purpose is cross-cutting read aggregation over
 * figures three other contexts already compute and cache; routing each number through a service
 * method would not reduce coupling, only relocate it. What this query must **not** do is
 * re-derive any of those figures itself: every SUM below is over an already-cached column
 * (`items_total`, `design_fee`, `total_cogs`, `order_items.material_cost_actual`/`labor_cost`/
 * `overhead_cost`, `order_payments.amount`), never a re-computation of a money rule that already
 * has one home.
 *
 * **Materials are costed at `material_cost_actual`.** A printed line that bought its plain bags
 * off an investor at سعر السادة carries two material figures — what it paid, and what the goods
 * cost the business — and a company-wide statement is only ever the second. See the note beside
 * the breakdown below. The one exception — which orders' `design_fee` actually counts as revenue — is
 * the same `design_source = 'in_house'` condition {@see RecalculateOrderTotals}
 * already states once; restating it here in SQL is the same trade-off
 * `Order\Support\PaymentStatusExpression` already makes for exactly this reason: a report reading
 * across every order cannot afford to load each one into PHP just to ask one boolean question of it.
 *
 * **Revenue is recognised on delivery or settlement, accrual-style — `total_cogs` has no cash-basis
 * counterpart.** Materials were already paid for separately, through purchase orders; gross profit
 * is therefore only ever computed against the accrual figures. `cash_collected` is reported
 * beside it as a reconciliation figure, at the caller's chosen basis (`order_payments.paid_at`),
 * never subtracted from anything — pairing it against COGS would imply a cash-basis margin this
 * model does not have.
 *
 * **Revenue is what the customer owes for the order, `grand_total`, split into its parts.** The
 * additional charge is money the customer pays us, so it is revenue; the discount is money that
 * never comes in, so it comes off. Leaving the discount out, as this statement once did, counted
 * every discount as profit. `delivery_price` stays out because it is not in `grand_total` at all:
 * the courier collects it for himself (see {@see RecalculateOrderTotals}).
 *
 * **The result agrees with the orders' own profits, up to one deliberate difference.** Gross
 * profit here equals the sum of `Order::grossProfit()` over every recognised order (a
 * compensation order's is its cost, negative), plus the internal سعر السادة margin netted out of
 * COGS below. `OrderDealSlices` splits the same `grand_total`, so the investors' shares carry the
 * discount too.
 *
 * **Net profit is gross profit less the period's running costs** from the treasury: the expense
 * categories marked `counts_in_profit`. Courier fees, employee advances, owner drawings and
 * shipping & customs are not marked, because they are already in gross profit, are a loan, take
 * profit out, or are part of the goods' cost. Labour and overhead rates are not set up on the
 * live system (owner, 2026-12-03), so salaries and rent appear only here and are not counted
 * twice; if those rates are ever turned on, salaries and rent would need taking out of this.
 *
 * **The `losses` section is reported, never subtracted** — see the query that builds it. Both
 * kinds of loss are already inside gross profit by construction, so the section names money the
 * shop could otherwise see only as a margin that came out thin. It is the one place `ScrapLoss`
 * has ever appeared on this statement.
 *
 * `design_fee` carries no cost of its own anywhere in this codebase — see BUSINESS-FIELDS-DESIGN
 * and the plan's own note — so service revenue is, by construction, 100% margin here. Not a bug:
 * a deliberate, already-approved simplification.
 */
final class ProfitAndLossSummaryQuery
{
    public function __construct(private readonly TreasuryService $treasury) {}

    /**
     * The period's statement, with the period before it beside it for comparison.
     *
     * `previous` carries the headline figures of {@see ProfitAndLossFilters::previous()};
     * `changes` says how far each moved, as a percentage of the old figure's size, so a loss
     * that shrinks reads as a rise. A change from zero is null: no percentage describes it.
     *
     * @return array<string, mixed>
     */
    public function __invoke(ProfitAndLossFilters $filters): array
    {
        $current = $this->statement($filters);
        $previous = $this->statement($filters->previous());

        return $current + [
            'previous' => [
                'period' => $previous['period'],
                'revenue_total' => $previous['revenue']['total'],
                'cost_total' => $previous['cost_of_goods_sold']['total'],
                'gross_profit' => $previous['gross_profit'],
                'operating_expenses_total' => $previous['operating_expenses']['total'],
                'net_profit' => $previous['net_profit'],
                'orders_recognized' => $previous['orders_recognized'],
            ],
            'changes' => [
                'revenue' => Percent::change($current['revenue']['total'], $previous['revenue']['total']),
                'cost' => Percent::change(
                    $current['cost_of_goods_sold']['total'],
                    $previous['cost_of_goods_sold']['total'],
                ),
                'gross_profit' => Percent::change($current['gross_profit'], $previous['gross_profit']),
                'net_profit' => Percent::change($current['net_profit'], $previous['net_profit']),
            ],
        ];
    }

    /**
     * The orders a period's statement is about: delivered or settled inside it.
     *
     * Public so the discounted-orders list reads exactly the orders behind the discount line.
     *
     * @return Builder<Order>
     */
    public static function recognized(ProfitAndLossFilters $filters): Builder
    {
        return Order::query()
            ->whereIn('status', [OrderStatus::Delivered->value, OrderStatus::Settled->value])
            ->whereBetween(DB::raw('COALESCE(delivered_at, settled_at)'), [$filters->from, $filters->to]);
    }

    /**
     * @return array<string, mixed>
     */
    private function statement(ProfitAndLossFilters $filters): array
    {
        $recognized = self::recognized($filters);

        // **A compensation order sold nothing**, so its price is not revenue — its lines keep a
        // price only to say what the goods were worth. Its cost stays in COGS below, where every
        // good that left the shelf is, and is named again under `losses.compensation`
        // (ORDER-COMPENSATION.md §4). Unlike a 100% discount, which this statement cannot see.
        $sold = (clone $recognized)->where('is_compensation', false);

        $productRevenue = (string) (clone $sold)->sum('items_total');

        // Design fee, the additional charge and the discount in one pass: all three are
        // order-level columns over the same sold orders.
        $orderLevel = (clone $sold)
            ->selectRaw(
                'COALESCE(SUM(CASE WHEN design_source = ? THEN design_fee ELSE 0 END), 0) as service, '.
                'COALESCE(SUM(additional_cost), 0) as additional, '.
                'COALESCE(SUM(discount), 0) as discount',
                [DesignSource::InHouse->value],
            )
            ->first();

        $serviceRevenue = (string) $orderLevel->service;
        $additionalRevenue = (string) $orderLevel->additional;
        $discounts = (string) $orderLevel->discount;

        $cogs = (string) (clone $recognized)->sum('total_cogs');

        // **The courier's fee on the orders where we pay it** — a real cost of those sales, so it
        // comes off gross profit, the way it comes off each order's own (DELIVERY-PAYER.md §3).
        // Its own line rather than inside COGS: it is not goods, and «المواد + العمالة + غير
        // المباشرة» must keep adding up to the COGS figure beside them. Zero on every order where
        // the recipient pays, which is every order before 2026-11-13.
        $deliveryCosts = (string) (clone $recognized)->sum('delivery_cost');

        $orderIds = (clone $recognized)->pluck('id');

        // **`material_cost_actual`, not `material_cost` — and this statement is the reason that
        // column exists.** Since سعر السادة, a printed line's `material_cost` is what the *press*
        // paid the deal that financed its plain bags, which is the right basis for that line's
        // own profit and the wrong one for the company's. The difference between the two never
        // left the business: it moved from the press's pocket to the deal's, and the investors'
        // slice of it is a distribution out of the wallet, not a cost of goods. Summing the
        // charged figure here would understate company-wide gross profit by the whole internal
        // margin — the company's own share of it included.
        //
        // `total_cogs` above is the same charged figure rolled up per order, so the margin is
        // netted out of it below rather than the column being redefined: an order's own margin
        // must keep costing it what it paid.
        $costBreakdown = OrderItem::query()
            ->whereIn('order_id', $orderIds)
            ->selectRaw(
                'COALESCE(SUM(COALESCE(material_cost_actual, material_cost)), 0) as material, '.
                'COALESCE(SUM(labor_cost), 0) as labor, '.
                'COALESCE(SUM(overhead_cost), 0) as overhead, '.
                'COALESCE(SUM(material_cost - COALESCE(material_cost_actual, material_cost)), 0) as transfer_margin',
            )
            ->first();

        $cogs = bcsub($cogs, (string) $costBreakdown->transfer_margin, 8);

        $cashCollected = (string) OrderPayment::query()
            ->where('type', OrderPaymentType::Payment->value)
            ->whereBetween('paid_at', [$filters->from, $filters->to])
            ->sum('amount');

        // **Money the business decided it will never collect** — the difference on an order that
        // came back short, closed on the record rather than typed in as a payment nobody
        // received. See OrderPaymentType::WriteOff.
        //
        // Reported beside `cash_collected` and deliberately *not* subtracted from gross profit:
        // this statement recognises revenue when the order is delivered, and carries no expense
        // side at all — there is no opex line here to put a bad debt on. Netting it off the
        // gross would quietly mix an accrual figure with a collection one and leave neither
        // readable. It is the same reconciliation shelf `cash_collected` already sits on.
        //
        // A write-off that was undone is not a loss, so the reversed ones are left out. Note the
        // difference from `cash_collected` above, which counts every `payment` row in the period
        // whether or not it was later cancelled — that figure answers «كم دخل الدرج» and is left
        // exactly as it was rather than quietly redefined here.
        $writeOffs = (string) OrderPayment::query()
            ->where('type', OrderPaymentType::WriteOff->value)
            ->whereBetween('paid_at', [$filters->from, $filters->to])
            ->whereDoesntHave('reversal')
            ->sum('amount');

        // **Goods this business made and never sold** — spoiled on the press, or made, counted
        // and left on the counter by the customer who ordered them.
        //
        // **Reported beside the statement and deliberately not subtracted from it**, the same
        // shelf `cash_collected` and `write_offs` already sit on. Both figures are *already* in
        // gross profit by construction and subtracting them here would charge the same goods
        // twice:
        //
        // - Scrap draws fresh stock off a shelf and never reaches a line's `cogs`; what it costs
        //   the business shows up as inventory that left without revenue beside it.
        // - A partial delivery lowers revenue through `billableQuantity()` while the cost frozen
        //   at «جاهزة» stays whole, so the whole of it has already come out of the margin.
        //
        // What this section adds is a *name* for money the shop can otherwise see only as a
        // margin that came out thin — and the two are named apart because they are fixed by
        // different people. A press problem and a counter problem are not one number.
        //
        // **Scrap is here for the first time**, and it predates partial delivery by a year:
        // `RecordScrapLoss` has been writing entries that no statement ever read, because the
        // report sums the cached item columns and
        // `RecalculateOrderItemManufacturingCost` folds a loss into neither of them. Shipping
        // «خسارة التسليم الجزئي» alone under a heading called «الخسائر» would have made that
        // silence look like an answer.
        //
        // One query with a CASE rather than two: both rows read the same table with the same
        // active-entry rule and differ only in `cost_type`.
        //
        // Active entries only — neither a reversal itself nor one that has been undone — which
        // is the rule `RecalculateOrderItemManufacturingCost::activeEntriesFor()` already states
        // and `write_offs` above already follows for its own reversals. A loss that was reversed
        // because the goods turned up is not a loss.
        $losses = ProductionCostEntry::query()
            ->whereIn('order_id', $orderIds)
            ->whereIn('cost_type', [
                ManufacturingCostType::ScrapLoss->value,
                ManufacturingCostType::DeliveryLoss->value,
            ])
            ->whereNull('reverses_entry_id')
            ->whereDoesntHave('reversal')
            ->selectRaw(
                'COALESCE(SUM(CASE WHEN cost_type = ? THEN amount ELSE 0 END), 0) as scrap, '.
                'COALESCE(SUM(CASE WHEN cost_type = ? THEN amount ELSE 0 END), 0) as partial_delivery',
                [
                    ManufacturingCostType::ScrapLoss->value,
                    ManufacturingCostType::DeliveryLoss->value,
                ],
            )
            ->first();

        $compensation = $this->compensationCost($recognized);

        $grossSales = Money::sum($productRevenue, $serviceRevenue, $additionalRevenue);
        $netRevenue = Money::round(bcsub($grossSales, $discounts, 8));
        $grossProfit = Money::round(bcsub(bcsub($netRevenue, $cogs, 8), $deliveryCosts, 8));

        // **Running costs, spent in the period** — rent, salaries and the rest of what the owner
        // marks `counts_in_profit` (owner's decision, 2026-12-03). By the day the money went out,
        // while revenue is by the day of delivery: a business this size pays its costs the month
        // it incurs them, and the treasury has no accrual of them to read instead. Read through
        // the treasury's own service, since nothing here owns that ledger.
        $expenseLines = $this->treasury->runningCostsByCategory($filters->from, $filters->to);
        $expensesTotal = Money::sum(...array_column($expenseLines, 'amount'));
        $netProfit = Money::round(bcsub($grossProfit, $expensesTotal, 8));

        return [
            'period' => [
                'from' => $filters->from->toDateString(),
                'to' => $filters->to->toDateString(),
            ],
            'revenue' => [
                'product' => Money::round($productRevenue),
                'service' => Money::round($serviceRevenue),
                'additional' => Money::round($additionalRevenue),
                'gross' => $grossSales,
                'discount' => Money::round($discounts),
                // **Net of the discount.** The key predates `gross` and `discount`, and an app that
                // reads only `total` still sees revenue − cost = profit in its three tiles.
                'total' => $netRevenue,
            ],
            'cost_of_goods_sold' => [
                'material' => Money::round((string) $costBreakdown->material),
                'labor' => Money::round((string) $costBreakdown->labor),
                'overhead' => Money::round((string) $costBreakdown->overhead),
                'total' => Money::round($cogs),
            ],
            'delivery_costs' => Money::round($deliveryCosts),
            'gross_profit' => $grossProfit,
            'operating_expenses' => [
                'lines' => $expenseLines,
                'total' => $expensesTotal,
            ],
            'net_profit' => $netProfit,
            // Percentages to one decimal, as strings; null when the figure they divide by is 0.
            'ratios' => [
                'gross_margin' => Percent::of($grossProfit, $netRevenue),
                'net_margin' => Percent::of($netProfit, $netRevenue),
                'discount_share' => Percent::of($discounts, $grossSales),
            ],
            'cash_collected' => Money::round($cashCollected),
            'write_offs' => Money::round($writeOffs),

            // Named, never netted — see the query above. `total` is here so a reader who wants
            // one figure is not left adding two on a phone.
            'losses' => [
                'scrap' => Money::round((string) $losses->scrap),
                'partial_delivery' => Money::round((string) $losses->partial_delivery),
                // «خسائر التعويض» — what the goods given away cost the business.
                'compensation' => Money::round($compensation),
                'total' => Money::sum(
                    (string) $losses->scrap,
                    (string) $losses->partial_delivery,
                    $compensation,
                ),
            ],
            'orders_recognized' => $orderIds->count(),
        ];
    }

    /**
     * What the compensation orders delivered in the period cost the business — their COGS, at
     * the company's own cost of the goods (the internal سعر السادة margin netted out, as for the
     * statement's COGS above). Their courier fee, when we paid it, is already in `delivery_costs`.
     *
     * @param  Builder<Order>  $recognized
     */
    private function compensationCost(Builder $recognized): string
    {
        $compensations = (clone $recognized)->where('is_compensation', true);

        $cogs = (string) (clone $compensations)->sum('total_cogs');

        $margin = (string) OrderItem::query()
            ->whereIn('order_id', (clone $compensations)->select('id'))
            ->selectRaw('COALESCE(SUM(material_cost - COALESCE(material_cost_actual, material_cost)), 0) as margin')
            ->value('margin');

        // Goods left behind on a partly delivered compensation are already named under
        // `losses.partial_delivery`; taken off here so `losses.total` counts them once.
        $leftBehind = (string) ProductionCostEntry::query()
            ->whereIn('order_id', (clone $compensations)->select('id'))
            ->where('cost_type', ManufacturingCostType::DeliveryLoss->value)
            ->whereNull('reverses_entry_id')
            ->whereDoesntHave('reversal')
            ->sum('amount');

        return bcsub(bcsub($cogs, $margin, 8), $leftBehind, 8);
    }
}
