<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\PurchaseOrder\DTOs\VendorPaymentData;
use App\Domain\PurchaseOrder\Enums\PurchaseOrderStatus;
use App\Domain\PurchaseOrder\Enums\VendorPaymentType;
use App\Domain\PurchaseOrder\Exceptions\VendorPaymentRefused;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\VendorPayment;
use App\Domain\PurchaseOrder\Queries\VendorPaymentSummary;
use App\Domain\Treasury\DTOs\MovementData;
use App\Domain\Treasury\Enums\Currency;
use App\Domain\Treasury\Enums\MovementDirection;
use App\Domain\Treasury\Enums\MovementKind;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Treasury\TreasuryService;
use App\Domain\Vendor\Models\Vendor;
use App\Support\Media\StoreReceipt;
use Illuminate\Support\Facades\DB;

/**
 * Money paid to a vendor — «دفعة للمورد» — what was already owed on opening day, or what the
 * vendor knocked off — «خصم من المورد».
 *
 * **A payment is money out by hand**, so the drawer it leaves must hold it — the same guard the
 * treasury's own withdrawals keep (TREASURY-DESIGN §١٢). An opening debt and a credit move no
 * money at all: they only change what is owed.
 *
 * **Every row also lands on the vendor's payable** (§٢٠): a payment and a credit lower the debt,
 * an opening debt raises it. And **nothing is paid or credited in advance**: not more than the
 * vendor is owed, nor more than is left on the order it names. Both are read under the vendor's
 * lock, so two payments cannot each take the last of the debt.
 */
final class RecordVendorPayment
{
    public function __construct(
        private readonly TreasuryService $treasury,
        private readonly StoreReceipt $storeReceipt,
        private readonly VendorPaymentSummary $summary,
    ) {}

