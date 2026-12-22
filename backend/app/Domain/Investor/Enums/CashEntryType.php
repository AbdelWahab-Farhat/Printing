<?php

declare(strict_types=1);

namespace App\Domain\Investor\Enums;

use App\Domain\Investor\Actions\DepositToFund;
use App\Domain\Investor\Actions\PostFundProceedsForOrder;
use App\Domain\Investor\Queries\FundValuation;

/**
 * كلُّ طريقٍ يتحرّك به نقدُ الصندوق — والاتجاهُ لا يسكن إشارةً أبداً.
 *
 * المبلغُ على الصفّ موجبٌ دائماً، تماماً كما في `order_payments` و`investor_wallet_entries`؛
 * وهذا الـ enum يقول ما **يعنيه** الصفّ، و{@see CashEntryType::isInflow()}
 * هو الموضع الوحيد الذي تُشتقّ منه الإشارة.
 *
 * **ولماذا دفترٌ أصلاً بدل رقمٍ محسوب:** «كم يملك الصندوق نقداً» سؤالٌ يُسأل عند كل شراء، وعند كل
 * سحب، وعند كل حافّة فترة تُعاد فيها قسمةُ النسب. اشتقاقُه في كل مرّة من المحافظ وأوامر الشراء
 * ودفعات الطلبيات حسابٌ فوق حساب، ولا شيء فيه يمكن عدُّه ومطابقتُه بورقة. الدفترُ رقمٌ يُمشى مرّة
 * ويُراجَع.
 *
 * **ولا عمود رصيد**، كبقيّة دفاتر هذا النظام: الرصيد مشيُ الصفوف، والتصحيح صفٌّ عكسيّ.
 *
 * ## النقدُ ليس القيمة — وهذا الفرق هو نصفُ الميزة
 *
 * الصندوق يعترف بالربح عند **التسليم**، والعميلُ يدفع بعد ذلك بأسابيع. فلو حرّكنا الخزينة عند
 * التسليم لسمحنا بالشراء والسحب من مالٍ لم يصل. لذلك:
 *
 * - **الخزينة تتحرّك عند التحصيل** ({@see self::SaleProceeds} مصدرُه `order_payment`).
 * - و**المستحقّ** — ما سُلِّم ولم يُحصَّل — يدخل **قيمة** الصندوق ولا يدخل نقدَه.
 *
 * فسقفُ الشراء وسقفُ السحب يقرآن النقد وحده، وقسمةُ النسب تقرأ القيمة كاملة.
 */
enum CashEntryType: string
{
    /** مستثمرٌ سلّم مالاً — مصدرُه صفُّ الإيداع في دفتر محفظته. */
    case Deposit = 'deposit';

    /** شراءُ بضاعةٍ بمال الصندوق — مصدرُه أمرُ الشراء. */
    case Purchase = 'purchase';

    /** مصروفٌ على الصندوق — مصدرُه صفُّ المصروف. */
    case Expense = 'expense';

    /** تحصيلُ ثمن بيعٍ من عميل — مصدرُه دفعةُ الطلبية، لا الطلبيةُ نفسها. */
    case SaleProceeds = 'sale_proceeds';

    /** أرباحٌ خرجت إلى مستثمر — مصدرُه صفُّ السحب في دفتر محفظته. */
    case ProfitPayout = 'profit_payout';

    /**
     * أرباحٌ صارت رأسَ مالٍ في محفظة صاحبها — مصدرُه صفُّ `profit_capitalisation` في دفتر محفظته.
     *
     * **يخرج من الصندوق كما يخرج صرفُ الأرباح، ولا يمرّ بدرج.** الربحُ الذي لم يُسحب نقدُه هنا،
     * دَينٌ تطرحه {@see FundValuation}. فإن صار رأسَ مالٍ في المحفظة ولم يخرج، خرج من الدَّين وبقي
     * في النقد: رفع سعرَ الوحدة لكلِّ الشركاء، ثم دخل مرّةً ثانية حين يُكتتب به
     * ({@see DepositToFund} يكتب `deposit`). بهذا الصفّ يخرج مرّة ويعود مرّة.
     */
    case ProfitCapitalised = 'profit_capitalised';

    /** نصيبُ الشركة من ربح فترةٍ أُغلقت — مصدرُه صفُّ الفترة. */
    case CompanyPayout = 'company_payout';

