<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Actions;

use App\Domain\Identity\Models\User;
use App\Domain\Inventory\DTOs\StockMovementData;
use App\Domain\Inventory\InventoryService;
use App\Domain\Inventory\Models\StockBatchConsumption;
use App\Domain\Investor\InvestorService;
use App\Domain\PurchaseOrder\DTOs\CreatePurchaseReturnData;
use App\Domain\PurchaseOrder\DTOs\ReturnCashRefund;
use App\Domain\PurchaseOrder\DTOs\VendorPaymentData;
use App\Domain\PurchaseOrder\Enums\PurchaseOrderStatus;
use App\Domain\PurchaseOrder\Enums\ReturnLossBearer;
use App\Domain\PurchaseOrder\Enums\ReturnRefundMode;
use App\Domain\PurchaseOrder\Enums\VendorPaymentType;
use App\Domain\PurchaseOrder\Exceptions\PurchaseReturnRefused;
use App\Domain\PurchaseOrder\Models\PurchaseOrder;
use App\Domain\PurchaseOrder\Models\PurchaseOrderReturn;
use App\Domain\PurchaseOrder\Models\PurchaseOrderReturnItem;
use App\Domain\PurchaseOrder\Models\VendorPayment;
use App\Domain\PurchaseOrder\Queries\PurchaseOrderReturnables;
use App\Domain\PurchaseOrder\Queries\VendorPaymentSummary;
use App\Domain\PurchaseOrder\Support\LargestRemainder;
use App\Domain\PurchaseOrder\Support\Money;
use App\Domain\PurchaseOrder\Support\UnbilledGoods;
use App\Domain\Treasury\TreasuryService;
use App\Domain\Vendor\Models\StockArrival;
use App\Domain\Vendor\Models\Vendor;
use Illuminate\Support\Facades\DB;

/**
 * Hands received goods back to the vendor and settles the money. PURCHASE-ORDER-RETURNS.md.
 *
 * **One transaction, the order row locked first.** What may still go back is read under that
 * lock, so two returns on the last units cannot both pass: the second finds the layers already
 * drawn and is refused. A double tap is answered before and again under the lock by its
 * `client_token`.
 *
 * **The server prices the return.** `item_price` and `with_cost_share` are worked out here from
 * the order's own figures; only `custom` takes a number from the caller, and never above what
 * the lines are worth with their share of the vendor's bill. The whole refund is then held under
 * what the order still owes on its bill — a return never takes back more than was billed. Units
 * the vendor sent beyond the bill go back first and bring nothing ({@see UnbilledGoods}).
 *
 * **Stock leaves at layer cost**, drawn from the arrival's own layers by a `purchase_return`
 * movement per line; the refund is what the vendor gives back. The gap is `lost_value`, in
 * dinars, less the units that were never billed: nobody paid for those. A refund above zero
 * lowers what is owed through a `return` row on the vendor's payable — no money moves, unless
 * the request carries `cash_refund`: then the vendor's cash comes into the named drawer as a
 * `refund` row in the same transaction, so a refused refund leaves no return behind.
 *
 * **The fund's lines pay the fund.** Their part of the refund goes back into the fund's cash in the
 * same transaction, at the rate the fund bought at; and when the request puts the loss on the
 * company, so does what the refund fell short of their cost.
 *
 * @throws PurchaseReturnRefused
 */
final class CreatePurchaseReturn
{
    public function __construct(
        private readonly InventoryService $inventory,
        private readonly TreasuryService $treasury,
        private readonly PurchaseOrderReturnables $returnables,
        private readonly PostVendorPaymentToPayable $postToPayable,
        private readonly VendorPaymentSummary $summary,
        private readonly RecordVendorPayment $recordPayment,
        private readonly InvestorService $investors,
    ) {}

