<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Enums;

/**
 * Why money moved. The direction says which way; this says what for.
 *
 * **A reversal keeps its original's kind** and flips the direction, so every total per kind is
 * already net — «إجمالي الإيداعات» subtracts a reversed deposit without anybody remembering to.
 */
enum MovementKind: string
{
    case Opening = 'opening';
    case Payment = 'payment';
    case Refund = 'refund';
    case Deposit = 'deposit';
    case Withdrawal = 'withdrawal';
    case Expense = 'expense';
    case Transfer = 'transfer';
    case Adjustment = 'adjustment';
    case Settlement = 'settlement';
    case VendorPayment = 'vendor_payment';
    case InvestorDeposit = 'investor_deposit';
    case InvestorWithdrawal = 'investor_withdrawal';
    case SupplyPurchase = 'supply_purchase';

    /** A purchase order's total, owed to its vendor from the moment it is raised — §٢٠. */
    case Purchase = 'purchase';

    /** «خصم من المورد»: the vendor knocked something off what is owed. No money moved. */
    case VendorCredit = 'vendor_credit';

    /** «مرتجع للمورد»: goods handed back, so less is owed. No money moved. */
    case VendorReturn = 'vendor_return';

    /** «استرداد من المورد»: the vendor's cash came back into a drawer. */
    case VendorRefund = 'vendor_refund';

    /**
     * What a customer paid beyond their order, owed back to them — `out` on «مبالغ زائدة
     * للزبائن» when the payment is taken, `in` when a refund hands it back. The cash itself is
     * the payment's own movement into the drawer; this is the debt that came with it.
     */
    case CustomerExcess = 'customer_excess';

    /** «اعتبار الزائد إيراداً»: the excess is the shop's now, and comes off «علينا». No money moved. */
    case ExcessKept = 'excess_kept';

    /**
     * «شحن محفظة» — a customer put money in their wallet: `in` on the account the money reached,
     * and `out` on «أرصدة محافظ الزبائن», the debt that came with it. CUSTOMER-WALLET §٤.
     */
    case WalletTopup = 'wallet_topup';

    /** «تعديل محفظة» — a balance corrected by hand. On «أرصدة محافظ الزبائن» alone: no money moved. */
    case WalletAdjustment = 'wallet_adjustment';

    /**
     * «إيداع محفظة موظف» — سلّم موظفٌ مالاً: `in` على الحساب الذي وصله، و`out` على «أرصدة محافظ
     * الموظفين»، الدَّينُ الذي جاء معه. EMPLOYEE-WALLET-DESIGN §٣.
     */
    case EmployeeWalletDeposit = 'employee_wallet_deposit';

    /** «سحب محفظة موظف» — قبض موظفٌ مالاً: `out` من الحساب الذي دفع، و`in` على الالتزام. */
    case EmployeeWalletWithdrawal = 'employee_wallet_withdrawal';

    /** «تعديل محفظة موظف» — على «أرصدة محافظ الموظفين» وحده: لا مال يتحرك. */
    case EmployeeWalletAdjustment = 'employee_wallet_adjustment';

    /**
     * «صرف عملة» — dinars changed into dollars or back: `out` in one currency from one account,
     * `in` in the other to the second. The two amounts differ; the rate is on the operation.
     * USD-ACCOUNTS.md §٣.
     */
    case Exchange = 'exchange';

    /** «استلام منهم» — money in from a party, out of their receivable. TREASURY-DESIGN §٢٦. */
    case ReceivableReceipt = 'receivable_receipt';

    /** «تحويل إليهم» — money out to a party, into their receivable. */
    case ReceivablePayment = 'receivable_payment';

    /** «تسجيل دين لنا» — the party owes us more. No money moved. */
    case ReceivableCharge = 'receivable_charge';

    /**
     * «تسجيل دين علينا» against another receivable. No money moved. Against an expense category it
     * is an expense bought on credit, and writes `expense` so «المصاريف» counts it.
     */
    case ReceivableCredit = 'receivable_credit';

    /** «تصحيح حركة مالية» — money that reached a party, moved off the account it was entered in. */
    case Reclassification = 'reclassification';

    public function label(): string
    {
        return match ($this) {
            self::Opening => 'رصيد افتتاحي',
            self::Payment => 'دفعة زبون',
            self::Refund => 'ردّ مبلغ لزبون',
            self::Deposit => 'إيداع',
            self::Withdrawal => 'سحب',
            self::Expense => 'مصروف',
            self::Transfer => 'تحويل',
            self::Adjustment => 'جرد الحساب',
            self::Settlement => 'تسوية طلبية',
            self::VendorPayment => 'دفعة لمورد',
            self::InvestorDeposit => 'إيداع مستثمر',
            self::InvestorWithdrawal => 'سحب مستثمر',
            self::SupplyPurchase => 'شراء نواقص',
            self::Purchase => 'أمر شراء',
            self::VendorCredit => 'خصم من المورد',
            self::VendorReturn => 'مرتجع للمورد',
            self::VendorRefund => 'استرداد من المورد',
            self::CustomerExcess => 'زائد لزبون',
            self::ExcessKept => 'زائد اعتُبر إيراداً',
            self::WalletTopup => 'شحن محفظة زبون',
            self::WalletAdjustment => 'تعديل محفظة زبون',
            self::EmployeeWalletDeposit => 'إيداع محفظة موظف',
            self::EmployeeWalletWithdrawal => 'سحب محفظة موظف',
            self::EmployeeWalletAdjustment => 'تعديل محفظة موظف',
            self::Exchange => 'صرف عملة',
            self::ReceivableReceipt => 'استلام منهم',
            self::ReceivablePayment => 'تحويل إليهم',
            self::ReceivableCharge => 'تسجيل دين لنا',
            self::ReceivableCredit => 'تسجيل دين علينا',
            self::Reclassification => 'تصحيح حركة مالية',
        };
    }
}