    /** رأسُ مالٍ يعود إلى مستثمر بعد انقضاء مدة حجزه — مصدرُه صفُّ محفظته. */
    case CapitalReturn = 'capital_return';

    /**
     * المطبعةُ اشترت سادةَ الصندوق عند باب المخزن — مصدرُه سطرُ الطلبية التي سحبتها.
     *
     * الثمنُ كاملاً (`سعر السادة × الكمية`) لا الهامش: التكلفةُ خرجت من هذه الخزينة يوم الشراء
     * فتعود إليها مع ربحها، ثم يخرج الهامشُ إلى المحافظ بـ{@see self::ProfitPayout}. ولا علاقةَ
     * له بما دفعه العميل: «استلم الزبون ما استلمش، المطبعة تتحمّل».
     */
    case StockSoldToPress = 'stock_sold_to_press';

    /**
     * مالُ صفقةٍ قديمة ينتقل من صندوق الشركة إلى خزينة الصندوق حين تدخله — §٠.٩.
     *
     * مصدرُه صفُّ المحفظة الذي يقابله: الاشتراكُ الذي صار وحدات (نقدُه المحقَّق)، أو الإفراجُ
     * الذي صار ربحاً في محفظته (فسحبُه يخرج من هنا ولا يأكل نقدَ الصندوق).
     */
    case LegacyTransfer = 'legacy_transfer';

    /**
     * نصيبُ الصندوق من فرقٍ شُطب على طلبية — تدفعه الشركة، مصدرُه الطلبية.
     *
     * قرارُ المالك: خطرُ العميل على المطبعة لا على المستثمر، كما في الإلغاء — «استلم الزبون ما
     * استلمش، المطبعة تتحمّل». فالشطبُ لا يُنقص ما يقبضه الصندوق عن بيع بضاعته: ما لم يدفعه
     * العميلُ تدفعه الشركة، ويُكتب هنا باسمه بدل أن يختفي فرقاً في سعر الوحدة. ويُعكَس إن عُكس
     * الشطب — {@see PostFundProceedsForOrder} يحسب الهدفَ ويقارن كعادته.
     */
    case WriteOffCoveredByCompany = 'write_off_covered_by_company';

    /**
     * نصيبُ الشركة من مصروف الصندوق — تدفعه الشركة، مصدرُه صفُّ المصروف نفسُه (التسلسل ٢).
     *
     * قرارُ المالك 2026-10-05 (§١٠، الخيار ب): المصروفُ يخرج كاملاً بـ{@see self::Expense}،
     * والشركاءُ يُحمَّلون نصيبَهم في محافظهم، والباقي يدخل هنا من مال الشركة — فلا ينقص النقدُ
     * إلا بما كُتب على الشركاء، وتبقى قيمةُ الوحدات على ما يقوله الدفتر. ويُعكس مع المصروف:
     * عكسُه يُبطل كلَّ صفٍّ قائمٍ لمصدره.
     */
    case ExpenseCoveredByCompany = 'expense_covered_by_company';

    /**
     * What the company pays the fund for goods a compensation order gave away — at cost, sourced
     * to the order (owner's decision 2026-11-14, ORDER-COMPENSATION.md §5, option a).
     *
     * Nothing was sold, so the fund earns no profit on them; it gets back what the goods cost it.
     * Written when the order reaches «تم الاستلام» and reversed if that is undone —
     * {@see PostFundProceedsForOrder} reconciles it to its target like the write-off above.
     */
    case CompensationCoveredByCompany = 'compensation_by_company';

    /**
     * The refund on the fund's own goods that went back to the vendor — sourced to the return.
     *
     * Written the day the return is recorded, by the company: the vendor's money, if it comes,
     * comes into the company's drawer and not into the fund's.
     */
    case VendorReturn = 'vendor_return';

    /**
     * What the company adds when it takes the loss on such a return: the goods' cost less their
     * refund (the return, sequence 2). The fund then gets back all it paid for them.
     */
    case ReturnLossByCompany = 'return_loss_by_company';

    /** يُبطل صفّاً واحداً سابقاً، حاملاً مبلغَه كما هو. */
    case Reversal = 'reversal';

