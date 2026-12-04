<?php

declare(strict_types=1);

namespace App\Domain\Treasury\Actions;

use App\Domain\Audit\Enums\AuditSubject;
use App\Domain\Treasury\DTOs\MovementData;
use App\Domain\Treasury\DTOs\OperationData;
use App\Domain\Treasury\Enums\AccountKind;
use App\Domain\Treasury\Enums\MovementDirection;
use App\Domain\Treasury\Enums\MovementKind;
use App\Domain\Treasury\Enums\OperationType;
use App\Domain\Treasury\Exceptions\AccountDoesNotFitMethod;
use App\Domain\Treasury\Exceptions\InsufficientBalance;
use App\Domain\Treasury\Exceptions\OperationRefused;
use App\Domain\Treasury\Models\ExpenseCategory;
use App\Domain\Treasury\Models\TreasuryAccount;
use App\Domain\Treasury\Models\TreasuryMovement;
use App\Domain\Treasury\Models\TreasuryOperation;
use App\Domain\Treasury\Models\TreasurySetting;
use App\Domain\Treasury\Queries\AccountBalances;
use App\Domain\Treasury\Support\BalanceVisibility;
use App\Domain\Treasury\Support\CheckpointFloor;
use App\Domain\Treasury\Support\ExchangeRate;
use App\Domain\Treasury\Support\Money;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;

/**
 * What a person does to the treasury by hand: an opening count, a deposit, a withdrawal, an
 * expense, a transfer, «صرف عملة», «جرد الحساب» — and the receivable operations of §٢٦.
 *
 * **A receivable runs both ways.** Repaying more than is owed, or receiving more than was lent,
 * carries it across zero: «علينا» becomes «لنا» and back. Only the money account on the other
 * side is guarded for balance.
 *
 * **The accounts are locked first, in id order.** The balance guard reads a sum and then writes
 * against it; two withdrawals racing for the last dinar would both pass without the lock, and two
 * transfers crossing between the same pair would deadlock without the order.
 *
 * **Only hand operations are refused for balance** — TREASURY-DESIGN §١٢. A payment, a refund or
 * a reversal is a fact posted through {@see PostMovement}, which refuses nothing.
 */
final class RecordOperation
{
    public function __construct(
        private readonly PostMovement $post,
        private readonly AccountBalances $balances,
        private readonly BalanceVisibility $visibility,
        private readonly CheckpointFloor $floor,
    ) {}

