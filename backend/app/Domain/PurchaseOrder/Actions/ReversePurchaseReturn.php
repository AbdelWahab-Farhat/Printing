<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Actions;

use App\Domain\Inventory\DTOs\StockMovementData;
use App\Domain\Inventory\InventoryService;
use App\Domain\Investor\InvestorService;
use App\Domain\PurchaseOrder\Enums\VendorPaymentType;
use App\Domain\PurchaseOrder\Exceptions\PurchaseReturnRefused;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderReturn;
use App\Domain\PurchaseOrder\Models\VendorPayment;
use App\Domain\PurchaseOrder\Queries\VendorPaymentSummary;
use App\Domain\Treasury\TreasuryService;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Support\Facades\DB;

/**
 * Undoes a return to the vendor. PURCHASE-ORDER-RETURNS.md §8.
 *
 * **Stock goes back on the layers it came from**, through one `return_reversal` movement per
 * line that names the `purchase_return` movement it undoes. The vendor's `return` row is mirrored
 * by a `reversal` row and its payable posting by the treasury, so what is owed rises again.
 *
 * **Refused only while a cash refund depends on it.** Reversing raises what is owed, so a later
 * payment never blocks it; but if the vendor already handed back money that only this return made
 * due, undoing the return would leave that cash with nothing to cover it.
 *
 * **A return of the fund's goods also gives the fund's money back.** That is refused when the fund
 * has spent it since, or when a fund expense has raised the cost of those goods after they left.
 *
 * @throws PurchaseReturnRefused
 */
final class ReversePurchaseReturn
{
    public function __construct(
        private readonly InventoryService $inventory,
        private readonly TreasuryService $treasury,
        private readonly VendorPaymentSummary $summary,
        private readonly InvestorService $investors,
    ) {}

    public function __invoke(PurchaseOrder $order, PurchaseOrderReturn $return, string $reason, int $actorId): PurchaseOrderReturn
    {
        // A counted month stays counted.
        $this->treasury->guardNotLocked(now(), 'return');

        return DB::transaction(function () use ($order, $return, $reason, $actorId): PurchaseOrderReturn {
            // The vendor first, then the order, then the return: the codebase's lock order. The
            // vendor lock also serialises this against a refund being recorded, which reads what
            // is due under it.
            Vendor::query()->whereKey($order->vendor_id)->lockForUpdate()->firstOrFail();
            $lockedOrder = PurchaseOrder::query()->whereKey($order->getKey())->lockForUpdate()->firstOrFail();
            $locked = PurchaseOrderReturn::query()
                ->whereKey($return->getKey())
                ->where('purchase_order_id', $lockedOrder->getKey())
                ->lockForUpdate()
                ->firstOrFail();

            if ($locked->isReversed()) {
                throw PurchaseReturnRefused::alreadyReversed();
            }

            $this->guardNoRefundDependsOnIt($lockedOrder, $locked);

            foreach ($locked->items()->get() as $line) {
                $this->inventory->recordMovement(StockMovementData::returnReversal(
                    (int) $line->stock_item_id,
                    (int) $locked->warehouse_id,
                    (string) $line->quantity,
                    (int) $line->stock_movement_id,
                    (int) $locked->getKey(),
                    $actorId,
                ));
            }

            // Set on every return that holds the fund's goods.
            if ($locked->loss_borne_by !== null) {
                // Asked after the stock moved: those rows' locks are the ones an expense takes
                // before it lands, so none can slip in between the answer and the write.
                if ($this->investors->fundExpenseLandedAfterReturn((int) $locked->getKey())) {
                    throw PurchaseReturnRefused::expenseLandedSince();
                }

                $this->investors->undoFundVendorReturn((int) $locked->getKey(), $reason, $actorId);
            }

            $row = $locked->vendorPayment()->first();

            if ($row !== null) {
                $this->reverseVendorRow($row, $reason, $actorId);
            }

            $locked->reversed_at = now();
            $locked->reversed_by = $actorId;
            $locked->reversal_reason = $reason;
            $locked->save();

            return $locked;
        });
    }

    /**
     * Once the return is gone, a cash refund must still have something to stand on. The order's
     * remaining after the reversal is today's remaining plus this return's amount; if refunds
     * exist and that is above zero, they would be left with nothing owed back, so it is refused.
     */
    private function guardNoRefundDependsOnIt(PurchaseOrder $order, PurchaseOrderReturn $return): void
    {
        $figures = $this->summary->forPurchaseOrder($order);

        if ($figures['remaining'] === null) {
            return;
        }

        // `remaining` already counts what was refunded, so a refund stays covered while the
        // remaining after the reversal is not above zero: the vendor then still holds less than
        // the order bills, and the cash they handed back is owed back to us anyway.
        $remainingAfter = bcadd($figures['remaining'], (string) $return->refund_amount, 8);

        if (bccomp($figures['refunded'], '0', 2) > 0 && bccomp($remainingAfter, '0', 2) > 0) {
            throw PurchaseReturnRefused::refundDependsOnIt($figures['refunded']);
        }
    }

    /** The mirror of the `return` row, and the treasury's mirror of its posting. */
    private function reverseVendorRow(VendorPayment $row, string $reason, int $actorId): void
    {
        $reversal = new VendorPayment([
            'amount' => (string) $row->amount,
            'reference' => $row->reference,
            'paid_at' => now(),
            'notes' => $reason,
        ]);

        $reversal->vendor_id = $row->vendor_id;
        $reversal->purchase_order_id = $row->purchase_order_id;
        $reversal->type = VendorPaymentType::Reversal;
        $reversal->currency = $row->currency;
        $reversal->reverses_payment_id = $row->getKey();
        $reversal->recorded_by = $actorId;
        $reversal->save();

        $this->treasury->reverseSource($row->getMorphClass(), (int) $row->getKey(), $reason, $actorId);
    }
}