    public function label(): string
    {
        return match ($this) {
            self::Deposit => 'إيداع رأس مال',
            self::Purchase => 'شراء بضاعة',
            self::Expense => 'مصروف',
            self::SaleProceeds => 'تحصيل مبيعات',
            self::ProfitPayout => 'صرف أرباح',
            self::ProfitCapitalised => 'أرباح صارت رأس مال',
            self::CompanyPayout => 'نصيب الشركة',
            self::CapitalReturn => 'إرجاع رأس مال',
            self::StockSoldToPress => 'بيع سادة للمطبعة',
            self::LegacyTransfer => 'تحويل من صفقة سابقة',
            self::WriteOffCoveredByCompany => 'شطب تحمّلته الشركة',
            self::ExpenseCoveredByCompany => 'نصيب الشركة من المصروف',
            self::CompensationCoveredByCompany => 'بضاعة تعويض تحمّلتها الشركة',
            self::VendorReturn => 'مرتجع للمورد',
            self::ReturnLossByCompany => 'خسارة مرتجع على الشركة',
            self::Reversal => 'عكس حركة',
        };
    }

    /**
     * أيزيد هذا الصفُّ النقدَ أم ينقصه.
     *
     * والعكسُ ليس له اتجاهٌ خاصّ به — يأخذ نقيضَ اتجاه الصفّ الذي يُبطله، ولذلك يُجيب هنا بـ
     * `false` ولا يُقرأ منه شيء: قارئُه الوحيد يمرّ على `reversedEntry` أولاً.
     */
    public function isInflow(): bool
    {
        return match ($this) {
            self::Deposit, self::SaleProceeds, self::StockSoldToPress, self::LegacyTransfer,
            self::WriteOffCoveredByCompany, self::ExpenseCoveredByCompany,
            self::CompensationCoveredByCompany,
            self::VendorReturn, self::ReturnLossByCompany => true,
            default => false,
        };
    }

    /**
     * أيمرّ هذا الصفُّ بحسابٍ من حسابات الخزينة — درجٍ أو مصرف — أم يتحرّك على الورق وحده.
     *
     * نقدُ الصندوق ليس درجاً له: هو حصّةٌ مما في أدراج الشركة. فما ينقله بين الصندوق والشركة أو
     * بين الصندوق ومحفظة مستثمر لا يُخرج ديناراً من درج ولا يُدخله — يتغيّر صاحبُ المال وحده.
     * الإيداعُ في المحفظة والسحبُ منها هما ما مرّ بالدرج، وكلٌّ منهما صفٌّ في دفتر المحفظة.
     */
    public function movesThroughAnAccount(): bool
    {
        return match ($this) {
            self::Purchase, self::Expense, self::SaleProceeds, self::ProfitPayout => true,
            default => false,
        };
    }

    /**
     * أينتقل هذا الصفُّ بين الصندوق ومحفظة المستثمر — الاشتراكُ منها، وإرجاعُ رأس المال إليها،
     * والأرباحُ التي صارت رأسَ مالٍ فيها.
     *
     * قرارُ المالك 2026-10-13: يُقال «من محفظة المستثمر» لا اسمُ درج. الدرجُ مرّ به إيداعُ المحفظة
     * في يومه، والمحفظةُ قد تجمع إيداعاتٍ من أكثر من حساب — فتسميةُ أحدها هنا تخمين.
     */
    public function movesThroughTheInvestorsWallet(): bool
    {
        return $this === self::Deposit
            || $this === self::CapitalReturn
            || $this === self::ProfitCapitalised;
    }

    /** أيجوز أن يكتبه إنسانٌ بيده؟ */
    public function isRecordableByHand(): bool
    {
        // لا واحد. كلُّ صفٍّ في هذه الخزينة أثرُ حدثٍ في مكانٍ آخر — إيداعٍ أو أمرِ شراءٍ أو
        // مصروفٍ أو دفعةِ طلبية — ومصدرُه إلزاميّ. صفٌّ يُكتب بلا مصدرٍ نقدٌ لا يعرف أحدٌ من أين
        // جاء، وهو بالضبط ما تمنعه هذه الميزة في كل دفترٍ آخر لها.
        return false;
    }

    /** الأنواع التي يجب أن تسمّي مصدرها — وهي كلُّها إلا العكس. */
    public function needsASource(): bool
    {
        return $this !== self::Reversal;
    }
}
