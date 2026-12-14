<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Exceptions;

use App\Support\Exceptions\DomainException;

/**
 * A chosen account the money could not have landed in — a bank transfer into the cash box, a
 * refund paid out of Nawris's custody, or an account that is switched off.
 */
final class AccountDoesNotFitMethod extends DomainException
{
    public function __construct(string $message, private readonly string $field = 'treasury_account_id')
    {
        parent::__construct($message);
    }

    public static function kind(string $account, string $kind, string $field = 'treasury_account_id'): self
    {
        return new self("الحساب «{$account}» ({$kind}) لا يناسب طريقة الدفع المختارة", $field);
    }

    public static function inactive(string $account, string $field = 'treasury_account_id'): self
    {
        return new self("الحساب «{$account}» معطَّل", $field);
    }

    /** حسابٌ يكتب فيه النظام وحده — النورس — ولا يختاره إنسان. */
    public static function system(string $account, string $field = 'treasury_account_id'): self
    {
        return new self("«{$account}» حسابٌ يكتب فيه النظام وحده — لا يُختار باليد", $field);
    }

    /** عهدةُ شخصٍ آخر: لا يُدخل مالاً في يد زميلٍ لم يستلمه. */
    public static function notYours(string $account, string $field = 'treasury_account_id'): self
    {
        return new self("«{$account}» عهدةُ زميلٍ آخر — لا يُسجَّل فيها إلا صاحبُها", $field);
    }

    public static function custody(string $account, string $field = 'treasury_account_id'): self
    {
        return new self("«{$account}» حساب عهدة — لا يُصرف منه يدوياً، ويُفرَّغ بتسوية الطلبيات", $field);
    }

    public static function payable(string $account, string $field = 'treasury_account_id'): self
    {
        return new self("«{$account}» ذمة مالية — ليس فيها مال يُدفع منه", $field);
    }

    /** A receivable operation names a party's receivable on one side — TREASURY-DESIGN §٢٦. */
    public static function notReceivable(string $account, string $field): self
    {
        return new self("«{$account}» ليس ذمة مالية لطرف", $field);
    }

    /** And a money account — cash, bank or wallet — on the other, when money moves. */
    public static function notSpendable(string $account, string $field): self
    {
        return new self("«{$account}» ليس حساباً نقدياً يُستلم فيه المال أو يُدفع منه", $field);
    }

    public static function vendorPayable(string $account, string $field): self
    {
        return new self("«{$account}» حساب مورد — يتحرك من أوامر الشراء ودفعات المورد وحدها", $field);
    }

    public static function customerExcessPayable(string $account, string $field): self
    {
        return new self("«{$account}» يتحرك من دفعات الطلبيات وحدها — يُردّ الزائد أو يُعتبر إيراداً من شاشة دفعات الطلبية", $field);
    }

    public static function customerWalletsPayable(string $account, string $field): self
    {
        return new self("«{$account}» يتحرك من محافظ العملاء وحدها — تُشحن المحفظة أو تُعدَّل من شاشة العميل", $field);
    }

    public static function employeeWalletsPayable(string $account, string $field): self
    {
        return new self("«{$account}» يتحرك من محافظ الموظفين وحدها — من شاشة محفظة الموظف", $field);
    }

    public static function ezone(string $account, string $field): self
    {
        return new self("«{$account}» يملؤه الدفع الإلكتروني ويُفرَّغ بـ«تحويل Ezone إلى المصرف» من «المدفوعات الإلكترونية» — لا يُدفع منه ولا إليه باليد", $field);
    }

    /**
     * A dollar account where the money is dinars — a customer's payment, a refund, a settlement,
     * an investor. USD-ACCOUNTS §٣: a dollar account is reached on purpose or not at all.
     */
    public static function dollar(string $account, string $field = 'treasury_account_id'): self
    {
        return new self("«{$account}» حسابٌ بالدولار — هذا المبلغ بالدينار، فاختر حساباً بالدينار", $field);
    }

    /** A dollar debt paid from a dinar account — USD-ACCOUNTS §٦: each currency pays its own. */
    public static function notDollar(string $account, string $field = 'treasury_account_id'): self
    {
        return new self("«{$account}» حسابٌ بالدينار — هذا المبلغ بالدولار، فاختر حساباً بالدولار", $field);
    }

    /** Dollars have no default account to fall back on, so a dollar payment names its own. */
    public static function dollarNeedsAnAccount(string $field = 'treasury_account_id'): self
    {
        return new self('اختر حساب الدولار الذي خرج منه المبلغ', $field);
    }

    public static function unknownMethod(string $method): self
    {
        return new self("طريقة الدفع «{$method}» غير معروفة للحسابات");
    }

    public function fieldErrors(): array
    {
        return [$this->field => [$this->getMessage()]];
    }
}
