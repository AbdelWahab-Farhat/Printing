<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Enums;

enum VendorPaymentType: string
{
    case Payment = 'payment';
    case Reversal = 'reversal';
    case OpeningDebt = 'opening_debt';

    /** «خصم من المورد» — the vendor knocked something off what is owed: a short delivery, a discount. */
    case Credit = 'credit';

    /** «مرتجع للمورد» — written by a purchase return: lowers what is owed, no money moves. */
    case Return = 'return';

    /** «استرداد من المورد» — the vendor's cash coming back into a drawer. */
    case Refund = 'refund';

    public function label(): string
    {
        return match ($this) {
            self::Payment => 'دفعة',
            self::Reversal => 'إلغاء قيد',
            self::OpeningDebt => 'دَين افتتاحي',
            self::Credit => 'خصم من المورد',
            self::Return => 'مرتجع للمورد',
            self::Refund => 'استرداد من المورد',
        };
    }

    /** Whether money crosses a drawer: a payment goes out, a refund comes in. The rest only change what is owed. */
    public function movesMoney(): bool
    {
        return $this === self::Payment || $this === self::Refund;
    }

    /** Whether a purchase return writes this row itself, so nobody records or reverses it by hand. */
    public function isWrittenBySystem(): bool
    {
        return $this === self::Return;
    }

    /** What this row does to the amount still owed: a payment or a credit lowers it, a debt raises it. */
    public function owedSign(): int
    {
        return match ($this) {
            self::Payment, self::Credit, self::Return => -1,
            self::OpeningDebt, self::Refund => 1,
            // A reversal undoes whichever row it names; the summary reads that row's sign.
            self::Reversal => 0,
        };
    }
}