    public function __invoke(Vendor $vendor, VendorPaymentData $data, ?User $actor): VendorPayment
    {
        // الضغطةُ الثانية تُجاب قبل أيّ حارس: هي الدفعةُ الأولى نفسها.
        if (($sent = $this->alreadySent($vendor, $data->clientToken)) !== null) {
            return $sent;
        }

        // A counted month stays counted — «مقفل حتى تاريخ» in «إعدادات المالية».
        $this->treasury->guardNotLocked($data->paidAt);

        return DB::transaction(function () use ($vendor, $data, $actor): VendorPayment {
            $locked = Vendor::query()->whereKey($vendor->getKey())->lockForUpdate()->firstOrFail();

            // تحت قفل المورد: ضغطتان متزامنتان تمرّان هنا واحدةً بعد واحدة، ولا يُحفظ واصلٌ مرّتين.
            if (($sent = $this->alreadySent($locked, $data->clientToken)) !== null) {
                return $sent;
            }

            $order = $data->purchaseOrderId === null
                ? null
                : PurchaseOrder::query()->findOrFail($data->purchaseOrderId);

            if ($order !== null && (int) $order->vendor_id !== (int) $locked->getKey()) {
                throw VendorPaymentRefused::orderOfAnotherVendor('#'.$order->getKey());
            }

            $currency = $this->currencyOf($order, $data);

            if ($data->type === VendorPaymentType::Refund) {
                $this->guardRefund($order, $data->amount);
            } elseif ($data->type !== VendorPaymentType::OpeningDebt) {
                $this->guardNoAdvance($locked, $order, $data->amount, $currency);
            }

            $actorId = $actor?->getKey() === null ? null : (int) $actor->getKey();

            $payment = new VendorPayment([
                'amount' => $data->amount,
                'method' => $data->type->movesMoney() ? $data->method : null,
                'reference' => $data->reference,
                'paid_at' => $data->paidAt,
                'notes' => $data->notes,
            ]);

            $payment->vendor_id = $locked->getKey();
            $payment->purchase_order_id = $order?->getKey();
            $payment->type = $data->type;
            $payment->currency = $currency;
            $payment->recorded_by = $actorId;
            $payment->client_token = $data->clientToken;

            $account = null;

            if ($data->type->movesMoney()) {
                $isRefund = $data->type === VendorPaymentType::Refund;

                // A dollar debt from a named dollar account alone, a dinar one from dinars. A
                // refund is the vendor's cash coming in, so the account is one that takes money.
                $account = $this->treasury->accountFor(
                    $data->method->value,
                    $actorId,
                    $data->treasuryAccountId,
                    incoming: $isRefund,
                    currency: $currency,
                );

                // ولا قبل آخر جردٍ للدرج الذي خرجت منه — الجردُ يشهد بما كان فيه يومها.
                $this->treasury->guardAfterCheckpoint($account, $data->paidAt, 'paid_at');

                // Only money leaving a drawer needs it to hold the amount.
                if (! $isRefund) {
                    $this->treasury->guardCanSpend($account, $data->amount, actorId: $actorId);
                }

                $payment->treasury_account_id = $account->getKey();
            }

            if ($data->receipt !== null) {
                $payment->forceFill(($this->storeReceipt)("vendor-receipts/{$locked->getKey()}", $data->receipt));
            }

            $payment->save();

            $about = $order === null ? '' : " — أمر الشراء {$order->getKey()}";

            // An order from before the treasury owes nothing on the vendor's payable, so what pays
            // it leaves the drawer and stops there (§٢٠).
            if ($payment->type !== VendorPaymentType::OpeningDebt && (bool) $order?->predates_treasury) {
                if ($account !== null) {
                    $this->post($payment, $account, MovementDirection::Out, MovementKind::VendorPayment, "دفعة للمورد {$locked->name}{$about} (قبل النظام)", $actorId, null);
                }

                return $payment;
            }

            $payable = $this->treasury->payableForVendor((int) $locked->getKey(), (string) $locked->name, $currency);

            if ($account !== null) {
                $this->post(
                    $payment,
                    $account,
                    $payment->type === VendorPaymentType::Refund ? MovementDirection::In : MovementDirection::Out,
                    $payment->type === VendorPaymentType::Refund ? MovementKind::VendorRefund : MovementKind::VendorPayment,
                    $payment->type === VendorPaymentType::Refund ? "استرداد من المورد {$locked->name}{$about}" : "دفعة للمورد {$locked->name}{$about}",
                    $actorId,
                    $payable,
                );
            }

            [$direction, $kind, $notes] = match ($data->type) {
                VendorPaymentType::Payment => [MovementDirection::In, MovementKind::VendorPayment, "دفعة من «{$account?->name}»{$about}"],
                VendorPaymentType::Credit => [MovementDirection::In, MovementKind::VendorCredit, "خصم من المورد{$about}"],
                VendorPaymentType::Refund => [MovementDirection::Out, MovementKind::VendorRefund, "استرداد إلى «{$account?->name}»{$about}"],
                default => [MovementDirection::Out, MovementKind::Opening, 'دَين افتتاحي'],
            };

            $this->post($payment, $payable, $direction, $kind, $notes, $actorId, $account);

            return $payment;
        });
    }

    /**
     * The row's currency — the debt's (USD-ACCOUNTS.md §٦). On an order it is the order's, and a
     * different one sent is refused; on no order it is what was sent, dinars if nothing.
     *
     * @throws VendorPaymentRefused
     */
    private function currencyOf(?PurchaseOrder $order, VendorPaymentData $data): Currency
    {
        if ($order === null) {
            return $data->currency ?? Currency::Lyd;
        }

        if ($data->currency !== null && $data->currency !== $order->currency) {
            throw VendorPaymentRefused::notTheOrdersCurrency('#'.$order->getKey(), $order->currency->label());
        }

        return $order->currency;
    }

    private function alreadySent(Vendor $vendor, ?string $clientToken): ?VendorPayment
    {
        return $clientToken === null ? null : VendorPayment::query()
            ->where('vendor_id', $vendor->getKey())
            ->where('client_token', $clientToken)
            ->first();
    }

