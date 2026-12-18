<?php

declare(strict_types=1);

namespace App\Domain\Reporting\Queries;

use App\Domain\Catalog\Enums\ProductionMode;
use App\Domain\Catalog\Models\ProductCategory;
use App\Domain\Order\Enums\OrderStatus;
use App\Domain\Order\Models\Order;
use App\Domain\Order\Models\OrderItem;
use App\Domain\Order\Support\Money;
use App\Domain\Order\Support\TransitionFields;
use Illuminate\Database\Eloquent\Builder as EloquentBuilder;
use Illuminate\Database\Query\Builder as QueryBuilder;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;

/**
 * حجم المبيعات وحركة الأكياس over a period — what was sold in dinars, split سادة/مطبوع, and how
 * many kilograms and pieces of it left the building.
 *
 * **Reads across `Order` and the catalogue directly rather than through their services** — the
 * same documented exception to RULES.md §3 that {@see ProfitAndLossSummaryQuery} takes, for the
 * same reason: this context exists to aggregate across boundaries, and routing each figure
 * through a service method would relocate the coupling rather than remove it.
 *
 * **Everything on the board comes out of one grouped query.** The totals are not summed
 * separately from the rows beneath them — they are folded up *from* those rows in PHP. So the
 * type table always adds up to the comparison card, which always adds up to the headline, and no
 * combination of rounding or filtering can make a reader's arithmetic disagree with ours. It is
 * the one property a board of totals-and-breakdowns has to have, and deriving the breakdown
 * first is the only way to guarantee it.
 *
 * ## What counts as a sale
 *
 * Delivered or settled, dated on `COALESCE(delivered_at, settled_at)` — {@see recognized()}, and
 * that method is deliberately the *only* place it is said. Cancelled orders are excluded by
 * construction rather than by a special case: `cancelled` is simply not on the list.
 *
 * ## What counts as a bag
 *
 * **Anything not وسيط** — see {@see BAG_MODES}. Today that is exactly right and tomorrow it may
 * not be, which is why it is one named constant rather than a condition scattered through six
 * selects; the note on the constant says what to do when it stops being true.
 *
 * ## Where the kilograms come from
 *
 * A printed bag is sold by the piece and stocked by the kilo — «كيس شحن سادة ٢٥*٣٥ وكيس شحن
 * مطبوع ٢٥*٣٥ صنفان في الكتالوج وكومة واحدة في المخزن», in `DeductOrderStock`'s own words. So
 * {@see OrderItem::isStockedInAnotherUnit()} is true for a printed line, the move into «جاهزة»
 * demands a scale reading, and `DeductOrderStock::guardEveryLineIsMeasured()` refuses to let the
 * goods go without one. That reading — `warehouse_quantity` — *is* the printed weight. Nothing
 * is derived from a bag-weight table, because the shop already weighs every run.
 *
 * **The shelf's unit is checked before any of it is believed.** `producedQuantity()` is in
 * whatever unit the shelf counts in, and not every shelf counts in kilograms — several groups in
 * the catalogue are stocked by the piece. Summing those in would print a piece count wearing a
 * kilogram label: «٥٠٠ كجم» for five hundred bags, the exact lie
 * {@see TransitionFields} goes out of its way not to tell. A line whose shelf is counted in
 * anything but kilograms contributes no weight at all, and says so through the coverage figure
 * rather than by quietly adding zero.
 *
 * ## Why coverage is on the board at all
 *
 * Three kinds of line legitimately have no weight: work a vendor made (nothing of ours was ever
 * on a shelf, so nobody weighed anything), a size with no shelf to point at, and a shelf counted
 * in pieces. Without a coverage figure a month full of any of them shows a weight that looks
 * wrong beside its own dinar figure, and no reader can tell «باعوا قليلاً» from «ما وزنوهش». It
 * is reported as a share of *value*, because value is what it is read against.
 */