    public function __invoke(PurchaseOrder $order, CreatePurchaseReturnData $data): PurchaseOrderReturn
    {
        if (($sent = $this->alreadySent($order, $data->clientToken)) !== null) {
            return $sent;
        }

        // A counted month stays counted.
        $this->treasury->guardNotLocked($data->returnedAt, 'returned_at');

        return DB::transaction(function () use ($order, $data): PurchaseOrderReturn {
            // The vendor first, then the order: the codebase's lock order (CountOldOrderAsDebt).
            // Credits and payments serialise on the vendor alone, so holding it while the cap is
            // read keeps a credit racing a return from together passing what the order billed.
            $vendor = Vendor::query()->whereKey($order->vendor_id)->lockForUpdate()->firstOrFail();
            $locked = PurchaseOrder::query()->whereKey($order->getKey())->lockForUpdate()->firstOrFail();

            if (($sent = $this->alreadySent($locked, $data->clientToken)) !== null) {
                return $sent;
            }

            if ($locked->status !== PurchaseOrderStatus::Completed) {
                throw PurchaseReturnRefused::notReceived();
            }

            if ($locked->predates_treasury) {
                throw PurchaseReturnRefused::predatesTreasury();
            }

            $parts = $this->checkedLines($locked, $data);
            $unbilled = UnbilledGoods::leftOn($locked)->within($parts);
            $refunds = $this->refunds($locked, $data, $parts, $unbilled);
            $arrivalMovements = $this->arrivalMovements($locked);

            $return = new PurchaseOrderReturn;
            $return->purchase_order_id = $locked->getKey();
            $return->warehouse_id = $data->warehouseId;
            $return->currency = $locked->currency;
            $return->refund_mode = $data->mode;
            $return->refund_amount = Money::sum(...array_values($refunds));
            $return->stock_value = '0.00';
            $return->lost_value = '0.00';
            $return->rate = $locked->isDollar() ? (string) $locked->arrival_rate : null;
            $return->reason = $data->reason;
            $return->returned_at = $data->returnedAt;
            $return->recorded_by = $data->recordedBy;
            $return->client_token = $data->clientToken;
            $return->save();

            $stockValue = '0';
            $fundStockValue = '0';
            $fundRefund = '0';
            $fundUnbilled = '0';

            foreach ($parts as $itemId => $part) {
                $movement = $this->inventory->recordMovement(StockMovementData::purchaseReturn(
                    $part['stock_item_id'],
                    $data->warehouseId,
                    $part['quantity'],
                    $arrivalMovements[$part['stock_item_id']],
                    (int) $return->getKey(),
                    $data->recordedBy,
                ));

                $lineValue = Money::round((string) StockBatchConsumption::query()
                    ->where('stock_movement_id', $movement->getKey())
                    ->sum('total_cost'));

                $line = new PurchaseOrderReturnItem;
                $line->purchase_order_return_id = $return->getKey();
                $line->purchase_order_item_id = $itemId;
                $line->stock_item_id = $part['stock_item_id'];
                $line->quantity = $part['quantity'];
                $line->unit_price = $part['unit_price'];
                $line->unit_cost_share = $part['unit_cost_share'];
                $line->refund_amount = $refunds[$itemId];
                $line->stock_value = $lineValue;
                $line->arrival_movement_id = $arrivalMovements[$part['stock_item_id']];
                $line->stock_movement_id = $movement->getKey();
                $line->save();

                $stockValue = bcadd($stockValue, $lineValue, 2);

                if ($part['is_fund_line']) {
                    $fundStockValue = bcadd($fundStockValue, $lineValue, 2);
                    $fundRefund = bcadd($fundRefund, $refunds[$itemId], 2);
                    $fundUnbilled = bcadd($fundUnbilled, $unbilled[$itemId], 2);
                }
            }

            $hasFundLines = in_array(true, array_column($parts, 'is_fund_line'), true);

            // The refund is in the order's currency; what the shelf lost is in dinars. The fund's
            // goods opened at the rate it bought at, the company's at the arrival's.
            $fundRate = $locked->funding_rate ?? $locked->arrival_rate;
            $companyRefund = bcsub((string) $return->refund_amount, $fundRefund, 2);
            $companyUnbilled = bcsub(Money::sum(...array_values($unbilled)), $fundUnbilled, 2);
            $fundRefund = $this->inDinars($locked, $fundRefund, $fundRate);
            $refundInDinars = bcadd($this->inDinars($locked, $companyRefund, $locked->arrival_rate), $fundRefund, 2);

            // Units nobody was billed for left at a cost nobody paid: that part is no loss.
            $fundUnbilled = $this->inDinars($locked, $fundUnbilled, $fundRate);
            $unbilledInDinars = bcadd($this->inDinars($locked, $companyUnbilled, $locked->arrival_rate), $fundUnbilled, 2);
            $fundLoss = bcsub(bcsub($fundStockValue, $fundUnbilled, 2), $fundRefund, 2);

            $return->stock_value = $stockValue;
            $return->lost_value = bcsub(bcsub($stockValue, $unbilledInDinars, 2), $refundInDinars, 2);
            $return->loss_borne_by = $hasFundLines ? $data->lossBorneBy : null;
            $return->fund_lost_value = $hasFundLines ? $fundLoss : null;
            $return->save();

            if ($hasFundLines) {
                $this->payTheFund($return, $fundStockValue, $fundRefund, $fundLoss, $data);
            }

            if (bccomp((string) $return->refund_amount, '0', 2) > 0) {
                $this->lowerTheDebt($locked, $vendor, $return, $data);
            }

            if ($data->cashRefund !== null) {
                $this->takeTheCash($locked, $vendor, $data->cashRefund, $data);
            }

            return $return;
        });
    }

