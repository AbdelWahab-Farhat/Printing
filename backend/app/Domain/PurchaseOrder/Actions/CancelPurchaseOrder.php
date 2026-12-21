<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Actions;

use App\Domain\Investor\InvestorService;
use App\Domain\PurchaseOrder\Enums\PurchaseOrderStatus;
use App\Domain\PurchaseOrder\Exceptions\PurchaseOrderIsPaid;
use App\Domain\PurchaseOrder\Exceptions\PurchaseOrderTransitionNotAllowed;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Queries\VendorPaymentSummary;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Support\Facades\DB;

/**
 * Writes a purchase order off. Allowed from {@see PurchaseOrderStatus::New} or
 * {@see PurchaseOrderStatus::Arrived} only — a completed order has nothing left to cancel, and
 * a cancelled one already is one.
 *
 * **Its debt goes with it**, and so it may not be cancelled while anything was paid or credited
 * on it: the vendor would be left holding money the company no longer owes — «لا دفع مقدّم»,
 * TREASURY-DESIGN §٢٠. Reverse those first.
 *
 * **What the fund paid on it goes back to the fund**: nothing will arrive for that money.
 *
 * Both checks are made on the locked row. `PurchaseFromFund` locks the same row and buys only from
 * a `new` order, so a purchase and a cancellation at the same moment cannot miss each other.
 *
 * @throws PurchaseOrderTransitionNotAllowed
 * @throws PurchaseOrderIsPaid
 */
final class CancelPurchaseOrder
{
    public function __construct(
        private readonly SyncPurchaseOrderDebt $syncDebt,
        private readonly VendorPaymentSummary $payments,
        private readonly InvestorService $investors,
    ) {}

    public function __invoke(PurchaseOrder $order, ?int $actorId = null): PurchaseOrder
    {
        return DB::transaction(function () use ($order, $actorId): PurchaseOrder {
            // The vendor first, then the order: the codebase's lock order. A payment being
            // recorded holds the vendor, so it is either seen below or waits.
            Vendor::query()->whereKey($order->vendor_id)->lockForUpdate()->first();
            PurchaseOrder::query()->whereKey($order->getKey())->lockForUpdate()->firstOrFail();
            $order->refresh();

            $from = $order->status;

            if (! $from->canMoveTo(PurchaseOrderStatus::Cancelled)) {
                throw PurchaseOrderTransitionNotAllowed::make($from, PurchaseOrderStatus::Cancelled);
            }

            $settled = $this->payments->settledOn((int) $order->getKey());

            if (bccomp($settled, '0', 2) > 0) {
                throw PurchaseOrderIsPaid::cannotBeCancelled($settled);
            }

            $order->status = PurchaseOrderStatus::Cancelled;
            $order->save();

            ($this->syncDebt)($order, $actorId);

            $this->investors->returnFundPurchase((int) $order->getKey(), "إلغاء أمر الشراء {$order->getKey()}", $actorId);

            return $order;
        });
    }
}