final class SalesStatisticsQuery
{
    /**
     * What the board treats as a bag.
     *
     * **«ليس وسيطاً» is today's answer to «هل هو كيس؟», and the two are not the same question.**
     * Every product دعاية sells that is not a bag — كروت, ستيكرات, طباعة فقط — is filed under a
     * heading marked `outsourced`, and every bag under one marked `in_house` or `none`. So one
     * condition answers both «أظهر الأكياس فقط» and «لا تُظهر الوسيط», which is why there is one
     * condition here and not two.
     *
     * **It stops being true the day دعاية sells a bag through a vendor, or prints a sticker
     * in-house.** At that point this needs a fact of its own to read — a flag on the category
     * saying whether its goods belong on this board — rather than a longer list here. Whoever
     * hits that: add the column, seed it true for the أكياس headings, and turn this constant into
     * a `where` on it. Nothing else on this board moves.
     *
     * @var list<string>
     */
    private const BAG_MODES = [ProductionMode::InHouse->value, ProductionMode::None->value];

    /**
     * «هل يُطبع؟» resolved exactly as {@see ProductCategory::productionMode()} resolves it, parent
     * inheritance included — a child left at the default takes its parent's answer, and a child
     * that names one is never overruled. A product filed under no heading at all is `in_house`,
     * the same generous default {@see OrderItem::isPrinted()} gives it.
     *
     * **Asked of the line, never of the order.** `ResolveOrderFlow` puts a whole order on the
     * printing road for one printed line among five plain ones — right for the road, wrong for
     * the money, because it would count five plain lines' dinars as مطبوع.
     */
    private const MODE_SQL = "COALESCE(NULLIF(cat.production_mode, 'in_house'), parent_cat.production_mode, 'in_house')";

    /** The material a line draws on, falling back until something names it. */
    private const TYPE_SQL = 'COALESCE(stock_item_groups.name, stock_items.name, order_items.product_name)';

    /**
     * The size a line is filed under: the shelf's, because the plain and printed twins of a bag
     * share it, so both land on one size row. A size with no shelf (a made-to-order paper bag)
     * falls back to the variant's own dimensions. Both halves come from the same table, never
     * one from each.
     */
    private const SIZE_SOURCE_IS_SHELF = 'stock_items.width_cm IS NOT NULL AND stock_items.height_cm IS NOT NULL';

    private const WIDTH_SQL = 'CASE WHEN '.self::SIZE_SOURCE_IS_SHELF.' THEN stock_items.width_cm ELSE product_variants.width_cm END';

    private const HEIGHT_SQL = 'CASE WHEN '.self::SIZE_SOURCE_IS_SHELF.' THEN stock_items.height_cm ELSE product_variants.height_cm END';

    /** How many entries the best-sellers list carries. */
    private const TOP_ITEMS = 5;

    /**
     * {@see OrderItem::billableQuantity()} in SQL — what was ordered, less what came up short,
     * floored at zero.
     *
     * The same trade-off `Order\Support\PaymentStatusExpression` already makes and documents: a
     * report reading across every order cannot load each one into PHP to ask it one arithmetic
     * question. `line_total` needs no such treatment — it is already derived from this.
     */
    private const BILLABLE_SQL = 'GREATEST(order_items.quantity - COALESCE(order_items.shortage_quantity, 0), 0)';

    /**
     * What this line weighs, or nothing at all.
     *
     * **The measured figure wins wherever there is one.** `warehouse_quantity` is what the scale
     * said on the way into «جاهزة», recorded after any shortage was known, so it is already the
     * weight that left the building rather than the weight that was ordered.
     *
     * **In its absence the billable quantity is the weight** — but only on a shelf counted in
     * kilograms, where the line was sold by weight in the first place and the two are the same
     * number. That is the سادة case, and it is why the fallback is the *billable* quantity rather
     * than `producedQuantity()`'s raw one: what was never delivered was never sold, and this
     * board must not weigh it.
     */
    private const WEIGHT_SQL = "CASE WHEN stock_items.unit = 'kilogram' THEN COALESCE(order_items.warehouse_quantity, ".self::BILLABLE_SQL.') END';

    /** Weights carry three places, like every quantity column they are summed out of. */
    private const KG_SCALE = 3;

