<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Exceptions;

use App\Domain\Treasury\Enums\OperationType;
use App\Support\Exceptions\DomainException;

/**
 * An operation the treasury will not write, each for a reason it names.
 */
final class OperationRefused extends DomainException
{
    public function __construct(string $message, private readonly ?string $field = null)
    {
        parent::__construct($message);
    }

    public static function openingExists(string $account): self
    {
        return new self("لـ«{$account}» رصيد افتتاحي مسجَّل — صحّحه بجرد الحساب", 'to_account_id');
    }

    /**
     * حسابٌ تحرّك قبل أن يُفتتح — بعد استيراد المدفوعات القديمة مثلاً. افتتاحٌ فوق حركاته يعدّ
     * مالها مرّتين؛ والعدُّ الذي يصحّحه هو «جرد الحساب»، يكتب الفرقَ وحده.
     */
    public static function accountHasMovements(string $account): self
    {
        return new self(
            "«{$account}» عليه حركات مسجّلة — يُضبط رصيده بـ«جرد الحساب» لا برصيد افتتاحي",
            'to_account_id',
        );
    }

    public static function balanceUnchanged(string $account): self
    {
        return new self("الرصيد المعدود يطابق رصيد «{$account}» — لا فرق يُسجَّل", 'counted_balance');
    }

    public static function categoryNeedsEmployee(string $category): self
    {
        return new self("تصنيف «{$category}» يتطلب تحديد الموظف", 'employee_id');
    }

    public static function categoryInactive(string $category): self
    {
        return new self("تصنيف «{$category}» معطَّل", 'category_id');
    }

    /** تصنيفٌ يكتبه النظام لغرضٍ آخر: السلفةُ تخرج من درج، وما احتفظ به الناقل ليس مستحقاً لموظف. */
    public static function categoryNotForWallet(string $category): self
    {
        return new self("تصنيف «{$category}» لا يُسجَّل مستحقاً لموظف", 'category_id');
    }

    public static function notReversible(string $type): self
    {
        return new self("عملية «{$type}» لا تُعكس من هنا");
    }

    public static function isAReversal(): self
    {
        return new self('هذه العملية عكسٌ لغيرها — تُعكس العملية الأصلية لا عكسها');
    }

    public static function alreadyReversed(): self
    {
        return new self('هذه العملية معكوسة مسبقاً');
    }

    /**
     * مالٌ يدويّ مؤرَّخٌ قبل آخر نقطة عدٍّ للحساب — افتتاحه أو آخر جردٍ له.
     */
    public static function beforeCheckpoint(
        string $account,
        OperationType $checkpoint,
        string $at,
        string $field = 'occurred_at',
    ): self {
        $floor = $checkpoint === OperationType::Opening
            ? "رصيده الافتتاحي ({$at})"
            : "آخر جردٍ له ({$at}) — الجرد يشهد بما كان فيه يومها";

        return new self("لا تُسجَّل حركة يدوية على «{$account}» قبل {$floor}", $field);
    }

    /**
     * Not a refusal but a question: an expense dated before the account's latest count goes in
     * once the person confirms. Its own key, `confirm_before_count`, is what tells the app to
     * ask and send again with that key set.
     *
     * The count is left as it was. If the money left the drawer before the count, the count's
     * difference already holds it, so the balance after the count drops below what was counted
     * until the next count — and the warning says so.
     */
    public static function expenseBeforeCount(
        string $account,
        OperationType $checkpoint,
        string $at,
        string $amount,
    ): self {
        $message = $checkpoint === OperationType::Opening
            ? "لـ«{$account}» رصيدٌ افتتاحي في {$at}، وهذا المصروف بتاريخٍ قبله. سيصير رصيد الحساب أقلَّ من الافتتاحي بـ{$amount} حتى يُجرد من جديد."
            : "جُرد «{$account}» في {$at}، وهذا المصروف بتاريخٍ قبله. إن كان المبلغ قد خرج من الدرج قبل الجرد فهو داخلٌ في فرق ذلك الجرد، فيصير رصيد الحساب أقلَّ مما عُدّ بـ{$amount} حتى يُجرد من جديد.";

        return new self($message, 'confirm_before_count');
    }