    /**
     * «لا دفع مقدّم» — the owner's rule (§٢٠). Not more than the vendor is owed in all, and not
     * more than is left on the order named. Nothing goes on a cancelled order.
     *
     * **An order from before the treasury is paid on its own terms**: up to its total less what
     * was paid on it since, and apart from the rest of what the vendor is owed — its debt was
     * never counted there.
     *
     * **In the row's currency**: a dollar payment against what is left in dollars, on the order
     * and on the vendor's dollar «علينا» (USD-ACCOUNTS.md §٦).
     */
    private function guardNoAdvance(Vendor $vendor, ?PurchaseOrder $order, string $amount, Currency $currency): void
    {
        if ($order !== null && $order->status === PurchaseOrderStatus::Cancelled) {
            throw VendorPaymentRefused::orderCancelled('#'.$order->getKey());
        }

        if ($order !== null && $order->predates_treasury) {
            $left = $this->summary->leftOnOldOrder($order);

            if (bccomp($amount, $left, 2) > 0) {
                throw VendorPaymentRefused::exceedsOrder('#'.$order->getKey(), $left);
            }

            return;
        }

        $figures = $order === null ? null : $this->summary->forPurchaseOrder($order);

        // A returned order the vendor still owes cash on: paying it makes no sense, the refund does.
        if ($figures !== null && bccomp($figures['refund_due'], '0', 2) > 0) {
            throw VendorPaymentRefused::refundDueOnThisOrder('#'.$order?->getKey(), $figures['refund_due']);
        }

        $remaining = $figures['remaining'] ?? null;

        if ($remaining !== null && bccomp($amount, $remaining, 2) > 0) {
            throw VendorPaymentRefused::exceedsOrder('#'.$order?->getKey(), $remaining);
        }

        $owed = $this->summary->forVendor((int) $vendor->getKey(), $currency)['owed'];

        if (bccomp($amount, $owed, 2) > 0) {
            // A refund still due on another order is what keeps the vendor-wide figure down —
            // say so, naming the oldest such order.
            $due = $this->summary->refundsDue((int) $vendor->getKey(), $currency);

            // Only when the refund is what stands between the amount and the orders: past even
            // that, the amount is simply too much.
            if ($due !== [] && bccomp($amount, bcadd($owed, $this->sum($due), 2), 2) <= 0) {
                $first = array_key_first($due);

                throw VendorPaymentRefused::refundDueFirst('#'.$first, $due[$first]);
            }

            throw VendorPaymentRefused::exceedsOwed((string) $vendor->name, $owed);
        }
    }

    /**
     * A refund names an order and is never more than that order's vendor still owes back. Read
     * under the vendor's lock, so two refunds cannot each take the last of the due.
     *
     * @throws VendorPaymentRefused
     */
    private function guardRefund(?PurchaseOrder $order, string $amount): void
    {
        if ($order === null) {
            throw VendorPaymentRefused::refundNeedsOrder();
        }

        $due = $this->summary->forPurchaseOrder($order)['refund_due'];

        if (bccomp($amount, $due, 2) > 0) {
            throw VendorPaymentRefused::refundExceedsDue('#'.$order->getKey(), $due);
        }
    }

    /** @param  array<int, string>  $amounts */
    private function sum(array $amounts): string
    {
        return array_reduce($amounts, fn (string $total, string $amount) => bcadd($total, $amount, 2), '0.00');
    }

    private function post(
        VendorPayment $payment,
        TreasuryAccount $account,
        MovementDirection $direction,
        MovementKind $kind,
        string $notes,
        ?int $actorId,
        ?TreasuryAccount $counterpart,
    ): void {
        $this->treasury->post(new MovementData(
            accountId: (int) $account->getKey(),
            direction: $direction,
            kind: $kind,
            amount: (string) $payment->amount,
            occurredAt: $payment->paid_at,
            sourceType: $payment->getMorphClass(),
            sourceId: (int) $payment->getKey(),
            notes: $notes,
            recordedBy: $actorId,
            counterpartAccountId: $counterpart === null ? null : (int) $counterpart->getKey(),
        ));
    }
}
