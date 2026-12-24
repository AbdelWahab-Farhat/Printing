<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet;

use App\Domain\EmployeeWallet\Actions\AdjustEmployeeWallet;
use App\Domain\EmployeeWallet\Actions\ApproveWithdrawalRequest;
use App\Domain\EmployeeWallet\Actions\CancelWithdrawalRequest;
use App\Domain\EmployeeWallet\Actions\CreditEmployeeWallet;
use App\Domain\EmployeeWallet\Actions\RecordEmployeeMoney;
use App\Domain\EmployeeWallet\Actions\RejectWithdrawalRequest;
use App\Domain\EmployeeWallet\Actions\RequestWithdrawal;
use App\Domain\EmployeeWallet\Actions\ReverseEmployeeWalletEntry;
use App\Domain\EmployeeWallet\Actions\SaveBankAccount;
use App\Domain\EmployeeWallet\DTOs\BankAccountData;
use App\Domain\EmployeeWallet\DTOs\EmployeeCreditData;
use App\Domain\EmployeeWallet\DTOs\EmployeeMoneyData;
use App\Domain\EmployeeWallet\DTOs\WalletFigures;
use App\Domain\EmployeeWallet\DTOs\WithdrawalApprovalData;
use App\Domain\EmployeeWallet\DTOs\WithdrawalRequestData;
use App\Domain\EmployeeWallet\Enums\EmployeeWalletEntryType;
use App\Domain\EmployeeWallet\Events\EmployeeWalletMoved;
use App\Domain\EmployeeWallet\Events\WithdrawalDecided;
use App\Domain\EmployeeWallet\Events\WithdrawalRequested;
use App\Domain\EmployeeWallet\Exceptions\OwnWalletRefused;
use App\Domain\EmployeeWallet\Models\EmployeeBankAccount;
use App\Domain\EmployeeWallet\Models\EmployeeWalletEntry;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\EmployeeWallet\Queries\EmployeeWalletBalances;
use App\Domain\EmployeeWallet\Queries\EmployeeWalletHolds;
use App\Domain\EmployeeWallet\Queries\WithdrawalRequests;
use App\Domain\EmployeeWallet\Support\BusinessDay;
use App\Domain\EmployeeWallet\Support\OwnWalletRule;
use App\Domain\Identity\Enums\EmployeeServiceType;
use App\Domain\Identity\Models\User;
use App\Domain\Treasury\Models\ExpenseCategory;
use App\Domain\Treasury\TreasuryService;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;

/**
 * باب «محفظة الموظف» — Docs/employees/EMPLOYEE-WALLET-DESIGN.md.
 *
 * **سياقٌ مستقلّ عن محفظة الزبون**: تلك مربوطةٌ بالطلبيات وفيها مال حقيقي، وهذا العمل لا يمسّها. هذا
 * السياق يعتمد على `Treasury` و`Identity` وحدهما، ولا يعرف من يناديه: الإشعارات تصغي لحدثه، والتذكرة
 * تدخل من {@see payForService()}.
 *
 * **كلُّ كتابةٍ تمرّ بهذا الباب**، لأن قاعدة «لا تحرّك محفظتك بنفسك» وإعلانَ الحركة يسكنان هنا مرّةً
 * واحدة بدل أن يتذكّرهما كل فعل.
 */
final class EmployeeWalletService
{
    /** Every automatic salary's token starts with this; app-sent tokens never do. */
    public const SALARY_TOKEN_PREFIX = 'salary:';

    public function __construct(
        private readonly EmployeeWalletBalances $balances,
        private readonly RecordEmployeeMoney $money,
        private readonly CreditEmployeeWallet $credit,
        private readonly AdjustEmployeeWallet $adjust,
        private readonly ReverseEmployeeWalletEntry $reverse,
        private readonly TreasuryService $treasury,
        private readonly EmployeeWalletHolds $holds,
        private readonly WithdrawalRequests $requests,
        private readonly RequestWithdrawal $request,
        private readonly CancelWithdrawalRequest $cancel,
        private readonly ApproveWithdrawalRequest $approve,
        private readonly RejectWithdrawalRequest $reject,
        private readonly SaveBankAccount $saveBankAccount,
    ) {}