    /**
     * @return array<string, mixed>
     */
    public function __invoke(SalesStatisticsFilters $filters): array
    {
        $rows = $this->breakdown($this->recognized($filters));

        $printed = $this->fold($rows, ProductionMode::InHouse);
        $plain = $this->fold($rows, ProductionMode::None);

        // Bags the press printed for compensation orders. Folded from the same kind of rows as
        // the sales above, so the piece and weight rules are identical, but never added to them.
        $compensation = $this->fold(
            $this->breakdown($this->printedForCompensation($filters)),
            ProductionMode::InHouse,
        );

        $value = Money::sum($printed['value'], $plain['value']);
        $weight = self::addKg($printed['weight_kg'], $plain['weight_kg']);
        $valueWithWeight = Money::sum($printed['value_with_weight'], $plain['value_with_weight']);

        return [
            'period' => [
                'from' => $filters->from->toDateString(),
                'to' => $filters->to->toDateString(),
            ],
            'sales_value' => [
                'plain' => Money::round($plain['value']),
                'printed' => Money::round($printed['value']),
                'total' => Money::round($value),
            ],
            'by_type' => $this->byType($rows),
            'top_items' => $this->topItems($rows, $value),
            'weight_comparison' => [
                'plain_kg' => self::scaleKg($plain['weight_kg']),
                'printed_kg' => self::scaleKg($printed['weight_kg']),
                'total_kg' => self::scaleKg($weight),
                // «كم نسبة المطبوع؟» — the question the whole comparison exists to answer, given
                // once here rather than left to a reader dividing two figures on a phone.
                'printed_share_percent' => self::percent($printed['weight_kg'], $weight, self::KG_SCALE),
                'weight_coverage_percent' => self::percent($valueWithWeight, $value, Money::SCALE),
            ],
            // **A count, kept apart from the weight beside it, because it is the figure the
            // press's own share will one day be computed from.** Plain bags are absent from it by
            // construction: they are summed out of the `none` bucket, never this one.
            //
            // `count` and `weight_kg` are regular sales only. Compensation orders sold nothing,
            // so their bags are reported beside them and summed into `total_*`, nowhere else.
            'printed_pieces' => [
                'count' => $printed['pieces'],
                'weight_kg' => self::scaleKg($printed['weight_kg']),
                'compensation' => [
                    'count' => $compensation['pieces'],
                    'weight_kg' => self::scaleKg($compensation['weight_kg']),
                    'orders' => $this->countOrders(
                        $this->printedForCompensation($filters),
                        [ProductionMode::InHouse->value],
                    ),
                ],
                'total_count' => $printed['pieces'] + $compensation['pieces'],
                'total_weight_kg' => self::addKg($printed['weight_kg'], $compensation['weight_kg']),
            ],
            'orders_counted' => $this->countOrders($this->recognized($filters)),
        ];
    }

    /**
     * Which orders this board is built from, and what dates them — **the one place either is
     * said**.
     *
     * **Deliberately identical to the profit & loss statement's own basis.** Two reports read in
     * the same week about the same month must agree on which orders those were; the day they
     * differ, the difference is found by an owner rather than by a test.
     *
     * **And deliberately easy to move.** «متى بيعت؟» has a second sensible answer — «يوم خرجت من
     * المطبعة», `ready_at` — and it is the answer the printing engineer's share will want, since
     * the press has done its work whether or not the customer has taken delivery yet. Changing
     * this board to that basis is these two lines and nothing else, which is the whole reason
     * they are in a method rather than inline in two queries.
     */
    private function recognized(SalesStatisticsFilters $filters): callable
    {
        // Both builders, because both callers are real: the breakdown below is a query builder
        // and the order count is an Eloquent one, and a closure shared by the two has to accept
        // whichever it is handed.
        return function (EloquentBuilder|QueryBuilder $query) use ($filters): void {
            $query->whereIn('orders.status', [OrderStatus::Delivered->value, OrderStatus::Settled->value])
                // A compensation order sold nothing — its goods went out free, and the P&L keeps
                // them out of revenue too (ORDER-COMPENSATION.md §4).
                ->where('orders.is_compensation', false)
                ->whereBetween(
                    DB::raw('COALESCE(orders.delivered_at, orders.settled_at)'),
                    [$filters->from, $filters->to],
                )
                // Instant counter sales are in the totals; asked for, they are split out
                // (INSTANT-ORDERS-PLAN.md §13).
                ->when($filters->orderType !== null, fn ($q) => $q->where('orders.order_type', $filters->orderType->value));
        };
    }