    public static function locked(string $until, string $field = 'occurred_at'): self
    {
        return new self("الحسابات مقفلة حتى {$until} — لا تُسجَّل عملية يدوية بتاريخٍ قبله", $field);
    }

    public static function sameAccount(): self
    {
        return new self('لا يُحوَّل من حساب إلى نفسه', 'to_account_id');
    }

    /** A transfer moves one amount; across currencies the two differ, and that is «صرف عملة». */
    public static function transferAcrossCurrencies(): self
    {
        return new self('الحسابان بعملتين مختلفتين — استعمل «صرف عملة» بدل التحويل', 'to_account_id');
    }

    public static function exchangeNeedsTwoCurrencies(): self
    {
        return new self('«صرف عملة» بين حسابٍ بالدينار وحسابٍ بالدولار — الحسابان بالعملة نفسها، استعمل التحويل', 'to_account_id');
    }

    /** Two of the three figures are enough; a third, when sent, has to agree with them. */
    public static function exchangeFiguresDisagree(string $expected): self
    {
        return new self("المبالغ والسعر لا تتّفق — بهذا السعر يكون المبلغ {$expected}", 'counter_amount');
    }

    public static function exchangeNeedsTwoFigures(): self
    {
        return new self('اكتب اثنين من ثلاثة: المبلغ بالدينار، المبلغ بالدولار، السعر', 'counter_amount');
    }

    public static function exchangeTooSmall(): self
    {
        return new self('المبلغ أصغر من أن يُصرف بهذا السعر — أحد الطرفين يصير صفراً', 'amount');
    }

    /**
     * An expense out of dollars is counted in dinars at a rate — «المصاريف» adds dinars
     * (USD-ACCOUNTS §٨).
     */
    public static function dollarExpenseNeedsRate(string $account): self
    {
        return new self("«{$account}» حسابٌ بالدولار — اكتب سعر الصرف الذي يُحسب به المصروف بالدينار", 'rate');
    }

    public static function notOnPayable(string $type, string $account, string $field): self
    {
        return new self("لا «{$type}» على «{$account}» — حساب التزام: يُسجَّل عليه مصروف بالآجل أو تحويل أو جرد", $field);
    }

    /** «تسجيل دين لنا» names an income category, «تسجيل دين علينا» and an expense an expense one. */
    public static function categoryWrongKind(string $category, bool $wantsIncome): self
    {
        return new self(
            $wantsIncome
                ? "«{$category}» تصنيف مصروف — الدين لنا يُسجَّل مقابل تصنيف إيراد أو ذمة أخرى"
                : "«{$category}» تصنيف إيراد — لا يُسجَّل مصروفاً",
            'category_id',
        );
    }

    /** A debt with no money moving needs its other side: another party, or a category. */
    public static function counterRequired(): self
    {
        return new self('حدّد الطرف المقابل: ذمة أخرى أو تصنيف', 'category_id');
    }

    /** «تصحيح حركة مالية» moves money off the account the line it corrects is on. */
    public static function correctionOffAnotherAccount(): self
    {
        return new self('الحركة المصحَّحة ليست على الحساب المحوَّل منه', 'corrects_movement_id');
    }

    /** Only money that came in, and that still stands, is corrected. */
    public static function correctionNotAnIncomingLine(): self
    {
        return new self('لا يُصحَّح إلا مالٌ دخل الحساب ولم يُعكس', 'corrects_movement_id');
    }

    public static function correctionExceedsLine(string $amount): self
    {
        return new self("التصحيح لا يتجاوز مبلغ الحركة الأصلية ({$amount})", 'amount');
    }

    public static function alreadyCorrected(): self
    {
        return new self('هذه الحركة صُحِّحت من قبل — اعكس التصحيح أولاً إن كان خاطئاً', 'corrects_movement_id');
    }

    public static function reasonRequired(): self
    {
        return new self('السبب مطلوب عند السحب', 'notes');
    }

    public function fieldErrors(): array
    {
        return $this->field === null ? [] : [$this->field => [$this->getMessage()]];
    }
}
