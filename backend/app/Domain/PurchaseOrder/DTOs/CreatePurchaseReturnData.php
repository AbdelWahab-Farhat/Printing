<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\DTOs;

use App\Domain\Order\Enums\PaymentMethod;
use App\Domain\PurchaseOrder\Enums\ReturnLossBearer;
use App\Domain\PurchaseOrder\Enums\ReturnRefundMode;
use App\Domain\PurchaseOrder\Support\Money;
use Illuminate\Support\Carbon;

/**
 * What the sheet «مرتجع للمورد» sends: the goods that leave one warehouse and how the money side
 * is worked out. PURCHASE-ORDER-RETURNS.md §6.
 */
final readonly class CreatePurchaseReturnData
{
    /**
     * @param  array<int, string>  $lines  Order line id => quantity to hand back, three places.
     */
    public function __construct(
        public int $warehouseId,
        public array $lines,
        public ReturnRefundMode $mode,
        /** Only read when the mode is `custom`. */
        public ?string $amount,
        public string $reason,
        public Carbon $returnedAt,
        /** Stamped from the authenticated user, never read from the payload. */
        public int $recordedBy,
        public ?string $clientToken,
        /** Set when the vendor's cash comes back in the same step; null leaves it for later. */
        public ?ReturnCashRefund $cashRefund = null,
        /** Who takes the loss on the fund's lines. Means nothing on a return without any. */
        public ReturnLossBearer $lossBorneBy = ReturnLossBearer::Fund,
    ) {}

    /**
     * @param  array<string, mixed>  $validated
     */
    public static function fromArray(array $validated, int $actorId): self
    {
        $lines = [];

        foreach ((array) $validated['lines'] as $line) {
            $id = (int) $line['purchase_order_item_id'];
            // The same line sent twice is one line of the sum.
            $lines[$id] = bcadd($lines[$id] ?? '0', (string) $line['quantity'], 3);
        }

        $mode = ReturnRefundMode::from((string) $validated['refund_mode']);
        $returnedAt = isset($validated['returned_at']) ? Carbon::parse((string) $validated['returned_at']) : now();

        return new self(
            warehouseId: (int) $validated['warehouse_id'],
            lines: $lines,
            mode: $mode,
            amount: $mode === ReturnRefundMode::Custom && isset($validated['amount']) ? (string) $validated['amount'] : null,
            reason: trim((string) $validated['reason']),
            returnedAt: $returnedAt,
            recordedBy: $actorId,
            clientToken: isset($validated['client_token']) ? (string) $validated['client_token'] : null,
            cashRefund: self::cashRefundFrom($validated['cash_refund'] ?? null),
            lossBorneBy: isset($validated['loss_borne_by'])
                ? ReturnLossBearer::from((string) $validated['loss_borne_by'])
                : ReturnLossBearer::Fund,
        );
    }

    private static function cashRefundFrom(mixed $cash): ?ReturnCashRefund
    {
        if (! is_array($cash)) {
            return null;
        }

        $reference = isset($cash['reference']) ? trim((string) $cash['reference']) : '';

        return new ReturnCashRefund(
            method: PaymentMethod::from((string) $cash['method']),
            treasuryAccountId: (int) $cash['treasury_account_id'],
            amount: Money::round((string) $cash['amount']),
            reference: $reference === '' ? null : $reference,
        );
    }
}
