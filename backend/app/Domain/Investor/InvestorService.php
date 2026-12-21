<?php

declare(strict_types=1);

namespace App\Domain\Investor;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Identity\Models\User;
use App\Domain\Investor\Actions\CloseInvestorDeal;
use App\Domain\Investor\Actions\CreateInvestor;
use App\Domain\Investor\Actions\FundPurchaseOrder;
use App\Domain\Investor\Actions\PostDealEarningsForOrder;
use App\Domain\Investor\Actions\PostDealStockPurchases;
use App\Domain\Investor\Actions\RecordDealExpense;
use App\Domain\Investor\Actions\RecordFundExpense;
use App\Domain\Investor\Actions\RecordFundVendorReturn;
use App\Domain\Investor\Actions\RecordWalletEntry;
use App\Domain\Investor\Actions\ReturnCancelledFundPurchase;
use App\Domain\Investor\Actions\ReverseDealExpense;
use App\Domain\Investor\Actions\SetAutoReinvest;
use App\Domain\Investor\Actions\SetInvestorActivation;
use App\Domain\Investor\Actions\UnwindDealEarningsForOrder;
use App\Domain\Investor\Actions\UpdateInvestor;
use App\Domain\Investor\DTOs\DealExpenseData;
use App\Domain\Investor\DTOs\FundPurchaseOrderData;
use App\Domain\Investor\DTOs\InvestorData;
use App\Domain\Investor\DTOs\SupplyFunding;
use App\Domain\Investor\DTOs\WalletEntryData;
use App\Domain\Investor\Exceptions\FundHasNotGotTheCash;
use App\Domain\Investor\Models\Investor;
use App\Domain\Investor\Models\InvestorDeal;
use App\Domain\Investor\Models\InvestorDealExpense;
use App\Domain\Investor\Models\InvestorDealSupply;
use App\Domain\Investor\Models\InvestorWalletEntry;
use App\Domain\Investor\Queries\DealListQuery;
use App\Domain\Investor\Queries\DealOrdersQuery;
use App\Domain\Investor\Queries\DealStockPosition;
use App\Domain\Investor\Queries\FundCash;
use App\Domain\Investor\Queries\InvestorBalances;
use App\Domain\Investor\Queries\InvestorListQuery;
use App\Domain\Investor\Queries\OrderInvestorSharesQuery;
use App\Domain\Investor\Queries\PurchaseOrderFundingQuery;
use App\Domain\Investor\Queries\ReturnsAndGoodsExpenses;
use App\Domain\Investor\Support\FundDeal;
use App\Domain\Investor\Support\Money;
use App\Domain\Order\Events\OrderProfitUnwound;
use App\Domain\Order\Events\OrderStockDrawn;
use App\Domain\Settings\SettingsService;
use DateTimeInterface;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

/**
 * The door to everything about investors — and the only one other contexts knock on.
 *
 * **The dependency runs one way.** Investment reads Orders, Inventory and Catalog through their
 * services; none of them imports anything from here. The two places the rest of the system calls
 * in are both a single line: `ReceivePurchaseOrder` asks which deal financed a line, and
 * `ChangeOrderStatus` says that an order has been delivered. Neither knows what happens next.
 */
