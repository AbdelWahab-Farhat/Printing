<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Queries;

use App\Domain\Treasury\Enums\Currency;
use App\Domain\Treasury\Enums\MovementDirection;
use App\Domain\Treasury\Enums\MovementKind;
use App\Domain\Treasury\Models\TreasuryMovement;
use App\Domain\Treasury\Support\Money;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * «المصاريف» — every expense out of every account, newest first. TREASURY-DESIGN §٢١.
 *
 * **The same lines as the account page's «المصاريف» filter**, read across accounts: movements of
 * kind `expense` — a hand expense, what Nawris kept at settlement («رسوم شركة التوصيل»), and an
 * investor deal's expense. So the tab and each account always agree.
 *
 * **The money leaving, not its mirror.** A reversal is a line of its own that puts the money
 * back; here the original is listed and drawn struck through (`is_reversed`), and left out of the
 * total. The reversal line itself would be a second row for one expense.
 */
final class ExpenseLedger
{
    /**
     * @param  array{from?: ?string, to?: ?string, category_id?: ?int, account_id?: ?int, search?: ?string}  $filters
     * @return LengthAwarePaginator<int, TreasuryMovement>
     */
    public function page(array $filters, int $perPage): LengthAwarePaginator
    {
        return $this->filtered($filters)
            ->with([
                'account',
                'recorder',
                'operation.category',
                'operation.employee',
                // لـ`is_reversible` و`is_reversed` — دفعةً واحدة للصفحة، كما في سجلّ الحساب.
                'operation.reversedBy',
                // And whether undoing it needs `treasury.receivables` — §٢٦.
                'operation.fromAccount',
                'operation.toAccount',
                'reversedBy',
            ])
            ->orderByDesc('occurred_at')
            ->orderByDesc('id')
            ->paginate($perPage);
    }

    /**
     * What the filtered expenses add up to — the reversed ones left out.
     *
     * @param  array{from?: ?string, to?: ?string, category_id?: ?int, account_id?: ?int, search?: ?string}  $filters
     */
    public function total(array $filters): string
    {
        // **Dinars.** A dinar account's expense is its amount; a dollar account's is its dinar
        // figure at the rate it was recorded at (USD-ACCOUNTS.md §٨) — its amount is dollars.
        $dinars = $this->filtered($filters)
            ->whereDoesntHave('reversedBy')
            ->whereHas('account', fn ($q) => $q->where('currency', Currency::Lyd->value))
            ->sum('amount');

        $dollarsInDinars = $this->filtered($filters)
            ->whereDoesntHave('reversedBy')
            ->whereHas('account', fn ($q) => $q->where('currency', Currency::Usd->value))
            ->sum('dinar_amount');

        return Money::round(bcadd((string) $dinars, (string) $dollarsInDinars, 2));
    }

    /**
     * What the filtered expenses out of dollar accounts add up to, in dollars — said beside the
     * dinar total, which already counts them at their rates.
     *
     * @param  array{from?: ?string, to?: ?string, category_id?: ?int, account_id?: ?int, search?: ?string}  $filters
     */
    public function dollarTotal(array $filters): string
    {
        $sum = $this->filtered($filters)
            ->whereDoesntHave('reversedBy')
            ->whereHas('account', fn ($q) => $q->where('currency', Currency::Usd->value))
            ->sum('amount');

        return Money::round((string) $sum);
    }