    /**
     * Which compensation orders the press printed bags for in the period.
     *
     * **Dated on `ready_at`, not on delivery.** A compensation order may be marked settled at
     * once, before it is printed, so the sales date could put its bags in the wrong period. The
     * move into «جاهزة» is when the press finished and the scale reading (`warehouse_quantity`)
     * was taken, so it is the moment these bags exist.
     *
     * A cancelled order is left out, as it is from the sales above.
     */
    private function printedForCompensation(SalesStatisticsFilters $filters): callable
    {
        return function (EloquentBuilder|QueryBuilder $query) use ($filters): void {
            $query->where('orders.is_compensation', true)
                ->where('orders.status', '!=', OrderStatus::Cancelled->value)
                ->whereBetween('orders.ready_at', [$filters->from, $filters->to])
                ->when($filters->orderType !== null, fn ($q) => $q->where('orders.order_type', $filters->orderType->value));
        };
    }

    /**
     * One row per variant sold — everything the board prints, before anything is added up.
     *
     * A variant fixes its type, its size and whether it is plain or printed, so every figure on
     * the board (headline, type table, size rows, best sellers) is a fold of these same rows.
     *
     * **A query builder rather than the model**, unlike most reads in this codebase: nothing here
     * is an `OrderItem`, and hydrating one per group only to read six aggregate aliases off it
     * would be a model standing in for a row. The price is that soft deletes must be stated
     * rather than scoped, which is why `deleted_at` is named twice below.
     *
     * [$orders] says which orders the rows come from: {@see recognized()} for the sales, or
     * {@see printedForCompensation()} for the compensation count.
     *
     * @return Collection<int, \stdClass>
     */
    private function breakdown(callable $orders): Collection
    {
        $mode = self::MODE_SQL;
        $type = self::TYPE_SQL;
        $width = self::WIDTH_SQL;
        $height = self::HEIGHT_SQL;

        return DB::table('order_items')
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->join('products', 'products.id', '=', 'order_items.product_id')
            ->leftJoin('product_categories as cat', 'cat.id', '=', 'products.product_category_id')
            ->leftJoin('product_categories as parent_cat', 'parent_cat.id', '=', 'cat.parent_id')
            ->leftJoin('product_variants', 'product_variants.id', '=', 'order_items.product_variant_id')
            ->leftJoin('stock_items', 'stock_items.id', '=', 'product_variants.stock_item_id')
            ->leftJoin('stock_item_groups', 'stock_item_groups.id', '=', 'stock_items.stock_item_group_id')
            // A line removed from an order is not a sale, and neither is an order deleted after
            // the fact. Joined tables bring no scope of their own — see the note above.
            ->whereNull('order_items.deleted_at')
            ->whereNull('orders.deleted_at')
            ->where($orders)
            ->whereIn(DB::raw($mode), self::BAG_MODES)
            ->groupByRaw(
                "{$type}, {$mode}, order_items.product_variant_id, products.name, ".
                "product_variants.label, {$width}, {$height}",
            )
            ->selectRaw(
                "{$type} AS type_label, ".
                "{$mode} AS production_mode, ".
                'order_items.product_variant_id AS variant_id, '.
                'products.name AS product_name, '.
                // The invoice's own label stands in for a variant that no longer resolves.
                'COALESCE(product_variants.label, MAX(order_items.variant_label)) AS variant_label, '.
                "{$width} AS width_cm, ".
                "{$height} AS height_cm, ".
                // Lines that carried a weight at all, so a size nobody weighed reports no weight
                // rather than a zero that reads like a mistake.
                'COUNT('.self::WEIGHT_SQL.') AS weighed_lines, '.
                "COUNT(CASE WHEN order_items.pricing_unit = 'piece' THEN 1 END) AS piece_lines, ".
                'COALESCE(SUM(order_items.line_total), 0) AS value, '.
                // Null where the shelf is not counted in kilograms — summed as nothing, and
                // owned up to through `value_with_weight` rather than passed off as zero.
                'COALESCE(SUM('.self::WEIGHT_SQL.'), 0) AS weight_kg, '.
                'COALESCE(SUM(CASE WHEN '.self::WEIGHT_SQL.' IS NOT NULL THEN order_items.line_total ELSE 0 END), 0) AS value_with_weight, '.
                // **Only what is actually sold by the piece.** A bag priced by the kilo has no
                // piece count to give, and inventing one out of a weight is the conversion
                // COST-TRACKING-UNIT-CONVERSION.md §4 refuses to make.
                "COALESCE(SUM(CASE WHEN order_items.pricing_unit = 'piece' THEN ".self::BILLABLE_SQL.' ELSE 0 END), 0) AS pieces',
            )
            ->get();
    }