final class InvestorService
{
    public function __construct(
        private readonly CreateInvestor $createInvestor,
        private readonly UpdateInvestor $updateInvestor,
        private readonly SetInvestorActivation $setActivation,
        private readonly SetAutoReinvest $setAutoReinvest,
        private readonly FundPurchaseOrder $fundPurchaseOrder,
        private readonly CloseInvestorDeal $closeDeal,
        private readonly RecordWalletEntry $recordEntry,
        private readonly RecordDealExpense $recordExpense,
        private readonly RecordFundExpense $recordFundExpense,
        private readonly RecordFundVendorReturn $recordFundVendorReturn,
        private readonly ReturnsAndGoodsExpenses $returnsAndExpenses,
        private readonly ReturnCancelledFundPurchase $returnFundPurchase,
        private readonly FundDeal $fund,
        private readonly ReverseDealExpense $reverseExpense,
        private readonly PostDealEarningsForOrder $postEarnings,
        private readonly PostDealStockPurchases $postStockPurchases,
        private readonly UnwindDealEarningsForOrder $unwindEarnings,
        private readonly InvestorBalances $balances,
        private readonly InvestorListQuery $investorList,
        private readonly DealListQuery $dealList,
        private readonly DealStockPosition $stockPosition,
        private readonly DealOrdersQuery $dealOrderList,
        private readonly OrderInvestorSharesQuery $orderShares,
        private readonly PurchaseOrderFundingQuery $purchaseOrderFunding,
        private readonly SettingsService $settings,
    ) {}

    // ── people ───────────────────────────────────────────────────────────────

    public function createInvestor(InvestorData $data, ?int $actorId): Investor
    {
        return ($this->createInvestor)($data, $actorId);
    }

    public function updateInvestor(Investor $investor, InvestorData $data): Investor
    {
        return ($this->updateInvestor)($investor, $data);
    }

    public function setInvestorActivation(Investor $investor, bool $isActive): Investor
    {
        return ($this->setActivation)($investor, $isActive);
    }

    public function setAutoReinvest(Investor $investor, bool $enabled): Investor
    {
        return ($this->setAutoReinvest)($investor, $enabled);
    }

    /** The investor behind a signed-in user, or null — the whole of the portal's scoping. */
    public function investorFor(?User $user): ?Investor
    {
        if ($user === null) {
            return null;
        }

        return Investor::query()
            ->where('user_id', $user->getKey())
            ->where('is_active', true)
            ->first();
    }

    /**
     * Every account that belongs to an investor rather than to an employee.
     *
     * The set complement of {@see investorFor}, and it exists for one caller: a staff-wide
     * announcement has to reach employees and **not** the people whose money is in the stock.
     * Asked here rather than by querying `investors` from another context, because this Service
     * is the door — and because «is this account an investor?» has exactly one correct answer
     * and should have exactly one implementation of it.
     *
     * Active investors only, matching `investorFor` and `UserResource.is_investor`: a retired
     * investor whose login was never removed is an ordinary account again.
     *
     * @return list<int>
     */
    public function linkedUserIds(): array
    {
        return Investor::query()
            ->whereNotNull('user_id')
            ->where('is_active', true)
            ->pluck('user_id')
            ->map(fn ($id) => (int) $id)
            ->all();
    }

    // ── deals ────────────────────────────────────────────────────────────────

    /**
     * A purchase order becomes a funded, open deal — its lines, its claim and its money at once.
     *
     * The only way a deal is born. There is no deal assembled by hand: the fraction of the goods
     * its partners own is derived from the order's cost, and a deal without an order had nothing
     * to derive it from — the owner's word, 2026-09-05: «صفقة يدوية يجب أن لا توجد».
     */
    public function fundPurchaseOrder(int $purchaseOrderId, FundPurchaseOrderData $data, ?int $actorId): InvestorDeal
    {
        return ($this->fundPurchaseOrder)($purchaseOrderId, $data, $actorId);
    }

    public function closeDeal(InvestorDeal $deal): InvestorDeal
    {
        return ($this->closeDeal)($deal);
    }

    // ── money ────────────────────────────────────────────────────────────────

    public function recordWalletEntry(WalletEntryData $data, ?int $actorId): InvestorWalletEntry
    {
        return ($this->recordEntry)($data, $actorId);
    }

    public function recordDealExpense(InvestorDeal $deal, DealExpenseData $data, ?int $actorId): InvestorDealExpense
    {
        return ($this->recordExpense)($deal, $data, $actorId);
    }