    private function inDinars(PurchaseOrder $order, string $amount, mixed $rate): string
    {
        return $order->isDollar() ? Money::round(bcmul($amount, (string) $rate, 8)) : $amount;
    }

    /** The fund's part of the refund into its cash, and the loss with it when the company takes it. */
    private function payTheFund(PurchaseOrderReturn $return, string $stockValue, string $refund, string $loss, CreatePurchaseReturnData $data): void
    {
        $lost = bccomp($loss, '0', 2) > 0;
        $onCompany = $lost && $data->lossBorneBy === ReturnLossBearer::Company;

        $notes = "بضاعة بتكلفة {$stockValue} د.ل";

        if ($lost) {
            $notes .= $onCompany ? " — خسارة على الشركة {$loss} د.ل" : " — خسارة على الصندوق {$loss} د.ل";
        }

        $this->investors->recordFundVendorReturn(
            (int) $return->getKey(),
            $refund,
            $onCompany ? $loss : '0.00',
            $data->returnedAt,
            $notes,
            $data->recordedBy,
        );
    }

    private function alreadySent(PurchaseOrder $order, ?string $clientToken): ?PurchaseOrderReturn
    {
        return $clientToken === null ? null : PurchaseOrderReturn::query()
            ->where('purchase_order_id', $order->getKey())
            ->where('client_token', $clientToken)
            ->first();
    }

    /**
     * Every asked line, checked against what is still on the shelf under the lock.
     *
     * @return array<int, array{stock_item_id: int, quantity: string, unit_price: string, unit_cost_share: string, is_fund_line: bool}>
     *
     * @throws PurchaseReturnRefused
     */
    private function checkedLines(PurchaseOrder $order, CreatePurchaseReturnData $data): array
    {
        $available = $this->returnables->linesIn($order, $data->warehouseId);
        $items = $order->items()->with('stockItem')->get()->keyBy(fn ($item) => (int) $item->getKey());
        $parts = [];

        foreach ($data->lines as $itemId => $quantity) {
            if (bccomp($quantity, '0', 3) <= 0) {
                continue;
            }

            $item = $items[$itemId] ?? throw PurchaseReturnRefused::lineNotOnOrder($itemId);
            $name = $item->stockItem?->displayName() ?? "#{$item->stock_item_id}";
            $line = $available[$itemId] ?? null;

            if ($line === null) {
                throw PurchaseReturnRefused::moreThanOnShelf($name, '0.000');
            }

            if ($line['is_funded']) {
                throw PurchaseReturnRefused::lineFunded($name);
            }

            if (bccomp($quantity, $line['returnable_quantity'], 3) > 0) {
                throw PurchaseReturnRefused::moreThanOnShelf($name, $line['returnable_quantity']);
            }

            $parts[$itemId] = [
                'stock_item_id' => $line['stock_item_id'],
                'quantity' => $quantity,
                'unit_price' => $line['unit_price'],
                'unit_cost_share' => $line['unit_cost_share'],
                'is_fund_line' => $line['is_fund_line'],
            ];
        }

        if ($parts === []) {
            throw PurchaseReturnRefused::nothingToReturn();
        }

        return $parts;
    }