    /**
     * How many orders are behind the figures — «على كم طلبية؟», the sanity check a reader makes
     * before trusting any of it.
     *
     * Counted over orders rather than lines, and only orders carrying at least one bag: an order
     * of nothing but ستيكرات contributed nothing above and would inflate this if it counted.
     *
     * [$orders] is the same basis the rows were read with, see {@see breakdown()}. [$modes] narrows
     * which lines make an order count: the compensation count asks for printed lines only, so
     * an order of plain bags is not «one order» beside a count of zero.
     *
     * @param  list<string>  $modes
     */
    private function countOrders(callable $orders, array $modes = self::BAG_MODES): int
    {
        return Order::query()
            ->where($orders)
            ->whereExists(function (EloquentBuilder|QueryBuilder $query) use ($modes): void {
                $query->selectRaw('1')
                    ->from('order_items')
                    ->join('products', 'products.id', '=', 'order_items.product_id')
                    ->leftJoin('product_categories as cat', 'cat.id', '=', 'products.product_category_id')
                    ->leftJoin('product_categories as parent_cat', 'parent_cat.id', '=', 'cat.parent_id')
                    ->whereColumn('order_items.order_id', 'orders.id')
                    ->whereNull('order_items.deleted_at')
                    ->whereIn(DB::raw(self::MODE_SQL), $modes);
            })
            ->count();
    }

    /**
     * Every row of one kind, added up.
     *
     * @param  Collection<int, \stdClass>  $rows
     * @return array{value: string, weight_kg: string, value_with_weight: string, pieces: int}
     */
    private function fold(Collection $rows, ProductionMode $mode): array
    {
        $matching = $rows->where('production_mode', $mode->value);

        return [
            'value' => $matching->reduce(
                static fn (string $carry, \stdClass $row): string => Money::sum($carry, (string) $row->value),
                '0',
            ),
            'weight_kg' => $matching->reduce(
                static fn (string $carry, \stdClass $row): string => self::addKg($carry, (string) $row->weight_kg),
                '0',
            ),
            'value_with_weight' => $matching->reduce(
                static fn (string $carry, \stdClass $row): string => Money::sum($carry, (string) $row->value_with_weight),
                '0',
            ),
            // A piece is a bag; there is no such thing as two thirds of one, and
            // `PricingUnit::requiresWholeQuantities()` is what stops one being ordered.
            'pieces' => $matching->reduce(
                static fn (int $carry, \stdClass $row): int => $carry + (int) round((float) $row->pieces),
                0,
            ),
        ];
    }

    /**
     * «مبيعات الأكياس حسب النوع» — one row per material, each carrying its own سادة/مطبوع split.
     *
     * **The type is the shelf's material, not the product's heading.** «أكياس شحن - مطبوعة» and
     * «أكياس شحن - سادة» are two catalogue rows drawing on one pile, and a table listing them
     * apart would answer «كم منتجاً بعنا؟» under a heading promising «كم نوعاً». Resolved down a
     * chain — the group, then the shelf, then the name the invoice kept — so a size with no
     * material still lands somewhere rather than falling out of a table that has to add up.
     *
     * Heaviest first, and by value where two weigh the same, so the row a reader came for is at
     * the top.
     *
     * Each type also carries its dinars split plain/printed, whether any of it was weighed at all
     * (`weighed`: false for paper bags, whose shelves count pieces), and its `sizes`. All of it
     * is folded from the same rows, so the sizes always add up to their type.
     *
     * @param  Collection<int, \stdClass>  $rows
     * @return list<array<string, mixed>>
     */
    private function byType(Collection $rows): array
    {
        $types = [];

        foreach ($rows as $row) {
            $label = self::cleanLabel((string) $row->type_label);
            $kind = self::kind($row);

            $type = $types[$label] ?? [
                'type' => $label,
                'value' => '0',
                'plain_value' => '0',
                'printed_value' => '0',
                'weight_kg' => '0',
                'plain_kg' => '0',
                'printed_kg' => '0',
                'weighed' => false,
                'pieces' => 0,
                'rows' => [],
            ];

            $type['value'] = Money::sum($type['value'], (string) $row->value);
            $type["{$kind}_value"] = Money::sum($type["{$kind}_value"], (string) $row->value);
            $type['weight_kg'] = self::addKg($type['weight_kg'], (string) $row->weight_kg);
            $type["{$kind}_kg"] = self::addKg($type["{$kind}_kg"], (string) $row->weight_kg);
            $type['weighed'] = $type['weighed'] || (int) $row->weighed_lines > 0;

            if ($kind === 'printed') {
                $type['pieces'] += (int) round((float) $row->pieces);
            }

            $type['rows'][] = $row;
            $types[$label] = $type;
        }

        $types = array_values($types);

        usort($types, static function (array $a, array $b): int {
            $byWeight = bccomp($b['weight_kg'], $a['weight_kg'], self::KG_SCALE);

            return $byWeight !== 0 ? $byWeight : bccomp($b['value'], $a['value'], Money::SCALE);
        });

        return array_map(fn (array $type): array => [
            'type' => $type['type'],
            'value' => Money::round($type['value']),
            'plain_value' => Money::round($type['plain_value']),
            'printed_value' => Money::round($type['printed_value']),
            'weight_kg' => self::scaleKg($type['weight_kg']),
            'plain_kg' => self::scaleKg($type['plain_kg']),
            'printed_kg' => self::scaleKg($type['printed_kg']),
            'weighed' => $type['weighed'],
            'pieces' => $type['pieces'],
            'sizes' => $this->sizes($type['rows']),
        ], $types);
    }