    public function __invoke(OperationData $data, ?int $actorId): TreasuryOperation
    {
        if ($data->type === OperationType::Settlement) {
            throw new InvalidArgumentException('A settlement is written by «تم التسوية», not by hand.');
        }

        // الضغطةُ الثانية تُجاب قبل أيّ حارس: هي العمليةُ الأولى نفسها، ولو أُقفل الشهرُ بينهما.
        if (($sent = $this->alreadySent($data->clientToken)) !== null) {
            return $sent;
        }

        $settings = TreasurySetting::current();

        if ($settings->locks($data->occurredAt)) {
            throw OperationRefused::locked($settings->locked_until->toDateString());
        }

        if ($data->type === OperationType::Withdrawal && $settings->withdrawal_needs_reason && $data->notes === null) {
            throw OperationRefused::reasonRequired();
        }

        // بعد الصبّ إلى عدد لا قبله: `different:` في الطلب يقارن 5 بـ"5" فيراهما مختلفين، ثم
        // يُقفل الحسابُ نفسُه مرّتين ويصطدم الصفُّ بقيد الشكل.
        $toItself = $data->fromAccountId === $data->toAccountId;

        $twoSided = $data->type === OperationType::Transfer
            || $data->type === OperationType::Exchange
            || $data->type->isReceivable();

        if ($twoSided && $data->fromAccountId !== null && $toItself) {
            throw OperationRefused::sameAccount();
        }

        return DB::transaction(function () use ($data, $actorId, $settings): TreasuryOperation {
            $accounts = $this->lock($data);

            // تحت قفل الحسابات: ضغطتان متزامنتان على الحساب نفسه تمرّان هنا واحدةً بعد واحدة،
            // فتجد الثانيةُ ما كتبته الأولى. والفهرسُ الفريد حارسٌ أخير لا طريقٌ عادي.
            if (($sent = $this->alreadySent($data->clientToken)) !== null) {
                return $sent;
            }

            $from = $data->fromAccountId === null ? null : $accounts->get($data->fromAccountId);
            $to = $data->toAccountId === null ? null : $accounts->get($data->toAccountId);

            // A payable's opening is a debt: it arrives as the account opened, and leaves it —
            // unless a receivable opens owed to us («لنا»), when it stays in (§٢٦).
            if ($data->type === OperationType::Opening && $to?->kind === AccountKind::Payable && ! $data->owedToUs) {
                [$from, $to] = [$to, null];
            }

            $this->guardAccounts($data->type, $from, $to, $data->ezonePayout);
            $this->guardReceivableSides($data->type, $from, $to);
            $this->guardCurrencies($data->type, $from, $to);
            $this->guardCheckpoints($data, $from, $to);

            $category = $this->category($data);

            if ($data->type === OperationType::ReceivableCharge || $data->type === OperationType::ReceivableCredit) {
                $this->guardCounter($data->type, $from, $to, $category);
            }

            if ($data->type === OperationType::Reclassification && $data->correctsMovementId !== null) {
                $this->guardCorrection($data, $from);
            }

            [$amount, $from, $to, $systemBalance, $counted] = $data->type === OperationType::Adjustment
                ? $this->adjustment($data, $to ?? $from)
                : [(string) $data->amount, $from, $to, null, null];

            [$amount, $counterAmount, $rate] = match (true) {
                $data->type === OperationType::Exchange => $this->exchange($data, $from),
                $data->type === OperationType::Expense && $from?->isDollar() === true => [$amount, ...$this->dollarExpense($data, $from, $amount)],
                default => [$amount, null, null],
            };

            // «منع الرصيد السالب في العمليات اليدوية» — on unless the owner switched it off. A
            // payable has no money to run out of: borrowing and buying on credit deepen its debt.
            if ($from !== null && $from->kind->holdsMoney() && $data->type !== OperationType::Adjustment && $settings->block_overdraft) {
                $this->guardBalance($from, $amount, $actorId);
            }

            $operation = new TreasuryOperation;

            $operation->forceFill([
                'type' => $data->type,
                'amount' => $amount,
                'counter_amount' => $counterAmount,
                'rate' => $rate,
                'from_account_id' => $from?->getKey(),
                'to_account_id' => $to?->getKey(),
                'category_id' => $category?->getKey(),
                'employee_id' => $data->employeeId,
                'system_balance' => $systemBalance,
                'counted_balance' => $counted,
                'occurred_at' => $data->occurredAt,
                'notes' => $data->notes,
                'recorded_by' => $actorId,
                'client_token' => $data->clientToken,
                'corrects_movement_id' => $data->type === OperationType::Reclassification ? $data->correctsMovementId : null,
            ])->save();

            $this->writeMovements($operation, $from, $to, $actorId);

            return $operation;
        });
    }

    private function alreadySent(?string $clientToken): ?TreasuryOperation
    {
        return $clientToken === null
            ? null
            : TreasuryOperation::query()->where('client_token', $clientToken)->first();
    }

    /**
     * @return Collection<int, TreasuryAccount>
     */
    private function lock(OperationData $data): Collection
    {
        $ids = array_values(array_unique(array_filter([$data->fromAccountId, $data->toAccountId])));
        sort($ids);

        return TreasuryAccount::query()
            ->whereIn('id', $ids)
            ->orderBy('id')
            ->lockForUpdate()
            ->get()
            ->keyBy(fn (TreasuryAccount $account) => (int) $account->getKey());
    }

