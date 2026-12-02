<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Enums;

/**
 * What a person did by hand on the treasury screen — or, for `settlement`, what «تم التسوية» did.
 *
 * Each maps onto one movement kind; a transfer and a settlement write two movements under the
 * one operation, which is what lets a transfer be found again as a single transfer.
 */
enum OperationType: string
{
    case Opening = 'opening';
    case Deposit = 'deposit';
    case Withdrawal = 'withdrawal';
    case Expense = 'expense';
    case Transfer = 'transfer';
    case Adjustment = 'adjustment';
    case Settlement = 'settlement';

    /**
     * «مستحق موظف» — مصروفٌ على «أرصدة محافظ الموظفين» تكتبه المحفظة. شكلُ المصروف وحركتُه، لكنه
     * لا يُكتب ولا يُعكس باليد: عكسٌ من شاشة الحسابات يترك سطر المحفظة قائماً. EMPLOYEE-WALLET-DESIGN §٤.
     */
    case WalletExpense = 'wallet_expense';

    /**
     * «صرف عملة» — dinars changed into dollars or back, between two accounts of different
     * currencies. The one operation with two amounts: `amount` left, `counter_amount` arrived,
     * and `rate` is dinars per dollar. USD-ACCOUNTS §٣.
     */
    case Exchange = 'exchange';

    /**
     * The four receivable operations — TREASURY-DESIGN §٢٦. The balance's sign says whether a
     * transfer lends or repays, so there is no separate button for either; the reason is kept.
     *
     * «استلام منهم»: money arrives from the party. Out of the receivable, into a money account.
     */
    case ReceivableReceipt = 'receivable_receipt';

    /** «تحويل إليهم»: money goes to the party. Out of a money account, into the receivable. */
    case ReceivablePayment = 'receivable_payment';

    /**
     * «تسجيل دين لنا»: the party owes us more, and no money moved. Into the receivable, against
     * another receivable or an income category.
     */
    case ReceivableCharge = 'receivable_charge';

    /**
     * «تسجيل دين علينا»: we owe the party more, and no money moved. Out of the receivable, against
     * another receivable or an expense category (an expense bought on credit).
     */
    case ReceivableCredit = 'receivable_credit';

    /**
     * «تصحيح حركة مالية»: money recorded in one of our accounts really reached a party — a
     * deposit paid to a partner but entered in our bank. Out of the money account, into the
     * party's receivable, pointing at the movement it corrects. Not a loan and not an expense.
     */
    case Reclassification = 'reclassification';

    public function label(): string
    {
        return match ($this) {
            self::Opening => 'رصيد افتتاحي',
            self::Deposit => 'إيداع',
            self::Withdrawal => 'سحب',
            self::Expense => 'مصروف',
            self::Transfer => 'تحويل',
            self::Adjustment => 'جرد الحساب',
            self::Settlement => 'تسوية طلبية',
            self::WalletExpense => 'مستحق موظف',
            self::Exchange => 'صرف عملة',
            self::ReceivableReceipt => 'استلام منهم',
            self::ReceivablePayment => 'تحويل إليهم',
            self::ReceivableCharge => 'تسجيل دين لنا',
            self::ReceivableCredit => 'تسجيل دين علينا',
            self::Reclassification => 'تصحيح حركة مالية',
        };
    }

    public function movementKind(): MovementKind
    {
        return match ($this) {
            self::Opening => MovementKind::Opening,
            self::Deposit => MovementKind::Deposit,
            self::Withdrawal => MovementKind::Withdrawal,
            self::Expense => MovementKind::Expense,
            self::Transfer => MovementKind::Transfer,
            self::Adjustment => MovementKind::Adjustment,
            self::Settlement => MovementKind::Settlement,
            self::WalletExpense => MovementKind::Expense,
            self::Exchange => MovementKind::Exchange,
            self::ReceivableReceipt => MovementKind::ReceivableReceipt,
            self::ReceivablePayment => MovementKind::ReceivablePayment,
            self::ReceivableCharge => MovementKind::ReceivableCharge,
            self::ReceivableCredit => MovementKind::ReceivableCredit,
            self::Reclassification => MovementKind::Reclassification,
        };
    }

    /**
     * The types a person records on the treasury screen. A settlement is written by «تم التسوية».
     *
     * @return list<self>
     */
    public static function recordable(): array
    {
        return [
            self::Opening, self::Deposit, self::Withdrawal, self::Expense, self::Transfer, self::Exchange, self::Adjustment,
            ...self::receivable(),
        ];
    }

    /**
     * The operations that only a receivable takes, behind `treasury.receivables`.
     *
     * @return list<self>
     */
    public static function receivable(): array
    {
        return [self::ReceivableReceipt, self::ReceivablePayment, self::ReceivableCharge, self::ReceivableCredit, self::Reclassification];
    }

    public function isReceivable(): bool
    {
        return in_array($this, self::receivable(), true);
    }

    /**
     * Whether the reason is mandatory — money leaving by hand, a count that disagreed, and every
     * receivable operation, whose reason is what the statement is read for.
     */
    public function requiresNotes(): bool
    {
        return $this === self::Withdrawal || $this === self::Adjustment || $this->isReceivable();
    }

    /**
     * Whether it can be undone by a reversing operation.
     *
     * An opening cannot: a wrong count is corrected by «جرد الحساب», which says so in the ledger.
     * A settlement is undone by un-settling the order, not from this screen.
     * ومستحقُّ الموظف يُعكس من شاشة المحفظة، فيُعكس سطرها معه.
     */
    public function isReversibleByHand(): bool
    {
        return $this !== self::Opening && $this !== self::Settlement && $this !== self::WalletExpense;
    }
}