    /** يعكس مصروفاً على صفقةٍ أو على الصندوق — {@see ReverseDealExpense}. */
    public function reverseDealExpense(
        InvestorDealExpense $expense,
        string $reason,
        ?int $actorId,
    ): InvestorDealExpense {
        return ($this->reverseExpense)($expense, $reason, $actorId);
    }

    /**
     * A cost that arrived with goods a deal bought — delivery, customs — charged to that deal
     * as its expense rather than into the goods' cost, which was agreed when it was funded
     * (PURCHASE-ORDER-ARRIVAL-COSTS.md, decision 2). The fund's goes through
     * {@see RecordFundExpense}, so its cash and the company's share move as with any fund
     * expense; any other deal's through {@see RecordDealExpense}. `$data` names the document.
     */
    public function recordSupplyExpense(int $dealId, DealExpenseData $data, ?int $actorId): InvestorDealExpense
    {
        $deal = InvestorDeal::query()->findOrFail($dealId);

        // **The fund's lands on the goods it paid to bring** (FUND-EXPENSE-ON-GOODS, decision 5);
        // an old deal has no periods to charge by, and keeps its cost agreed once.
        return $this->fund->is($deal)
            ? ($this->recordFundExpense)($data, $actorId)
            : ($this->recordExpense)($deal, $data->withoutPurchaseOrder(), $actorId);
    }

    /**
     * Reverses every standing fund expense linked to a purchase order — its receipt taken back
     * (FUND-EXPENSE-ON-GOODS, decision 8). Before the layers are withdrawn, so the cost each one
     * raised comes off the shelf while the shelf is still there. Returns how many it reversed.
     */
    public function reverseGoodsExpensesOf(int $purchaseOrderId, string $reason, ?int $actorId): int
    {
        $standing = InvestorDealExpense::query()
            ->where('purchase_order_id', $purchaseOrderId)
            ->whereNull('reverses_expense_id')
            ->whereNotIn('id', InvestorDealExpense::query()
                ->whereNotNull('reverses_expense_id')
                ->select('reverses_expense_id'))
            ->orderBy('id')
            ->get();

        foreach ($standing as $expense) {
            ($this->reverseExpense)($expense, $reason, $actorId, byHand: false);
        }

        return $standing->count();
    }

    /**
     * Reverses every standing expense a document charged — a purchase order's receipt taken
     * back. Returns how many it reversed.
     */
    public function reverseSupplyExpensesOf(string $sourceType, int $sourceId, string $reason, ?int $actorId): int
    {
        $standing = InvestorDealExpense::query()
            ->where('source_type', $sourceType)
            ->where('source_id', $sourceId)
            ->whereNull('reverses_expense_id')
            ->whereNotIn('id', InvestorDealExpense::query()
                ->whereNotNull('reverses_expense_id')
                ->select('reverses_expense_id'))
            ->orderBy('id')
            ->get();

        foreach ($standing as $expense) {
            ($this->reverseExpense)($expense, $reason, $actorId, byHand: false);
        }

        return $standing->count();
    }

    /**
     * @return array{wallet: array{capital: string, profit: string}, deals: array<int, array{capital: string, profit: string}>}
     */
    public function balancesFor(int $investorId): array
    {
        return $this->balances->forInvestor($investorId);
    }

    /**
     * The totals of a page of investors, in one query — what the register screen draws.
     *
     * @param  list<int>  $investorIds
     * @return array<int, array{capital: string, profit: string, wallet_capital: string, wallet_profit: string}>
     */
    public function balancesForMany(array $investorIds): array
    {
        return $this->balances->forInvestors($investorIds);
    }

