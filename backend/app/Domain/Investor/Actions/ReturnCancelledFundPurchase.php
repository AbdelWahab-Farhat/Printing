<?php

declare(strict_types=1);

namespace App\Domain\Investor\Actions;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Investor\Enums\CashEntryType;
use App\Domain\Investor\Models\InvestmentCashEntry;
use App\Domain\Investor\Models\InvestorDeal;
use App\Domain\Investor\Support\FundDeal;
use App\Domain\Investor\Support\Money;
use Illuminate\Support\Facades\DB;

/**
 * An order the fund bought from was cancelled: nothing will arrive, so the fund gets back
 * everything it paid on it.
 *
 * Every standing `purchase` row of the order is reversed — the fund may have bought its lines in
 * several goes. Does nothing for an order the fund never bought from, or one already paid back, so
 * calling it twice is harmless.
 */
final class ReturnCancelledFundPurchase
{
    public function __construct(private readonly RecordCashEntry $cash) {}

    /** What came back, in dinars. */
    public function __invoke(int $purchaseOrderId, string $reason, ?int $actorId): string
    {
        return DB::transaction(function () use ($purchaseOrderId, $reason, $actorId): string {
            InvestorDeal::query()->where('code', FundDeal::CODE)->lockForUpdate()->first();

            $total = '0';

            $standing = InvestmentCashEntry::query()
                ->where('type', CashEntryType::Purchase->value)
                ->where('source_type', AuditSubject::PurchaseOrder->value)
                ->where('source_id', $purchaseOrderId)
                ->whereDoesntHave('reversedBy')
                ->orderBy('id')
                ->get();

            foreach ($standing as $entry) {
                $this->cash->reverse($entry, $actorId, $reason);
                $total = bcadd($total, (string) $entry->amount, 2);
            }

            return Money::round($total);
        });
    }
}
