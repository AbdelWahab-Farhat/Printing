<?php

declare(strict_types=1);

namespace App\Domain\Reporting\Queries;

use App\Domain\Order\Models\Order;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

/**
 * Where a period's discounts went: the orders behind the profit report's «الخصومات» line,
 * largest discount first.
 *
 * The same orders that line sums — {@see ProfitAndLossSummaryQuery::recognized()}, compensation
 * orders aside — so the rows add up to it. A compensation order cannot carry a discount anyway.
 */
final class DiscountedOrdersQuery
{
    /**
     * @return LengthAwarePaginator<int, Order>
     */
    public function __invoke(ProfitAndLossFilters $filters, int $perPage): LengthAwarePaginator
    {
        return ProfitAndLossSummaryQuery::recognized($filters)
            ->where('is_compensation', false)
            ->where('discount', '>', 0)
            ->with('customer:id,name')
            ->orderByDesc('discount')
            ->orderByDesc('id')
            ->paginate($perPage);
    }
}