    /**
     * Each line's part of the refund, in the order's currency, adding up to the whole exactly.
     *
     * @param  array<int, array{stock_item_id: int, quantity: string, unit_price: string, unit_cost_share: string, is_fund_line: bool}>  $parts
     * @param  array<int, string>  $unbilled  What each line holds that was never billed, in money.
     * @return array<int, string>
     *
     * @throws PurchaseReturnRefused
     */
    private function refunds(PurchaseOrder $order, CreatePurchaseReturnData $data, array $parts, array $unbilled): array
    {
        $atItemPrice = [];
        $withShare = [];

        foreach ($parts as $itemId => $part) {
            $price = $part['unit_price'];
            $priceAndShare = bcadd($price, $part['unit_cost_share'], 8);

            $atItemPrice[$itemId] = bcsub(Money::round(bcmul($part['quantity'], $price, 11)), $unbilled[$itemId], 2);
            $withShare[$itemId] = bcsub(Money::round(bcmul($part['quantity'], $priceAndShare, 11)), $unbilled[$itemId], 2);
        }

        $cap = $this->returnables->refundCap($order);

        if ($data->mode === ReturnRefundMode::Custom) {
            $amount = Money::round((string) $data->amount);
            $worth = Money::sum(...array_values($withShare));

            if (bccomp($amount, $worth, 2) > 0) {
                throw PurchaseReturnRefused::amountAboveCap($worth);
            }

            if (bccomp($amount, $cap, 2) > 0) {
                throw PurchaseReturnRefused::amountAboveCap($cap);
            }

            return LargestRemainder::splitMoney($amount, $withShare);
        }

        $lines = $data->mode === ReturnRefundMode::WithCostShare ? $withShare : $atItemPrice;
        $total = Money::sum(...array_values($lines));

        // Never more than the bill still owes: the whole refund comes down to the cap, and each
        // line keeps its share of what is left.
        return bccomp($total, $cap, 2) > 0 ? LargestRemainder::splitMoney($cap, $lines) : $lines;
    }

    /**
     * The `purchase_arrival` movement each stock item came in on — whose layers a return draws.
     *
     * @return array<int, int>
     */
    private function arrivalMovements(PurchaseOrder $order): array
    {
        $byItem = [];

        $order->stockArrivals()->whereNull('reversed_at')->with('items')->get()
            ->each(function (StockArrival $arrival) use (&$byItem): void {
                foreach ($arrival->items as $item) {
                    if ($item->stock_movement_id !== null) {
                        $byItem[(int) $item->stock_item_id] ??= (int) $item->stock_movement_id;
                    }
                }
            });

        return $byItem;
    }

    /** The `return` row and its posting on the vendor's payable: what is owed goes down. */
    private function lowerTheDebt(PurchaseOrder $order, Vendor $vendor, PurchaseOrderReturn $return, CreatePurchaseReturnData $data): void
    {
        $payment = new VendorPayment([
            'amount' => (string) $return->refund_amount,
            'paid_at' => $data->returnedAt,
            'notes' => $data->reason,
        ]);
        $payment->vendor_id = $vendor->getKey();
        $payment->purchase_order_id = $order->getKey();
        $payment->purchase_order_return_id = $return->getKey();
        $payment->type = VendorPaymentType::Return;
        $payment->currency = $order->currency;
        $payment->recorded_by = $data->recordedBy;
        $payment->save();
        $payment->setRelation('vendor', $vendor);

        // One definition of how a `return` row lands on the payable.
        ($this->postToPayable)($payment);
    }

    /**
     * The vendor's cash taken in with the return, as one `refund` row through the same action as
     * «تسجيل استرداد». The drawer and the amount are checked here first, so a refusal names the
     * sheet's own fields; `RecordVendorPayment` then holds its own guards as for any refund. No
     * client token of its own: a repeated return answers before reaching this point.
     *
     * @throws PurchaseReturnRefused
     */
    private function takeTheCash(PurchaseOrder $order, Vendor $vendor, ReturnCashRefund $cash, CreatePurchaseReturnData $data): void
    {
        $this->treasury->accountFor(
            $cash->method->value,
            $data->recordedBy,
            $cash->treasuryAccountId,
            incoming: true,
            field: 'cash_refund.treasury_account_id',
            currency: $order->currency,
        );

        $due = $this->summary->forPurchaseOrder($order)['refund_due'];

        if (bccomp($cash->amount, $due, 2) > 0) {
            throw PurchaseReturnRefused::cashRefundExceedsDue($due);
        }

        ($this->recordPayment)($vendor, new VendorPaymentData(
            type: VendorPaymentType::Refund,
            amount: $cash->amount,
            method: $cash->method,
            purchaseOrderId: (int) $order->getKey(),
            treasuryAccountId: $cash->treasuryAccountId,
            reference: $cash->reference,
            paidAt: $data->returnedAt,
            notes: $data->reason,
            currency: $order->currency,
        ), User::query()->findOrFail($data->recordedBy));
    }
}
