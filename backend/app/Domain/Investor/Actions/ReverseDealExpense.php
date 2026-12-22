<?php

declare(strict_types=1);

namespace App\Domain\Investor\Actions;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Investor\Enums\PeriodStatus;
use App\Domain\Investor\Exceptions\EntryCannotBeReversed;
use App\Domain\Investor\Models\InvestmentCashEntry;
use App\Domain\Investor\Models\InvestorDeal;
use App\Domain\Investor\Models\InvestorDealExpense;
use App\Domain\Investor\Queries\ExpenseChargePeriod;
use App\Domain\Investor\Queries\ReturnsAndGoodsExpenses;
use App\Domain\Treasury\DTOs\MovementData;
use App\Domain\Treasury\Enums\MovementDirection;
use App\Domain\Treasury\Enums\MovementKind;
use App\Domain\Treasury\TreasuryService;
use Illuminate\Support\Facades\DB;

/**
 * يعكس مصروفاً على صفقةٍ أو على الصندوق — بصفٍّ عكسيّ يحمل مبلغَه كما هو، لا بتعديله ولا بحذفه.
 *
 * ## ثلاثةُ دفاتر كتب فيها المصروف، فعكسُه يعكسها الثلاثة
 *
 * ```
 * الخزينة         ←  مرآةُ حركته على الحساب الذي دفع
 * محافظُ الشركاء  ←  ما حُمِّلوه يرجع إليهم
 * نقدُ الصندوق     ←  ما خرج منه يعود إليه — مصروفُ الصندوق وحده
 * ```
 *
 * بأبوابها هي: {@see TreasuryService::reverseSource()}، و{@see PostDealShare} بصفر كما يفعل
 * {@see UnwindDealEarningsForOrder}، و{@see RecordCashEntry::reverse()}.
 *
 * **والفتراتُ على قاعدتها:** عكسُ ما حُمِّل للشركاء يقع في الفترة التي حُمِّل فيها، وهي تقبل القيد
 * ما دامت مفتوحةً أو «قيد الإغلاق». **ومصروفُ الصندوق في فترةٍ أُقفلت لا يُعكس أصلاً** — قرارُ
 * المالك 2026-10-05 — بدل أن يقع ردُّه على المفتوحة اليوم. {@see ExpenseChargePeriod}
 *
 * **والزوجُ يسقط من كل مجموع:** `InvestorDealExpense::isDeducted()` لا يعدّ عكساً ولا ما عُكس،
 * و`CloseInvestmentPeriod::expensesOf()` كذلك.
 *
 * ولا يُعكس العكس، ولا يُعكس مصروفٌ مرّتين (والفهرسُ الفريد على `reverses_expense_id` حارسٌ أخير)،
 * ولا مصروفٌ داخل تكلفة البضاعة — لم يُحمَّل على أحد ولم يخرج به مال — ولا مصروفٌ على صفقةٍ انتهت.
 */
final class ReverseDealExpense
{
    public function __construct(
        private readonly PostDealShare $postShare,
        private readonly RecordCashEntry $cash,
        private readonly TreasuryService $treasury,
        private readonly ExpenseChargePeriod $chargePeriod,
        private readonly LandFundExpenseOnGoods $onGoods,
        private readonly ReturnsAndGoodsExpenses $returns,
    ) {}

    /**
     * @throws EntryCannotBeReversed
     */
    public function __invoke(
        InvestorDealExpense $expense,
        string $reason,
        ?int $actorId,
        bool $byHand = true,
    ): InvestorDealExpense {
        return DB::transaction(function () use ($expense, $reason, $actorId, $byHand): InvestorDealExpense {
            // مصروفٌ على البضاعة يعيد تكلفةَ رفوفٍ — فأرصدتُها تُقفل قبل الصفقة، كما عند تسجيله.
            if ($expense->purchase_order_id !== null) {
                $this->onGoods->lockShelves((int) $expense->purchase_order_id);
            }

            // الصفقةُ أولاً ثم الصفّ — ترتيبُ الأقفال الواحد في هذا السياق.
            $deal = InvestorDeal::query()
                ->whereKey($expense->investor_deal_id)
                ->lockForUpdate()
                ->firstOrFail();
            $original = InvestorDealExpense::query()
                ->whereKey($expense->getKey())
                ->lockForUpdate()
                ->firstOrFail();

            $this->guard($deal, $original);

            // A purchase order's arrival cost on a funded line follows its receipt: undone by
            // hand here, the order would go on showing a cost the deal no longer carries.
            if ($byHand && $original->source_type === AuditSubject::PurchaseOrderAdditionalCost->value) {
                throw EntryCannotBeReversed::make(
                    'هذا المصروف من تكاليف وصول أمر شراء — يُعكس بالتراجع عن استلام الشحنة'
                );
            }

            $reversal = new InvestorDealExpense([
                'kind' => $original->kind,
                'name' => $original->name,
                'amount' => (string) $original->amount,
                // يومُ التصحيح لا يومُ الخطأ: التصحيحُ حدثٌ وقع الآن.
                'incurred_on' => now()->toDateString(),
                'notes' => $reason,
            ]);

            $reversal->investor_deal_id = $deal->getKey();
            $reversal->is_landed = false;
            $reversal->reverses_expense_id = $original->getKey();
            $reversal->purchase_order_id = $original->purchase_order_id;
            $reversal->recorded_by = $actorId;
            // الحسابُ الذي دفع، فالمالُ يعود إليه. ومصروفٌ من قبل الخزينة لا حسابَ له: احتُسب
            // مالُه في الرصيد الافتتاحي، فيعود إلى الخزنة (TREASURY-DESIGN §١١).
            $reversal->treasury_account_id = $original->treasury_account_id
                ?? $this->treasury->accountFor('cash', null, incoming: false)->getKey();
            $reversal->save();

            $this->returnTheMoney($original, $reversal, $reason, $actorId);
            $this->returnTheFundCash($original, $reason, $actorId);

            // **على البضاعة: بالمسار نفسه بإشارةٍ معاكسة** — حصصُ المبيعات تُردّ، والرفُّ يعود إلى
            // تكلفته، وما بِيع بعد الهبوط يُردّ إليه ما حمله (FUND-EXPENSE-ON-GOODS §٤.٦).
            if ($original->purchase_order_id !== null) {
                $this->onGoods->unland($original, 'عكس مصروف: '.$reason, $actorId);

                return $reversal;
            }

            // ما حُمِّل للشركاء يرجع: الهدفُ صفر، و`PostDealShare` يعكس كلَّ صفٍّ قائمٍ لمصدره.
            ($this->postShare)(
                $deal,
                '0.00',
                AuditSubject::InvestorDealExpense->value,
                (int) $original->getKey(),
                'عكس مصروف: '.$reason,
            );

            return $reversal;
        });
    }

