<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Queries;

use App\Domain\PurchaseOrder\Enums\PurchaseOrderStatus;
use App\Domain\PurchaseOrder\Enums\VendorPaymentType;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\VendorPayment;
use App\Domain\PurchaseOrder\Support\Money;
use App\Domain\Treasury\Enums\Currency;
use Illuminate\Support\Collection;

/**
 * Paid and still owed — for one purchase order, and for a vendor across all of theirs.
 *
 * **A purchase order's total here is what its vendor is owed** — `vendor_amount`: the goods plus
 * the extra costs on the vendor's bill. A cost paid from a drawer or owed to somebody else is out
 * of it (PURCHASE-ORDER-ARRIVAL-COSTS.md) — its own `expense` movement stands for it. «المدفوع»
 * is every live payment recorded against the order. An order from before the treasury (`predates_treasury`) shows what was paid
 * on it and nothing owed: its payments were never recorded, TREASURY-DESIGN §٨.
 *
 * **This is the figure the rules read** — «لا دفع مقدّم» refuses a payment or a credit above
 * it (§٢٠). The vendor's payable in the treasury mirrors it, and nothing moves that payable by
 * hand, so the two agree.
 */
final class VendorPaymentSummary
{
    /**
     * `remaining` is the total less paid, credited and returned, plus refunded — **negative** when
     * the vendor holds less than they should (a return after payment); `refund_due` is that
     * shortfall, and `payable_up_to` never goes below zero.
     *
     * @return array{currency: string, total: ?string, paid: string, credited: string, returned: string, refunded: string, remaining: ?string, refund_due: string, predates_treasury: bool, payable_up_to: ?string}
     */
    public function forPurchaseOrder(PurchaseOrder $order): array
    {
        $rows = VendorPayment::query()->where('purchase_order_id', $order->getKey())->with('reversesPayment')->get();

        $paid = $this->net($rows, VendorPaymentType::Payment);
        $credited = $this->net($rows, VendorPaymentType::Credit);
        $returned = $this->net($rows, VendorPaymentType::Return);
        $refunded = $this->net($rows, VendorPaymentType::Refund);
        $total = $order->vendor_amount === null ? null : (string) $order->vendor_amount;
        $counts = ! $order->predates_treasury && $order->status !== PurchaseOrderStatus::Cancelled && $total !== null;

        $remaining = $counts
            ? Money::round(bcadd(bcsub(bcsub(bcsub($total, $paid, 8), $credited, 8), $returned, 8), $refunded, 8))
            : null;
        $refundDue = $remaining !== null && bccomp($remaining, '0', 2) < 0 ? Money::round(bcmul($remaining, '-1', 8)) : '0.00';

        return [
            // Every figure here is in it — USD-ACCOUNTS.md §٤.
            'currency' => $order->currency->value,
            'total' => $total,
            'paid' => $paid,
            'credited' => $credited,
            'returned' => $returned,
            'refunded' => $refunded,
            'remaining' => $remaining,
            'refund_due' => $refundDue,
            'predates_treasury' => (bool) $order->predates_treasury,
            // The most one payment may be: what is left, or on an order from before the treasury
            // its total less what was paid on it since (§٢٠). Null on a cancelled order.
            'payable_up_to' => match (true) {
                $order->status === PurchaseOrderStatus::Cancelled => null,
                (bool) $order->predates_treasury => $this->leftOnOldOrder($order),
                default => $remaining !== null && bccomp($remaining, '0', 2) < 0 ? '0.00' : $remaining,
            },
        ];
    }

    /**
     * What the company owes this vendor: every live order's total, plus opening debts, less
     * everything paid and credited — on an order or not.
     *
     * **Except on an order from before the treasury.** Its total was never counted as owed, so
     * what is paid on it cannot count against the rest either: it pays that order's old debt, and
     * is reported apart as `paid_on_old_orders` (§٢٠). The vendor's payable leaves it out alike.
     *
     * **In one currency — dinars unless asked.** A dollar order's debt, and what pays it, is on
     * the vendor's dollar «علينا» (USD-ACCOUNTS.md §٤, §٦); added to the dinars it would be
     * dollars read as dinars. Every order from before the treasury is dinars.
     *
     * Returns lower it and refunds put back what a return took off, so
     * `owed = ordered + opening_debt - paid - credited - returned + refunded`.
     *
     * @return array{ordered: string, opening_debt: string, paid: string, credited: string, returned: string, refunded: string, owed: string, paid_on_old_orders: string}
     */
    public function forVendor(int $vendorId, Currency $currency = Currency::Lyd): array
    {
        $ordered = $this->ordered($vendorId, $currency);

        $rows = VendorPayment::query()
            ->where('vendor_id', $vendorId)
            ->where('currency', $currency->value)
            ->with(['reversesPayment', 'purchaseOrder'])
            ->get();

        [$old, $counted] = $rows->partition(fn (VendorPayment $row) => self::isOnAnOldOrder($row));

        $paid = $this->net($counted, VendorPaymentType::Payment);
        $credited = $this->net($counted, VendorPaymentType::Credit);
        $debt = $this->net($counted, VendorPaymentType::OpeningDebt);
        $returned = $this->net($counted, VendorPaymentType::Return);
        $refunded = $this->net($counted, VendorPaymentType::Refund);

        return [
            'ordered' => Money::round($ordered),
            'opening_debt' => $debt,
            'paid' => $paid,
            'credited' => $credited,
            'returned' => $returned,
            'refunded' => $refunded,
            'owed' => Money::round(bcadd(
                bcsub(bcsub(bcsub(bcadd($ordered, $debt, 8), $paid, 8), $credited, 8), $returned, 8),
                $refunded,
                8,
            )),
            'paid_on_old_orders' => Money::round(bcadd(
                $this->net($old, VendorPaymentType::Payment),
                $this->net($old, VendorPaymentType::Credit),
                8,
            )),
        ];
    }