    /**
     * What each kind takes by hand.
     *
     * - A switched-off account takes nothing.
     * - Custody takes its opening and a count: it fills from customers and empties by settlement,
     *   and anything else would leave the per-order sums claiming money that is not there.
     * - A vendor's payable takes nothing: its purchase orders and payments are the reasons.
     * - Any other payable takes its opening, an expense bought on credit, a transfer (borrowing
     *   from it or repaying into it) and a count — not a deposit or a withdrawal, which say
     *   money arrived or left when none did.
     * - «Ezone» takes its opening and a count; money leaves it by «تحويل Ezone إلى المصرف» alone
     *   (its transfer and what EzonePay kept), and nothing arrives in it by hand.
     */
    private function guardAccounts(OperationType $type, ?TreasuryAccount $from, ?TreasuryAccount $to, bool $ezonePayout): void
    {
        foreach (array_filter([$from, $to]) as $account) {
            $field = $account === $from && $type !== OperationType::Opening ? 'from_account_id' : 'to_account_id';

            if (! $account->is_active) {
                throw AccountDoesNotFitMethod::inactive((string) $account->name, $field);
            }

            if ($account->isEzone()) {
                $counted = $type === OperationType::Opening || $type === OperationType::Adjustment;
                $paidOut = $ezonePayout && $account === $from
                    && ($type === OperationType::Transfer || $type === OperationType::Expense);

                if (! $counted && ! $paidOut) {
                    throw AccountDoesNotFitMethod::ezone((string) $account->name, $field);
                }

                continue;
            }

            if ($account->isVendorPayable()) {
                throw AccountDoesNotFitMethod::vendorPayable((string) $account->name, $field);
            }

            if ($account->isCustomerExcessPayable()) {
                throw AccountDoesNotFitMethod::customerExcessPayable((string) $account->name, $field);
            }

            if ($account->isCustomerWalletsPayable()) {
                throw AccountDoesNotFitMethod::customerWalletsPayable((string) $account->name, $field);
            }

            if ($account->isEmployeeWalletsPayable()) {
                throw AccountDoesNotFitMethod::employeeWalletsPayable((string) $account->name, $field);
            }

            if ($account->kind === AccountKind::Payable) {
                if ($type === OperationType::Deposit || $type === OperationType::Withdrawal || $type === OperationType::Exchange) {
                    throw OperationRefused::notOnPayable($type->label(), (string) $account->name, $field);
                }

                continue;
            }

            $custodyAllowed = $type === OperationType::Opening || $type === OperationType::Adjustment;

            if (! $custodyAllowed && ! $account->kind->spendable()) {
                throw AccountDoesNotFitMethod::custody((string) $account->name, $field);
            }
        }
    }

    /**
     * The receivable operations' sides — TREASURY-DESIGN §٢٦. One side is always a party's
     * receivable; the other is a money account when money moves, and another party (or nothing,
     * with a category) when it does not. Every older type keeps the rules above.
     */
    private function guardReceivableSides(OperationType $type, ?TreasuryAccount $from, ?TreasuryAccount $to): void
    {
        if (! $type->isReceivable()) {
            return;
        }

        [$party, $partyField, $other, $otherField] = match ($type) {
            OperationType::ReceivableReceipt, OperationType::ReceivableCredit => [$from, 'from_account_id', $to, 'to_account_id'],
            default => [$to, 'to_account_id', $from, 'from_account_id'],
        };

        if ($party === null || ! $party->isReceivable()) {
            throw AccountDoesNotFitMethod::notReceivable((string) $party?->name, $partyField);
        }

        if ($other === null) {
            return;
        }

        $movesMoney = $type !== OperationType::ReceivableCharge && $type !== OperationType::ReceivableCredit;

        if ($movesMoney && (! $other->kind->spendable() || $other->isEzone())) {
            throw AccountDoesNotFitMethod::notSpendable((string) $other->name, $otherField);
        }

        if (! $movesMoney && ! $other->isReceivable()) {
            throw AccountDoesNotFitMethod::notReceivable((string) $other->name, $otherField);
        }
    }

    /**
     * A debt with no money moving has another side: another party, or a category — income when
     * the party owes us, expense when we owe them. Exactly one of the two.
     */
    private function guardCounter(
        OperationType $type,
        ?TreasuryAccount $from,
        ?TreasuryAccount $to,
        ?ExpenseCategory $category,
    ): void {
        $otherParty = $type === OperationType::ReceivableCharge ? $from : $to;

        if (($otherParty === null) === ($category === null)) {
            throw OperationRefused::counterRequired();
        }
    }

    /**
     * «تصحيح حركة مالية» against a known line: money that came into the account it now leaves,
     * still standing, no more than the line, and not corrected already. The lock on the account
     * makes the last check safe — two corrections of the same line wait for each other.
     */
    private function guardCorrection(OperationData $data, ?TreasuryAccount $from): void
    {
        $line = TreasuryMovement::query()->with('reversedBy')->findOrFail($data->correctsMovementId);

        if ($from === null || (int) $line->account_id !== (int) $from->getKey()) {
            throw OperationRefused::correctionOffAnotherAccount();
        }

        if ($line->direction !== MovementDirection::In || $line->isReversal() || $line->reversedBy !== null) {
            throw OperationRefused::correctionNotAnIncomingLine();
        }

        if (bccomp((string) $data->amount, (string) $line->amount, Money::SCALE) > 0) {
            throw OperationRefused::correctionExceedsLine((string) $line->amount);
        }

        if ($line->correctedBy()->exists()) {
            throw OperationRefused::alreadyCorrected();
        }
    }

