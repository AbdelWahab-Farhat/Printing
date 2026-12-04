<?php

declare(strict_types=1);

namespace App\Domain\Treasury\DTOs;

use App\Domain\Treasury\Enums\OperationType;
use App\Domain\Treasury\Support\ExchangeRate;
use App\Domain\Treasury\Support\Money;
use Illuminate\Support\Carbon;

/**
 * What the treasury screen sends for a hand operation.
 *
 * `amount` is absent for «جرد الحساب»: a count names the balance found, and the difference is
 * worked out under the lock — `countedBalance` carries it. And it may be absent for «صرف عملة»,
 * when the other two of its three figures were sent instead.
 */
final readonly class OperationData
{
    /** `balance_side` on a receivable's opening or count: the party owes us. */
    public const OWED_TO_US = 'owed_to_us';

    /** `balance_side`: we owe the party — the default. */
    public const WE_OWE = 'we_owe';

    public function __construct(
        public OperationType $type,
        public ?string $amount,
        public ?int $fromAccountId,
        public ?int $toAccountId,
        public ?int $categoryId,
        public ?int $employeeId,
        public ?string $countedBalance,
        public Carbon $occurredAt,
        public ?string $notes,
        // رمزُ الإرسال من التطبيق — الرمزُ نفسه مرّةً ثانية يُرجع العمليةَ الأولى.
        public ?string $clientToken = null,
        // «تحويل Ezone إلى المصرف» وحده يُخرج المالَ من «Ezone» — لا يأتي من طلبٍ أبداً.
        public bool $ezonePayout = false,
        // «صرف عملة» alone: what arrived, and dinars per dollar. With `amount`, any two of the
        // three are enough — the Action works out the third once it knows which side is dollars.
        public ?string $counterAmount = null,
        public ?string $rate = null,
        // An expense dated before the account's latest count: the person saw the warning and
        // records it anyway.
        public bool $confirmBeforeCount = false,
        // «تصحيح حركة مالية»: the line whose money really reached the party, when it is known.
        public ?int $correctsMovementId = null,
        // A receivable's opening or count: the figure is owed to us («لنا»), not by us. Off, it is
        // what we owe («علينا») — what every opening of a payable meant before §٢٦.
        public bool $owedToUs = false,
    ) {}

    /**
     * @param  array<string, mixed>  $validated
     */
    public static function fromArray(array $validated): self
    {
        $type = OperationType::from((string) $validated['type']);
        $notes = trim((string) ($validated['notes'] ?? ''));

        return new self(
            type: $type,
            amount: isset($validated['amount']) ? Money::normalize($validated['amount']) : null,
            fromAccountId: self::id($validated['from_account_id'] ?? null),
            toAccountId: self::id($validated['to_account_id'] ?? null),
            categoryId: self::id($validated['category_id'] ?? null),
            employeeId: self::id($validated['employee_id'] ?? null),
            countedBalance: isset($validated['counted_balance'])
                ? Money::normalize($validated['counted_balance'])
                : null,
            occurredAt: self::moment(trim((string) ($validated['occurred_at'] ?? '')), $type),
            notes: $notes !== '' ? $notes : null,
            clientToken: isset($validated['client_token']) && $validated['client_token'] !== ''
                ? (string) $validated['client_token']
                : null,
            counterAmount: isset($validated['counter_amount']) ? Money::normalize($validated['counter_amount']) : null,
            rate: isset($validated['rate']) ? ExchangeRate::normalize($validated['rate']) : null,
            confirmBeforeCount: (bool) ($validated['confirm_before_count'] ?? false),
            correctsMovementId: self::id($validated['corrects_movement_id'] ?? null),
            owedToUs: ($validated['balance_side'] ?? null) === self::OWED_TO_US,
        );
    }

    /**
     * متى وقعت العملية — والآن إن لم تُذكر.
     *
     * **والعدُّ بيومٍ بلا ساعة يقع آخرَ ذلك اليوم.** الافتتاحُ والجرد يُعدّان عند الإقفال
     * (TREASURY-DESIGN §١١)، فجردُ «٣٠ سبتمبر» يشهد بما كان في الدرج مساءه، بحركات يومه كلِّها،
     * ويقع في السجلّ بعدها. وإن كان اليومُ هو اليوم فالآن: العدُّ لا يقع في ساعةٍ لم تأتِ.
     */
    private static function moment(string $raw, OperationType $type): Carbon
    {
        if ($raw === '') {
            return Carbon::now();
        }

        $at = Carbon::parse($raw);
        $isCount = $type === OperationType::Opening || $type === OperationType::Adjustment;

        if (! $isCount || preg_match('/^\d{4}-\d{2}-\d{2}$/', $raw) !== 1) {
            return $at;
        }

        return $at->isToday() ? Carbon::now() : $at->endOfDay();
    }

    private static function id(mixed $value): ?int
    {
        return $value === null || $value === '' ? null : (int) $value;
    }
}