    public function balanceOf(int $userId): string
    {
        return $this->balances->of($userId);
    }

    /** The balance, what an open request reserves of it, and what is left. */
    public function figuresOf(int $userId): WalletFigures
    {
        return new WalletFigures($this->balances->of($userId), $this->holds->of($userId));
    }

    /** أيحرّك هذا الموظفُ هذه المحفظة — {@see OwnWalletRule}. */
    public function mayMove(User $actor, int $userId): bool
    {
        return OwnWalletRule::allows($actor, $userId);
    }

    // ── الكتابة ──────────────────────────────────────────────────────────────────────────

    public function deposit(int $userId, EmployeeMoneyData $data, User $actor): EmployeeWalletEntry
    {
        $this->guardNotOwn($actor, $userId);

        return $this->announced(
            ($this->money)($userId, EmployeeWalletEntryType::Deposit, $data, (int) $actor->getKey()),
            $actor,
        );
    }

    /**
     * @param  bool  $mayGoBelowZero  the actor holds `users.wallet.below_zero` — an advance may
     *                                then leave the wallet negative ({@see RecordEmployeeMoney})
     */
    public function withdraw(int $userId, EmployeeMoneyData $data, User $actor, bool $mayGoBelowZero = false): EmployeeWalletEntry
    {
        $this->guardNotOwn($actor, $userId);

        return $this->announced(
            ($this->money)($userId, EmployeeWalletEntryType::Withdrawal, $data, (int) $actor->getKey(), $mayGoBelowZero),
            $actor,
        );
    }

    public function credit(int $userId, EmployeeCreditData $data, User $actor): EmployeeWalletEntry
    {
        $this->guardNotOwn($actor, $userId);

        return $this->announced(($this->credit)($userId, $data, (int) $actor->getKey()), $actor);
    }

    /**
     * أجرُ خدمةٍ انتهت، يكتبه النظام في معاملة مَن يناديه — SERVICE-PAY-DESIGN §٤.
     *
     * **لا تمرّ بقاعدة «لا تحرّك محفظتك»**: الكاتب هو النظام لا `$actor`، وهو هنا يوقّع السطر فقط.
     * و`$reference` فريدٌ في المحفظة، فلا يُكتب العمل نفسه مرتين.
     */
    public function payForService(
        int $userId,
        EmployeeServiceType $service,
        string $amount,
        string $reference,
        string $notes,
        ?User $actor,
    ): EmployeeWalletEntry {
        $category = $this->treasury->categoryWithCode(match ($service) {
            EmployeeServiceType::Design => ExpenseCategory::DESIGN_PAY,
        });

        return $this->announced(
            ($this->credit)($userId, new EmployeeCreditData(
                amount: $amount,
                categoryId: (int) $category->getKey(),
                notes: $notes,
                clientToken: $reference,
                bySystem: true,
            ), $actor === null ? null : (int) $actor->getKey()),
            $actor,
        );
    }

    /**
     * One month's salary, written by the monthly run — EMPLOYEE-WALLET-DESIGN §١٤.
     *
     * Like {@see payForService()}, the system is the writer, so the "not your own wallet" rule
     * does not apply and nobody signs the line. `$monthKey` (`2026-11`, the month worked) goes
     * into the client token, which is unique per wallet: a month is never paid twice, and a
     * reversed salary is not paid again, because the reversal keeps the original row.
     */
    public function paySalary(int $userId, string $amount, string $monthKey, string $notes): EmployeeWalletEntry
    {
        $category = $this->treasury->categoryWithCode(ExpenseCategory::SALARY);

        return $this->announced(
            ($this->credit)($userId, new EmployeeCreditData(
                amount: $amount,
                categoryId: (int) $category->getKey(),
                notes: $notes,
                clientToken: self::salaryToken($monthKey),
                bySystem: true,
            ), null),
            null,
        );
    }