    /**
     * «لمن المال» — every investor whose wallet still holds money the company is keeping for
     * them, and the fund's own cash. The treasury dashboard subtracts both from what the drawers
     * hold to show what is the company's (TREASURY-DESIGN §٩).
     *
     * @return array{investors: list<array{id: int, code: string, name: string, capital: string, profit: string}>, fund_cash: string}
     */
    public function moneyHeldForInvestors(): array
    {
        $investors = Investor::query()->orderBy('name')->get(['id', 'code', 'name']);
        $balances = $this->balances->forInvestors($investors->map(fn (Investor $i) => (int) $i->getKey())->all());

        $rows = [];

        foreach ($investors as $investor) {
            $balance = $balances[(int) $investor->getKey()] ?? null;

            if ($balance === null) {
                continue;
            }

            $capital = $balance['wallet_capital'];
            $profit = $balance['wallet_profit'];

            if (bccomp($capital, '0', 2) === 0 && bccomp($profit, '0', 2) === 0) {
                continue;
            }

            $rows[] = [
                'id' => (int) $investor->getKey(),
                'code' => (string) $investor->code,
                'name' => (string) $investor->name,
                'capital' => $capital,
                'profit' => $profit,
            ];
        }

        return ['investors' => $rows, 'fund_cash' => app(FundCash::class)()];
    }

    /**
     * @return array{capital: string, profit: string, per_investor: array<int, array{capital: string, profit: string}>}
     */
    public function dealBalances(int $dealId): array
    {
        return $this->balances->forDeal($dealId);
    }

    // ── the two lines the rest of the system calls ───────────────────────────

    /**
     * A set of deals as a screen holding their ids needs them: the code, and who is in each.
     *
     * For the screens that hold a deal id and cannot name it — a cost layer, a movement. They
     * live in Inventory, which must not import anything from here, so the Application layer asks
     * and hands the answer down.
     *
     * **One query for the page, two with the partners.** A layer list showing fifty batches must
     * not become fifty lookups.
     *
     * @param  list<int>  $dealIds
     * @return array<int, array{code: string, investors: list<array{investor_id: int, name: string, committed_amount: string, share_percent: string}>}>
     */
    public function dealSummaries(array $dealIds): array
    {
        if ($dealIds === []) {
            return [];
        }

        $deals = InvestorDeal::query()
            ->whereIn('id', $dealIds)
            ->with('shares.investor')
            ->get();

        $out = [];

        foreach ($deals as $deal) {
            $out[(int) $deal->getKey()] = [
                'code' => (string) $deal->code,
                'investors' => $deal->shares->map(fn ($share): array => [
                    'investor_id' => (int) $share->investor_id,
                    'name' => (string) ($share->investor?->name ?? ''),
                    'committed_amount' => (string) $share->committed_amount,
                    'share_percent' => (string) $share->share_percent,
                ])->values()->all(),
            ];
        }

        return $out;
    }

    /**
     * The investors' share of profit a new deal is born with — the company default.
     *
     * Read by the funding screen so the number is **shown** rather than left to be discovered
     * after the deal is struck. Copied onto each deal at birth and never read again for that
     * deal, so editing it tomorrow moves nothing already agreed.
     */
    public function defaultProfitSharePercent(): string
    {
        return (string) $this->settings->investorProfitSharePercent();
    }

    /**
     * The deals financing one purchase order, with their partners and percentages.
     *
     * Read by the purchase-order screen. Empty for the ordinary order the company paid for
     * itself, which is most of them.
     *
     * @return list<array<string, mixed>>
     */
    public function fundingForPurchaseOrder(int $purchaseOrderId): array
    {
        return ($this->purchaseOrderFunding)($purchaseOrderId);
    }