    /**
     * USD-ACCOUNTS §٣: a transfer moves one amount, so both sides share a currency; «صرف عملة»
     * is the only way across, so its sides never do. An expense from dollars goes, with a rate —
     * {@see dollarExpense()}.
     */
    private function guardCurrencies(OperationType $type, ?TreasuryAccount $from, ?TreasuryAccount $to): void
    {
        $oneAmount = $type === OperationType::Transfer || $type->isReceivable();

        if ($oneAmount && $from !== null && $to !== null && $from->currency !== $to->currency) {
            throw OperationRefused::transferAcrossCurrencies();
        }

        if ($type === OperationType::Exchange && $from !== null && $to !== null && $from->currency === $to->currency) {
            throw OperationRefused::exchangeNeedsTwoCurrencies();
        }

    }

    /**
     * An expense out of a dollar account — USD-ACCOUNTS.md §٨: `amount` in dollars as it left,
     * `rate` dinars per dollar (the form offers «سعر النظام»), and `counter_amount` what it came to
     * in dinars — the figure «المصاريف» adds. Every other expense carries neither.
     *
     * @return array{0: ?string, 1: ?string} [counter_amount, rate]
     *
     * @throws OperationRefused
     */
    private function dollarExpense(OperationData $data, TreasuryAccount $from, string $amount): array
    {
        if ($data->rate === null) {
            throw OperationRefused::dollarExpenseNeedsRate((string) $from->name);
        }

        return [Money::round(bcmul($amount, $data->rate, 8)), $data->rate];
    }

    /**
     * «صرف عملة»'s figures, in the operation's terms: `amount` left `$from` in its currency,
     * `counter_amount` arrived in the other's, and `rate` is dinars per dollar either way.
     *
     * @return array{0: string, 1: string, 2: string}
     */
    private function exchange(OperationData $data, TreasuryAccount $from): array
    {
        $buyingDollars = ! $from->isDollar();

        $figures = ExchangeRate::figures(
            lyd: $buyingDollars ? $data->amount : $data->counterAmount,
            usd: $buyingDollars ? $data->counterAmount : $data->amount,
            rate: $data->rate,
        );

        return $buyingDollars
            ? [$figures['lyd'], $figures['usd'], $figures['rate']]
            : [$figures['usd'], $figures['lyd'], $figures['rate']];
    }

    /**
     * One opening per account, and nothing by hand dated before the account's latest count —
     * its opening, or its latest «جرد الحساب» ({@see CheckpointFloor}). A payable's opening left
     * it, so either side counts.
     *
     * **والافتتاحُ لحسابٍ لم يتحرّك بعد وحده.** حسابٌ استقبل مالاً — دفعاتٌ استُوردت، إيداعٌ
     * سبق — رصيدُه قائمٌ بحركاته، وافتتاحٌ فوقها يعدّ ذلك المال مرّتين.
     */
    private function guardCheckpoints(
        OperationData $data,
        ?TreasuryAccount $from,
        ?TreasuryAccount $to,
    ): void {
        foreach (array_filter([$from, $to]) as $account) {
            // An expense is warned about, not refused: a receipt that turns up after the count
            // still happened. The person confirms and the count is left as it was.
            if ($data->type === OperationType::Expense) {
                $checkpoint = $this->floor->before($account, $data->occurredAt);

                if ($checkpoint !== null && ! $data->confirmBeforeCount) {
                    throw OperationRefused::expenseBeforeCount(
                        (string) $account->name,
                        $checkpoint->type,
                        $checkpoint->occurred_at->format('Y-m-d H:i'),
                        (string) $data->amount,
                    );
                }

                continue;
            }

            if ($data->type !== OperationType::Opening) {
                $this->floor->guard($account, $data->occurredAt, 'occurred_at');

                continue;
            }

            $opened = TreasuryOperation::query()
                ->where('type', OperationType::Opening->value)
                ->where(fn ($q) => $q->where('to_account_id', $account->getKey())
                    ->orWhere('from_account_id', $account->getKey()))
                ->exists();

            if ($opened) {
                throw OperationRefused::openingExists((string) $account->name);
            }

            if ($account->movements()->exists()) {
                throw OperationRefused::accountHasMovements((string) $account->name);
            }
        }
    }