    /** The client token of the automatic salary for a month worked (`2026-11`). */
    public static function salaryToken(string $monthKey): string
    {
        return self::SALARY_TOKEN_PREFIX.$monthKey;
    }

    /**
     * @param  bool  $mayGoBelowZero  the actor holds `users.wallet.below_zero` — a debit may then
     *                                leave the wallet negative ({@see AdjustEmployeeWallet})
     */
    public function adjust(
        int $userId,
        string $amount,
        bool $credit,
        string $reason,
        ?string $clientToken,
        User $actor,
        bool $mayGoBelowZero = false,
    ): EmployeeWalletEntry {
        $this->guardNotOwn($actor, $userId);

        return $this->announced(
            ($this->adjust)($userId, $amount, $credit, $reason, $clientToken, (int) $actor->getKey(), $mayGoBelowZero),
            $actor,
        );
    }

    public function reverse(EmployeeWalletEntry $entry, string $reason, User $actor): EmployeeWalletEntry
    {
        $this->guardNotOwn($actor, (int) $entry->user_id);

        return $this->announced(($this->reverse)($entry, $reason, (int) $actor->getKey()), $actor);
    }

    // ── Withdrawal requests ──────────────────────────────────────────────────────────────

    /** The employee asks for their own money. Nobody asks for somebody else. */
    public function requestWithdrawal(User $employee, WithdrawalRequestData $data): EmployeeWithdrawalRequest
    {
        $request = ($this->request)((int) $employee->getKey(), $data);

        if ($request->wasRecentlyCreated) {
            WithdrawalRequested::dispatch(
                (int) $request->getKey(),
                (int) $request->user_id,
                (string) $employee->name,
            );
        }

        return $request;
    }

    public function cancelWithdrawal(EmployeeWithdrawalRequest $request): EmployeeWithdrawalRequest
    {
        return ($this->cancel)($request);
    }

    /**
     * Pays a request. The employee is told that the request was paid, and not told a second time
     * that the wallet moved, so the ledger entry is not {@see announced()}.
     */
    public function approveWithdrawal(
        EmployeeWithdrawalRequest $request,
        WithdrawalApprovalData $data,
        User $actor,
    ): EmployeeWithdrawalRequest {
        $this->guardNotOwn($actor, (int) $request->user_id);

        [$request, $paidNow] = ($this->approve)($request, $data, (int) $actor->getKey());

        if ($paidNow) {
            $this->announceDecision($request, approved: true, actor: $actor);
        }

        return $request;
    }

    public function rejectWithdrawal(EmployeeWithdrawalRequest $request, string $reason, User $actor): EmployeeWithdrawalRequest
    {
        $this->guardNotOwn($actor, (int) $request->user_id);

        $request = ($this->reject)($request, $reason, (int) $actor->getKey());

        $this->announceDecision($request, approved: false, actor: $actor);

        return $request;
    }

    public function openRequestOf(int $userId): ?EmployeeWithdrawalRequest
    {
        return $this->requests->openOf($userId);
    }

    public function openRequestCount(): int
    {
        return $this->requests->openCount();
    }

    /**
     * @return LengthAwarePaginator<int, EmployeeWithdrawalRequest>
     */
    public function requestsOf(int $userId, ?string $status, int $perPage): LengthAwarePaginator
    {
        return $this->requests->of($userId, $status, $perPage);
    }

    /**
     * @param  array{status?: ?string, user_id?: ?int, q?: ?string}  $filters
     * @return LengthAwarePaginator<int, EmployeeWithdrawalRequest>
     */
    public function requestQueue(array $filters, int $perPage): LengthAwarePaginator
    {
        return $this->requests->queue($filters, $perPage);
    }

    // ── The saved bank account ───────────────────────────────────────────────────────────

    public function bankAccountOf(int $userId): ?EmployeeBankAccount
    {
        return EmployeeBankAccount::query()->where('user_id', $userId)->first();
    }

    public function saveBankAccount(int $userId, BankAccountData $data): EmployeeBankAccount
    {
        return ($this->saveBankAccount)($userId, $data);
    }