    /**
     * Which deal financed a line of an arriving document, and at what price it sells its plain
     * stock to the press — asked once per line at receipt.
     *
     * Null is the ordinary answer and means the company paid for it. The receiving clerk never
     * sees this question: it is answered from a claim somebody made before the goods left the
     * supplier.
     */
    public function dealForSupply(int $purchaseOrderId, int $stockItemId): ?SupplyFunding
    {
        $supply = InvestorDealSupply::query()
            ->with('deal')
            ->where('source_type', AuditSubject::PurchaseOrder->value)
            ->where('source_id', $purchaseOrderId)
            ->where('stock_item_id', $stockItemId)
            ->first();

        if ($supply === null) {
            return null;
        }

        // **The line's own price first, the deal's only as a fallback.** سعر السادة was a term
        // of a صفقة while a صفقة was one lorry; the fund is a single deal that never ends, so a
        // price on it would be one number for every material it will ever hold. The price now
        // belongs to the supply row — this purchase order's line for this shelf — and the deal's
        // column stays readable so that every صفقة funded before today prices exactly as it did.
        // A supply that names a price outranks its deal; no old deal has one.
        $price = $supply->printing_sale_price ?? $supply->deal?->printing_sale_price;

        return new SupplyFunding(
            dealId: (int) $supply->investor_deal_id,
            // Carried out with the id because the layer this answer opens must freeze both, and
            // asking twice would be two reads of one row for one decision.
            printingSalePrice: $price === null ? null : (string) $price,
        );
    }

    /** Whether a deal is the fund itself, which has a cash ledger, and not one of the older deals. */
    public function isFund(int $dealId): bool
    {
        return $this->fund->idOrNull() === $dealId;
    }

    /**
     * The fund's goods went back to the vendor — put their money back in the fund's cash.
     *
     * Called from `CreatePurchaseReturn`, inside its transaction. `$coveredByCompany` is what the
     * company adds when it takes the loss, `'0.00'` when the fund does.
     */
    public function recordFundVendorReturn(
        int $returnId,
        string $refund,
        string $coveredByCompany,
        DateTimeInterface $returnedAt,
        string $notes,
        ?int $actorId,
    ): void {
        ($this->recordFundVendorReturn)($returnId, $refund, $coveredByCompany, $returnedAt, $notes, $actorId);
    }

    /**
     * A return of the fund's goods was undone — take back out what it brought.
     *
     * @throws FundHasNotGotTheCash when the fund has spent it since
     */
    public function undoFundVendorReturn(int $returnId, string $reason, ?int $actorId): void
    {
        $this->recordFundVendorReturn->undo($returnId, $reason, $actorId);
    }

    /** Whether an expense still standing landed on the order's goods after this return. */
    public function fundExpenseLandedAfterReturn(int $returnId): bool
    {
        return $this->returnsAndExpenses->expenseLandedAfter($returnId);
    }

    /**
     * A purchase order was cancelled — give the fund back whatever it paid on it.
     *
     * Called from `CancelPurchaseOrder`, inside its transaction. Returns the amount, `'0.00'` for
     * an order the fund never bought from.
     */
    public function returnFundPurchase(int $purchaseOrderId, string $reason, ?int $actorId): string
    {
        return ($this->returnFundPurchase)($purchaseOrderId, $reason, $actorId);
    }

    /**
     * An order has become final — split what it earned among whoever financed its stock.
     *
     * Called from `ChangeOrderStatus` on the way into «تم الاستلام». Does nothing at all when the
     * order drew from no funded layer, which is the normal case.
     *
     * @return list<InvestorWalletEntry>
     */
    public function postEarningsForOrder(int $orderId): array
    {
        return ($this->postEarnings)($orderId);
    }

    /**
     * An order has been archived — take what it paid back out again.
     *
     * Called from `DeleteOrder` through {@see OrderProfitUnwound}, and not by re-running
     * {@see postEarningsForOrder()}: that road reads the order through a soft-delete-scoped
     * query and returns early on an archived one, having reversed nothing. See §٢٫١ of
     * Docs/orders/ORDER-DELETE-AND-ARCHIVE.md.
     *
     * @return list<InvestorWalletEntry> always empty; what this writes is reversals
     */
    public function unwindEarningsForOrder(int $orderId): array
    {
        return ($this->unwindEarnings)($orderId);
    }