    /**
     * @throws EntryCannotBeReversed
     */
    private function guard(InvestorDeal $deal, InvestorDealExpense $original): void
    {
        if ($original->isReversal()) {
            throw EntryCannotBeReversed::make(
                'هذا الصفّ عكسٌ لمصروف — يُعكس المصروفُ الأصلي لا عكسُه'
            );
        }

        if ($original->isReversed()) {
            throw EntryCannotBeReversed::make('هذا المصروف معكوسٌ من قبل');
        }

        if ($original->is_landed) {
            throw EntryCannotBeReversed::make(
                'هذا المصروف داخل تكلفة البضاعة — لم يُحمَّل على أحد ولم يخرج به مال'
            );
        }

        if ($deal->status->isFinished()) {
            throw EntryCannotBeReversed::make(
                "الصفقة {$deal->code} «{$deal->status->label()}» ولا تقبل حركات مالية جديدة"
            );
        }

        // The company already paid this expense's share of goods that went back to the vendor.
        if ($deal->isTheFund() && $this->returns->companyPaidForItSince($original)) {
            throw EntryCannotBeReversed::make(
                'أُرجعت بضاعة تحمل هذا المصروف وتحمّلت الشركة خسارتها — تراجع عن المرتجع أولاً'
            );
        }

        // **مصروفُ فترةٍ أُقفلت لا يُعكس** — قرارُ المالك 2026-10-05. أرقامُها أُعلنت ووُزّع بها
        // المال، وعكسُه كان يُنزل الردَّ على المفتوحة اليوم فيقرأ المستثمرون في فترتين قصّتين.
        // «قيد الإغلاق» تقبل القيد، فيُعكس فيها.
        if ($deal->isTheFund() && $original->purchase_order_id !== null) {
            $period = $this->onGoods->closedPeriodTouchedBy($original);

            if ($period !== null) {
                throw EntryCannotBeReversed::make(
                    "مسّ هذا المصروفُ الفترةَ {$period->code} وقد أُقفلت وأُعلنت أرقامها — لا يُعكس بعد الإقفال"
                );
            }
        } elseif ($deal->isTheFund()) {
            $period = $this->chargePeriod->of($original);

            if ($period?->status === PeriodStatus::Closed) {
                throw EntryCannotBeReversed::make(
                    "حُمِّل هذا المصروف على الفترة {$period->code} وقد أُقفلت وأُعلنت أرقامها — لا يُعكس بعد الإقفال"
                );
            }
        }
    }

    /** مرآةُ ما خرج من الحساب — أو، لمصروفٍ من قبل الخزينة، حركةٌ تعيده إلى الخزنة. */
    private function returnTheMoney(
        InvestorDealExpense $original,
        InvestorDealExpense $reversal,
        string $reason,
        ?int $actorId,
    ): void {
        $mirrored = $this->treasury->reverseSource(
            $original->getMorphClass(),
            (int) $original->getKey(),
            $reason,
            $actorId,
        );

        if ($mirrored !== [] || $original->treasury_account_id !== null) {
            return;
        }

        $this->treasury->post(new MovementData(
            accountId: (int) $reversal->treasury_account_id,
            direction: MovementDirection::In,
            kind: MovementKind::Expense,
            amount: (string) $reversal->amount,
            occurredAt: now(),
            sourceType: $reversal->getMorphClass(),
            sourceId: (int) $reversal->getKey(),
            notes: $reason,
            recordedBy: $actorId,
        ));
    }

    /** صفُّ نقد الصندوق الذي كتبه المصروف — مصروفُ الصندوق وحده يكتبه. */
    private function returnTheFundCash(
        InvestorDealExpense $original,
        string $reason,
        ?int $actorId,
    ): void {
        $standing = InvestmentCashEntry::query()
            ->where('source_type', AuditSubject::InvestorDealExpense->value)
            ->where('source_id', $original->getKey())
            ->whereDoesntHave('reversedBy')
            ->get();

        foreach ($standing as $entry) {
            $this->cash->reverse($entry, $actorId, $reason);
        }
    }
}