    /** Removing what is not there is not an error: it is the same tap twice. */
    public function removeBankAccount(int $userId): void
    {
        $this->bankAccountOf($userId)?->delete();
    }

    // ── القراءة ──────────────────────────────────────────────────────────────────────────

    /**
     * سطور محفظةٍ واحدة، الأحدث أولاً.
     *
     * @param  array{type?: ?string, from?: ?string, to?: ?string}  $filters
     * @return LengthAwarePaginator<int, EmployeeWalletEntry>
     */
    public function entriesOf(int $userId, array $filters, int $perPage): LengthAwarePaginator
    {
        return $this->filtered($filters)
            ->where('user_id', $userId)
            ->with(['recorder', 'treasuryAccount', 'category', 'reversal', 'reversedEntry'])
            ->orderByDesc('id')
            ->paginate($perPage);
    }

    /**
     * «حركات محافظ الموظفين» — كل المحافظ في صفحة، الأحدث أولاً.
     *
     * @param  array{type?: ?string, from?: ?string, to?: ?string, user_id?: ?int, q?: ?string}  $filters
     * @return LengthAwarePaginator<int, EmployeeWalletEntry>
     */
    public function allEntries(array $filters, int $perPage): LengthAwarePaginator
    {
        return $this->filtered($filters)
            ->when($filters['user_id'] ?? null, fn ($q, $id) => $q->where('user_id', $id))
            ->when(trim((string) ($filters['q'] ?? '')), fn ($q, $term) => $q->whereHas('employee', fn ($e) => $e
                ->where(fn ($match) => $match
                    ->where('name', 'ilike', "%{$term}%")
                    ->orWhere('phone', 'ilike', "%{$term}%")
                    ->orWhere('employee_code', 'ilike', "%{$term}%"))))
            ->with(['employee', 'recorder', 'treasuryAccount', 'category', 'reversal', 'reversedEntry'])
            ->orderByDesc('id')
            ->paginate($perPage);
    }

    /**
     * @param  array{type?: ?string, from?: ?string, to?: ?string}  $filters
     * @return Builder<EmployeeWalletEntry>
     */
    private function filtered(array $filters): Builder
    {
        return EmployeeWalletEntry::query()
            ->when($filters['type'] ?? null, fn ($q, $type) => $type === EmployeeWalletEntryType::ADJUSTMENT_FILTER
                ? $q->whereIn('type', [
                    EmployeeWalletEntryType::AdjustmentCredit->value,
                    EmployeeWalletEntryType::AdjustmentDebit->value,
                ])
                : $q->where('type', $type))
            // أيامُ المحلّ بتوقيت طرابلس، لا أيامُ UTC.
            ->when($filters['from'] ?? null, fn ($q, $from) => $q->where('occurred_at', '>=', BusinessDay::start($from)))
            ->when($filters['to'] ?? null, fn ($q, $to) => $q->where('occurred_at', '<=', BusinessDay::end($to)));
    }

    private function guardNotOwn(User $actor, int $userId): void
    {
        if (! $this->mayMove($actor, $userId)) {
            throw OwnWalletRefused::make();
        }
    }

    private function announceDecision(EmployeeWithdrawalRequest $request, bool $approved, User $actor): void
    {
        WithdrawalDecided::dispatch(
            (int) $request->getKey(),
            (int) $request->user_id,
            $approved,
            (int) $actor->getKey(),
        );
    }

    /**
     * يعلن الحركة بعد أن التزمت معاملتها. الإعادةُ بالرمز نفسه لا سطرَ جديداً فيها ولا خبر.
     */
    private function announced(EmployeeWalletEntry $entry, ?User $actor): EmployeeWalletEntry
    {
        if ($entry->wasRecentlyCreated) {
            EmployeeWalletMoved::dispatch(
                (int) $entry->getKey(),
                (int) $entry->user_id,
                $entry->type->value,
                $entry->isCredit(),
                $actor === null ? null : (int) $actor->getKey(),
            );
        }

        return $entry;
    }
}