    /**
     * One type's sales per size, the plain and printed twins of a size on one row.
     *
     * **A missing figure is null, not zero.** A size nobody weighed (paper bags) has no weight,
     * and a size with no printed sales has no piece count. A zero there would read as «sold
     * nothing» or «weighed nothing», which is a different statement.
     *
     * Best-selling first by value. Lines with no size at all (a made-to-order bag) share one row
     * with null dimensions, always last, so the sizes still add up to their type.
     *
     * @param  list<\stdClass>  $rows
     * @return list<array<string, mixed>>
     */
    private function sizes(array $rows): array
    {
        $sizes = [];

        foreach ($rows as $row) {
            $sized = $row->width_cm !== null && $row->height_cm !== null;
            $key = $sized ? "{$row->width_cm}x{$row->height_cm}" : '';
            $kind = self::kind($row);

            $size = $sizes[$key] ?? [
                'width_cm' => $sized ? (int) $row->width_cm : null,
                'height_cm' => $sized ? (int) $row->height_cm : null,
                'value' => '0',
                'plain_value' => '0',
                'printed_value' => '0',
                'plain_kg' => null,
                'printed_kg' => null,
                'pieces' => null,
            ];

            $size['value'] = Money::sum($size['value'], (string) $row->value);
            $size["{$kind}_value"] = Money::sum($size["{$kind}_value"], (string) $row->value);

            if ((int) $row->weighed_lines > 0) {
                $size["{$kind}_kg"] = self::addKg($size["{$kind}_kg"] ?? '0', (string) $row->weight_kg);
            }

            // Printed pieces only, as on the type row: a plain bag sold by the kilo has no count.
            if ($kind === 'printed' && (int) $row->piece_lines > 0) {
                $size['pieces'] = ($size['pieces'] ?? 0) + (int) round((float) $row->pieces);
            }

            $sizes[$key] = $size;
        }

        $sizes = array_values($sizes);

        usort($sizes, static function (array $a, array $b): int {
            $unsized = ($a['width_cm'] === null) <=> ($b['width_cm'] === null);
            if ($unsized !== 0) {
                return $unsized;
            }

            $byValue = bccomp($b['value'], $a['value'], Money::SCALE);

            return $byValue !== 0
                ? $byValue
                : [$a['width_cm'], $a['height_cm']] <=> [$b['width_cm'], $b['height_cm']];
        });

        return array_map(static function (array $size): array {
            $weighed = array_filter([$size['plain_kg'], $size['printed_kg']], static fn (?string $kg): bool => $kg !== null);

            return [
                'width_cm' => $size['width_cm'],
                'height_cm' => $size['height_cm'],
                'value' => Money::round($size['value']),
                'plain_value' => Money::round($size['plain_value']),
                'printed_value' => Money::round($size['printed_value']),
                'weight_kg' => $weighed === [] ? null : self::scaleKg(array_reduce($weighed, self::addKg(...), '0')),
                'plain_kg' => $size['plain_kg'] === null ? null : self::scaleKg($size['plain_kg']),
                'printed_kg' => $size['printed_kg'] === null ? null : self::scaleKg($size['printed_kg']),
                'pieces' => $size['pieces'],
            ];
        }, $sizes);
    }

