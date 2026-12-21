<?php

declare(strict_types=1);

namespace App\Domain\Investor\Actions;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Investor\Enums\CashEntryType;
use App\Domain\Investor\Exceptions\FundHasNotGotTheCash;
use App\Domain\Investor\Models\InvestmentCashEntry;
use App\Domain\Investor\Models\InvestorDeal;
use App\Domain\Investor\Models\InvestorDealExpense;
use App\Domain\Investor\Queries\FundCash;
use App\Domain\Investor\Support\FundDeal;
use App\Domain\Investor\Support\Money;
use DateTimeInterface;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * The fund's goods went back to the vendor: their money goes back into the fund's cash.
 *
 * The vendor deals with the company alone, so the company pays the fund the day the return is
 * recorded, whether or not the vendor has handed anything over yet — the fund paid the company in
 * full up front, and waiting for the vendor is the company's risk.
 *
 * Two rows on one source, the return: the refund on the fund's lines (sequence 1), and — only when
 * the company takes the loss — what the refund fell short of their cost (sequence 2). A zero
 * amount writes no row. The figures are the caller's; this knows nothing of lines or rates.
 *
 * {@see undo()} takes both back out, and is refused when the fund has spent the money since: its
 * cash never goes below zero.
 *
 * Docs/purchase-orders/PURCHASE-ORDER-RETURNS.md, "Fund lines".
 */
final class RecordFundVendorReturn
{
    public function __construct(
        private readonly RecordCashEntry $cash,
        private readonly FundCash $fundCash,
    ) {}

    public function __invoke(
        int $returnId,
        string $refund,
        string $coveredByCompany,
        DateTimeInterface $returnedAt,
        string $notes,
        ?int $actorId,
    ): void {
        DB::transaction(function () use ($returnId, $refund, $coveredByCompany, $returnedAt, $notes, $actorId): void {
            $this->lockTheFund();

            // The day in Libya: a return recorded after midnight there is still yesterday in UTC.
            $day = Carbon::instance($returnedAt)->setTimezone((string) config('app.business_timezone', 'Africa/Tripoli'));

            $rows = [
                1 => [CashEntryType::VendorReturn, $refund],
                2 => [CashEntryType::ReturnLossByCompany, $coveredByCompany],
            ];

            foreach ($rows as $sequence => [$type, $amount]) {
                if (! Money::isPositive($amount)) {
                    continue;
                }

                ($this->cash)(
                    type: $type,
                    amount: $amount,
                    sourceType: AuditSubject::PurchaseOrderReturn->value,
                    sourceId: $returnId,
                    actorId: $actorId,
                    // The day chosen, at the hour it was recorded: a return made today sorts after
                    // the purchases made earlier today.
                    occurredAt: InvestorDealExpense::momentFor($day, now()),
                    sourceSequence: $sequence,
                    notes: $notes,
                );
            }
        });
    }

    /**
     * The return was undone: whatever it brought the fund goes back to the company. Does nothing
     * for a return that brought it nothing.
     *
     * @throws FundHasNotGotTheCash
     */
    public function undo(int $returnId, string $reason, ?int $actorId): void
    {
        DB::transaction(function () use ($returnId, $reason, $actorId): void {
            $this->lockTheFund();

            $standing = InvestmentCashEntry::query()
                ->where('source_type', AuditSubject::PurchaseOrderReturn->value)
                ->where('source_id', $returnId)
                ->whereDoesntHave('reversedBy')
                ->orderBy('id')
                ->get();

            if ($standing->isEmpty()) {
                return;
            }

            $amount = Money::sum(...$standing->map(fn (InvestmentCashEntry $entry): string => (string) $entry->amount)->all());
            $available = ($this->fundCash)();

            if (bccomp($amount, $available, 2) > 0) {
                throw FundHasNotGotTheCash::make($amount, $available);
            }

            foreach ($standing as $entry) {
                $this->cash->reverse($entry, $actorId, $reason);
            }
        });
    }

    private function lockTheFund(): void
    {
        InvestorDeal::query()->where('code', FundDeal::CODE)->lockForUpdate()->firstOrFail();
    }
}