    /**
     * The category an expense names, or the counter category of a receivable debt: income for
     * «تسجيل دين لنا», expense for an expense and for «تسجيل دين علينا».
     */
    private function category(OperationData $data): ?ExpenseCategory
    {
        $takesCategory = $data->type === OperationType::Expense
            || $data->type === OperationType::ReceivableCharge
            || $data->type === OperationType::ReceivableCredit;

        if (! $takesCategory || $data->categoryId === null) {
            return null;
        }

        $category = ExpenseCategory::query()->findOrFail($data->categoryId);

        if (! $category->is_active) {
            throw OperationRefused::categoryInactive((string) $category->name);
        }

        $wantsIncome = $data->type === OperationType::ReceivableCharge;

        if ($category->isIncome() !== $wantsIncome) {
            throw OperationRefused::categoryWrongKind((string) $category->name, $wantsIncome);
        }

        if ($category->requires_employee && $data->employeeId === null) {
            throw OperationRefused::categoryNeedsEmployee((string) $category->name);
        }

        return $category;
    }

    /**
     * «جرد الحساب»: the balance found against the balance recorded, and the difference written.
     *
     * The account arrives as `to_account_id` and leaves on whichever side the difference falls:
     * a surplus goes in, a shortfall comes out. Both figures are kept on the operation.
     *
     * **ورصيدُ النظام رصيدُ لحظة الجرد لا رصيدُ اليوم.** جردٌ بتاريخٍ مضى يُقاس بحركاتٍ مؤرَّخةٍ
     * فيه أو قبله وحدها، وذلك الرقمُ هو `system_balance` المحفوظ.
     *
     * **A payable is counted as what is owed**, a figure people say as a positive number; the
     * balance it means is that number below zero, and that is what is kept. A receivable counted
     * as owed to us («لنا») keeps the number above zero instead (§٢٦).
     *
     * @return array{0: string, 1: ?TreasuryAccount, 2: ?TreasuryAccount, 3: string, 4: string}
     */
    private function adjustment(OperationData $data, TreasuryAccount $account): array
    {
        $system = $this->balances->asOf((int) $account->getKey(), $data->occurredAt);
        $counted = Money::round((string) $data->countedBalance);

        if (! $account->kind->holdsMoney() && ! $data->owedToUs) {
            $counted = Money::round(bcmul($counted, '-1', Money::SCALE));
        }

        $difference = Money::round(bcsub($counted, $system, 8));

        if (bccomp($difference, '0', Money::SCALE) === 0) {
            throw OperationRefused::balanceUnchanged((string) $account->name);
        }

        return bccomp($difference, '0', Money::SCALE) > 0
            ? [$difference, null, $account, $system, $counted]
            : [bcmul($difference, '-1', Money::SCALE), $account, null, $system, $counted];
    }

    private function guardBalance(TreasuryAccount $from, string $amount, ?int $actorId): void
    {
        $balance = $this->balances->of((int) $from->getKey());

        if (bccomp($amount, $balance, Money::SCALE) > 0) {
            // الرقمُ لمن يراه وحده — {@see BalanceVisibility}.
            throw InsufficientBalance::make(
                (string) $from->name,
                $this->visibility->allows($from, $actorId) ? $balance : null,
                $amount,
            );
        }
    }

    private function writeMovements(
        TreasuryOperation $operation,
        ?TreasuryAccount $from,
        ?TreasuryAccount $to,
        ?int $actorId,
    ): void {
        // «تسجيل دين علينا» against an expense category is an expense bought on credit, and
        // «المصاريف» reads it as one.
        $kind = $operation->type === OperationType::ReceivableCredit && $operation->category_id !== null
            ? MovementKind::Expense
            : $operation->type->movementKind();

        // Every operation moves one amount, but «صرف عملة», whose receiving side is in the other
        // currency. An expense out of dollars carries its dinars for «المصاريف» (§٨).
        $dinars = $operation->type === OperationType::Expense && $operation->counter_amount !== null
            ? (string) $operation->counter_amount
            : null;

        $movement = fn (TreasuryAccount $account, MovementDirection $direction, ?TreasuryAccount $other) => new MovementData(
            accountId: (int) $account->getKey(),
            direction: $direction,
            kind: $kind,
            amount: $direction === MovementDirection::In && $operation->counter_amount !== null
                ? (string) $operation->counter_amount
                : (string) $operation->amount,
            dinarAmount: $dinars,
            occurredAt: $operation->occurred_at,
            sourceType: AuditSubject::TreasuryOperation->value,
            sourceId: (int) $operation->getKey(),
            notes: $operation->notes,
            recordedBy: $actorId,
            operationId: (int) $operation->getKey(),
            counterpartAccountId: $other === null ? null : (int) $other->getKey(),
        );

        if ($from !== null) {
            ($this->post)($movement($from, MovementDirection::Out, $to));
        }

        if ($to !== null) {
            ($this->post)($movement($to, MovementDirection::In, $from));
        }
    }
}