    /**
     * The best sellers: the top variants (product + size) by value, each with its share of the
     * period's total.
     *
     * Ranked by dinars because it is the one measure every bag has: plain bags carry no piece
     * count and paper bags no weight. Each entry still reports the weight and the piece count it
     * does have, null where it has none.
     *
     * @param  Collection<int, \stdClass>  $rows
     * @return list<array<string, mixed>>
     */
    private function topItems(Collection $rows, string $total): array
    {
        // A variant is normally one row already; merged here in case a renamed product split it
        // across two invoice names.
        $variants = [];

        foreach ($rows as $row) {
            $id = (int) $row->variant_id;

            $variant = $variants[$id] ?? [
                'product' => (string) $row->product_name,
                'variant' => (string) $row->variant_label,
                'type' => self::cleanLabel((string) $row->type_label),
                'kind' => self::kind($row),
                'width_cm' => $row->width_cm !== null && $row->height_cm !== null ? (int) $row->width_cm : null,
                'height_cm' => $row->width_cm !== null && $row->height_cm !== null ? (int) $row->height_cm : null,
                'value' => '0',
                'weight_kg' => null,
                'pieces' => null,
            ];

            $variant['value'] = Money::sum($variant['value'], (string) $row->value);

            if ((int) $row->weighed_lines > 0) {
                $variant['weight_kg'] = self::addKg($variant['weight_kg'] ?? '0', (string) $row->weight_kg);
            }

            if ((int) $row->piece_lines > 0) {
                $variant['pieces'] = ($variant['pieces'] ?? 0) + (int) round((float) $row->pieces);
            }

            $variants[$id] = $variant;
        }

        $variants = array_values(array_filter(
            $variants,
            static fn (array $variant): bool => bccomp($variant['value'], '0', Money::SCALE) > 0,
        ));

        usort($variants, static function (array $a, array $b): int {
            $byValue = bccomp($b['value'], $a['value'], Money::SCALE);

            return $byValue !== 0
                ? $byValue
                : [$a['product'], $a['variant']] <=> [$b['product'], $b['variant']];
        });

        return array_map(static fn (array $variant): array => [
            ...$variant,
            'value' => Money::round($variant['value']),
            'share_percent' => self::percent($variant['value'], $total, Money::SCALE),
            'weight_kg' => $variant['weight_kg'] === null ? null : self::scaleKg($variant['weight_kg']),
        ], array_slice($variants, 0, self::TOP_ITEMS));
    }

    /** 'printed' or 'plain', the two keys every split on this board is written under. */
    private static function kind(\stdClass $row): string
    {
        return $row->production_mode === ProductionMode::InHouse->value ? 'printed' : 'plain';
    }

    /**
     * A material name without the trailing dash several shelves were saved with («أكياس شفافه -»),
     * which would otherwise print as part of the name. Trimmed before grouping, so a shelf saved
     * with the dash and one saved without it share a row.
     */
    private static function cleanLabel(string $label): string
    {
        $clean = preg_replace('/[\s\-\x{2013}\x{2014}]+$/u', '', $label) ?? $label;

        return $clean === '' ? $label : $clean;
    }

    private static function addKg(string $a, string $b): string
    {
        return bcadd($a, $b, self::KG_SCALE);
    }

    /** A weight at the three places every quantity column it came from carries. */
    private static function scaleKg(string $value): string
    {
        return bcadd($value, '0', self::KG_SCALE);
    }

    /**
     * One share of another, to one decimal place — and «0.0» rather than a division by zero for a
     * period in which nothing was sold, which is a real period and not an error.
     */
    private static function percent(string $part, string $whole, int $scale): string
    {
        if (bccomp($whole, '0', $scale) <= 0) {
            return '0.0';
        }

        return bcdiv(bcmul($part, '100', $scale + 2), $whole, 1);
    }
}