    /**
     * What the company owes this vendor in dollars, on the vendor's dollar «علينا» — the same
     * figures as {@see forVendor()}, in dollars (USD-ACCOUNTS.md §٤, §٦).
     *
     * @return array{ordered: string, opening_debt: string, paid: string, credited: string, returned: string, refunded: string, owed: string, paid_on_old_orders: string}
     */
    public function dollarsForVendor(int $vendorId): array
    {
        return $this->forVendor($vendorId, Currency::Usd);
    }

    /**
     * The orders of a vendor on which the vendor still owes the company money after a return,
     * oldest first: order id to the amount due. Only orders with something due.
     *
     * @return array<int, string>
     */
    public function refundsDue(int $vendorId, Currency $currency): array
    {
        $due = [];

        PurchaseOrder::query()
            ->where('vendor_id', $vendorId)
            ->where('currency', $currency->value)
            ->where('predates_treasury', false)
            ->where('status', '<>', PurchaseOrderStatus::Cancelled->value)
            ->whereIn('id', VendorPayment::query()->select('purchase_order_id')->where('type', VendorPaymentType::Return->value))
            ->orderBy('id')
            ->get()
            ->each(function (PurchaseOrder $order) use (&$due): void {
                $amount = $this->forPurchaseOrder($order)['refund_due'];

                if (bccomp($amount, '0', 2) > 0) {
                    $due[(int) $order->getKey()] = $amount;
                }
            });

        return $due;
    }

    /** Every live order's `vendor_amount` in one currency, from the treasury on. */
    private function ordered(int $vendorId, Currency $currency): string
    {
        return (string) PurchaseOrder::query()
            ->where('vendor_id', $vendorId)
            ->where('currency', $currency->value)
            ->where('predates_treasury', false)
            ->where('status', '<>', PurchaseOrderStatus::Cancelled->value)
            ->sum('vendor_amount');
    }

    /**
     * Whether a row pays an order from before the treasury — outside what the vendor is owed,
     * and outside their payable. A reversal names the same order as the row it undoes.
     */
    public static function isOnAnOldOrder(VendorPayment $row): bool
    {
        return $row->purchase_order_id !== null
            && $row->type !== VendorPaymentType::OpeningDebt
            && (bool) $row->purchaseOrder?->predates_treasury;
    }

    /**
     * What may still be paid on an order from before the treasury: its total, less what was
     * paid and credited on it since. Nothing is known of what was paid before — the cap only
     * stops the order being paid twice over.
     */
    public function leftOnOldOrder(PurchaseOrder $order): string
    {
        $total = $order->vendor_amount === null ? '0' : (string) $order->vendor_amount;

        return Money::round(bcsub($total, $this->settledOn((int) $order->getKey()), 8));
    }

    /**
     * What has been paid and credited on one order, net of reversals — what its total may not
     * fall below, and what stops it being cancelled.
     */
    public function settledOn(int $purchaseOrderId): string
    {
        $rows = VendorPayment::query()->where('purchase_order_id', $purchaseOrderId)->with('reversesPayment')->get();

        return Money::round(bcadd(
            $this->net($rows, VendorPaymentType::Payment),
            $this->net($rows, VendorPaymentType::Credit),
            8,
        ));
    }

    /**
     * The sum of one type's rows, less the reversals of them.
     *
     * @param  Collection<int, VendorPayment>  $rows
     */
    private function net(Collection $rows, VendorPaymentType $type): string
    {
        $total = '0';

        foreach ($rows as $row) {
            if ($row->type === $type) {
                $total = bcadd($total, (string) $row->amount, 8);
            }

            if ($row->type === VendorPaymentType::Reversal && $row->reversesPayment?->type === $type) {
                $total = bcsub($total, (string) $row->amount, 8);
            }
        }

        return Money::round($total);
    }
}