    /**
     * The running costs between two days, by category, largest first — what the profit report
     * takes off gross profit to reach net profit.
     *
     * The same lines as {@see total()} (reversals and reversed originals left out, a dollar
     * account at its dinar figure), narrowed to categories marked `counts_in_profit`. A line with
     * no category is never a running cost: that is a purchase-order cost or a deal expense,
     * already inside the cost of the goods. A category deleted since still counts for the days
     * its expenses were spent.
     *
     * Written against the tables rather than through {@see filtered()}: three joins make its
     * unqualified column names ambiguous.
     *
     * @return list<array{category_id: int, name: string, amount: string}>
     */
    public function runningCostsByCategory(Carbon $from, Carbon $to): array
    {
        $rows = DB::table('treasury_movements as m')
            ->join('treasury_operations as o', 'o.id', '=', 'm.operation_id')
            ->join('treasury_expense_categories as c', 'c.id', '=', 'o.category_id')
            ->join('treasury_accounts as a', 'a.id', '=', 'm.account_id')
            ->where('m.kind', MovementKind::Expense->value)
            ->where('m.direction', MovementDirection::Out->value)
            ->whereNull('m.reverses_movement_id')
            ->whereNotExists(fn ($q) => $q->selectRaw('1')
                ->from('treasury_movements as r')
                ->whereColumn('r.reverses_movement_id', 'm.id'))
            ->whereBetween('m.occurred_at', [$from, $to])
            ->where('c.counts_in_profit', true)
            ->groupBy('c.id', 'c.name')
            ->selectRaw(
                'c.id as category_id, c.name, '.
                'SUM(CASE WHEN a.currency = ? THEN m.dinar_amount ELSE m.amount END) as amount',
                [Currency::Usd->value],
            )
            ->orderByDesc('amount')
            ->orderBy('c.id')
            ->get();

        return $rows->map(fn (object $row): array => [
            'category_id' => (int) $row->category_id,
            'name' => (string) $row->name,
            'amount' => Money::round((string) $row->amount),
        ])->values()->all();
    }

    /**
     * @param  array{from?: ?string, to?: ?string, category_id?: ?int, account_id?: ?int, search?: ?string}  $filters
     * @return Builder<TreasuryMovement>
     */
    private function filtered(array $filters): Builder
    {
        return TreasuryMovement::query()
            ->where('kind', MovementKind::Expense->value)
            ->where('direction', MovementDirection::Out->value)
            ->whereNull('reverses_movement_id')
            ->when($filters['from'] ?? null, fn ($q, $from) => $q->where('occurred_at', '>=', Carbon::parse($from)->startOfDay()))
            ->when($filters['to'] ?? null, fn ($q, $to) => $q->where('occurred_at', '<=', Carbon::parse($to)->endOfDay()))
            ->when($filters['account_id'] ?? null, fn ($q, $id) => $q->where('account_id', $id))
            // The category lives on the operation. A carrier fee's settlement names «رسوم شركة
            // التوصيل»; a deal expense has no operation, so no category filter matches it.
            ->when($filters['category_id'] ?? null, fn ($q, $id) => $q->whereHas(
                'operation',
                fn ($q) => $q->where('category_id', $id),
            ))
            ->when(trim((string) ($filters['search'] ?? '')), fn ($q, $search) => $this->whereMatches($q, $search));
    }

    /**
     * مربّع البحث في التبويب — **كلُّ ما يُقرأ في السطر**: اسم التصنيف، واسم الحساب، والملاحظة
     * (على الحركة أو على العملية)، واسم الموظف الذي صُرف له، والمبلغ.
     *
     * المبلغ يُطابَق **بالتمام** لا بالجزء: «150» تجد مصروف ١٥٠ لا ١٥٠٠. والأرقام العربية تُقرأ
     * كما تكتبها لوحة المفاتيح، والفاصلة العربية «٫» نقطةً.
     *
     * @param  Builder<TreasuryMovement>  $query
     * @return Builder<TreasuryMovement>
     */
    private function whereMatches(Builder $query, string $search): Builder
    {
        $like = '%'.$search.'%';
        $amount = strtr($search, [
            '٠' => '0', '١' => '1', '٢' => '2', '٣' => '3', '٤' => '4',
            '٥' => '5', '٦' => '6', '٧' => '7', '٨' => '8', '٩' => '9', '٫' => '.',
        ]);

        return $query->where(function (Builder $q) use ($like, $amount): void {
            $q->where('notes', 'ilike', $like)
                ->orWhereHas('account', fn ($q) => $q->where('name', 'ilike', $like))
                ->orWhereHas('operation', fn ($q) => $q
                    ->where('notes', 'ilike', $like)
                    ->orWhereHas('category', fn ($q) => $q->where('name', 'ilike', $like))
                    ->orWhereHas('employee', fn ($q) => $q->where('name', 'ilike', $like)));

            // Plain digits with at most one point — `is_numeric` would let «1e5» through to bcmath.
            if (preg_match('/^\d{1,12}(\.\d{1,2})?$/', $amount) === 1) {
                $q->orWhere('amount', Money::round($amount));
            }
        });
    }
}
