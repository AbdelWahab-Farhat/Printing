<?php

declare(strict_types=1);

namespace App\Console\Commands;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Investor\Actions\ReturnCancelledFundPurchase;
use App\Domain\Investor\Enums\CashEntryType;
use App\Domain\Investor\Models\InvestmentCashEntry;
use App\Domain\PurchaseOrder\Enums\PurchaseOrderStatus;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

/**
 * Orders cancelled before cancelling paid the fund back.
 *
 * Every cancelled order that still holds a standing `purchase` row gives the fund that money back,
 * **dated today**: closed periods keep the figures they announced, and the cash is right from the
 * day of the repair. It raises the unit price for today's partners. A dry run unless `--apply` is
 * given, and running it again writes nothing twice.
 */
class ReturnCancelledFundPurchasesCommand extends Command
{
    protected $signature = 'investment:return-cancelled-purchases
                            {--apply : يكتب فعلاً؛ بدونه يعرض ما سيُكتب ولا يكتب شيئاً}';

    protected $description = 'يعيد إلى نقد الصندوق ثمنَ أوامر الشراء التي أُلغيت قبل أن يعيده الإلغاء';

    public function handle(ReturnCancelledFundPurchase $giveBack): int
    {
        $apply = (bool) $this->option('apply');

        $paid = InvestmentCashEntry::query()
            ->where('type', CashEntryType::Purchase->value)
            ->where('source_type', AuditSubject::PurchaseOrder->value)
            ->whereDoesntHave('reversedBy')
            ->groupBy('source_id')
            ->selectRaw('source_id, sum(amount) as paid')
            ->pluck('paid', 'source_id');

        $orders = DB::table('purchase_orders as po')
            ->leftJoin('vendors as v', 'v.id', '=', 'po.vendor_id')
            ->whereIn('po.id', $paid->keys()->all())
            ->where('po.status', PurchaseOrderStatus::Cancelled->value)
            ->orderBy('po.id')
            ->get(['po.id', 'v.name as vendor']);

        $rows = [];
        $total = '0';

        foreach ($orders as $order) {
            $amount = bcadd((string) $paid[$order->id], '0', 2);
            $rows[] = [$order->id, $order->vendor, $amount];
            $total = bcadd($total, $amount, 2);
        }

        if ($apply && $rows !== []) {
            DB::transaction(function () use ($orders, $giveBack): void {
                foreach ($orders as $order) {
                    $giveBack((int) $order->id, "تصحيح: أمر الشراء {$order->id} أُلغي قبل أن يعود ثمنه إلى الصندوق", null);
                }
            });
        }

        $this->info($apply ? 'عاد إلى نقد الصندوق:' : 'تجربة — لم يُكتب شيء. هذا ما سيُكتب بـ --apply:');
        $this->table(['أمر الشراء', 'المورد', 'المبلغ'], $rows);
        $this->line('المجموع: '.$total.' د.ل في '.count($rows).' أمر شراء');

        return self::SUCCESS;
    }
}