    /**
     * A delivery was taken back — reverse what it made final, to be posted afresh on the next.
     *
     * The same reversal as {@see unwindEarningsForOrder()}, named for what happened: the order is
     * alive and going out again, and the investor's statement should not call it deleted.
     *
     * @return list<InvestorWalletEntry> always empty; what this writes is reversals
     */
    public function unwindEarningsForUndoneDelivery(int $orderId): array
    {
        return ($this->unwindEarnings)($orderId, UnwindDealEarningsForOrder::REASON_DELIVERY_UNDONE);
    }

    /**
     * The press has taken its plain material off the shelf — pay whoever sold it.
     *
     * Called from `ChangeOrderStatus` on the way into «جاهزة للطباعة» and «جاهزة», through
     * {@see OrderStockDrawn}. Does nothing at all unless a printed
     * line drew on a deal that sells to the press at سعر السادة, which is the normal case.
     *
     * @return list<InvestorWalletEntry>
     */
    public function postStockPurchasesForOrder(int $orderId): array
    {
        return ($this->postStockPurchases)($orderId);
    }

    /**
     * One further draw off the shelf — bags spoiled at the press — paid for on its own row.
     *
     * @return list<InvestorWalletEntry>
     */
    public function postStockPurchaseForMovement(int $stockMovementId): array
    {
        return $this->postStockPurchases->forMovement($stockMovementId);
    }

    /**
     * Reverse what a scrap draw paid the deals — see {@see PostDealStockPurchases::reverseForMovement()}.
     *
     * @return list<InvestorWalletEntry>
     */
    public function reverseStockPurchaseForMovement(int $stockMovementId): array
    {
        return $this->postStockPurchases->reverseForMovement($stockMovementId);
    }

    /**
     * «هذه الطلبية — من أخذ منها، وكم، وهل أخذه فعلاً» — see {@see OrderInvestorSharesQuery}.
     *
     * Empty for every order that drew on nothing but the company's own stock.
     *
     * @return list<array<string, mixed>>
     */
    public function investorSharesOfOrder(int $orderId): array
    {
        return ($this->orderShares)($orderId);
    }

    /**
     * @param  array<string, mixed>  $filters
     * @return LengthAwarePaginator<int, Investor>
     */
    public function paginateInvestors(array $filters, int $perPage = 15)
    {
        return ($this->investorList)($filters, $perPage);
    }

    /**
     * @param  array<string, mixed>  $filters
     * @return LengthAwarePaginator<int, InvestorDeal>
     */
    public function paginateDeals(array $filters, int $perPage = 15)
    {
        return ($this->dealList)($filters, $perPage);
    }

    /**
     * What a deal's goods are doing — arrived, left, sold, damaged, short.
     *
     * @return array<string, mixed>
     */
    public function dealStock(int $dealId): array
    {
        return ($this->stockPosition)($dealId);
    }

    /**
     * The orders that sold a deal's goods, and what each one earned it.
     *
     * @return LengthAwarePaginator<int, array<string, mixed>>
     */
    public function dealOrders(int $dealId, int $perPage = 15)
    {
        return ($this->dealOrderList)($dealId, $perPage);
    }

    /**
     * What this deal has made and what it stands to make — its orders' profit, in two buckets.
     *
     * `delivered` is final money; `in_flight` is a forecast over goods that are off the shelf but
     * not yet in anybody's hands. See {@see DealOrdersQuery::totals()} for why the two are never
     * one figure.
     *
     * @return array{
     *     in_flight: array{orders: int, profit: string},
     *     delivered: array{orders: int, profit: string},
     *     total: array{orders: int, profit: string}
     * }
     */
    public function dealOrdersProfit(int $dealId): array
    {
        return $this->dealOrderList->totals($dealId);
    }

    /** Rounding, exposed so a controller never reimplements it. */
    public function round(string $amount): string
    {
        return Money::round($amount);
    }
}
