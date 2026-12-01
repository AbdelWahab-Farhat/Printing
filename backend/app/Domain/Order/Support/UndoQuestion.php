<?php

declare(strict_types=1);

namespace App\Domain\Order\Support;

use App\Domain\Order\DTOs\UndoAnswers;

/**
 * One question the undo dialog must have answered before the undo runs.
 *
 * Asked rather than assumed (owner, 2026-11-30): how many bags the press already printed, whether
 * a scrap was real or a typing mistake, whether money taken with the move stays, and whether the
 * printed bags of a partial delivery are still here.
 */
final readonly class UndoQuestion
{
    public const NUMBER = 'number';

    public const CHOICE = 'choice';

    public const YES_NO = 'yes_no';

    /**
     * @param  list<array{value: string, label: string}>  $options  for a choice
     */
    private function __construct(
        public string $key,
        public string $kind,
        public string $label,
        public ?string $hint,
        public array $options = [],
        public ?string $unit = null,
        public ?string $max = null,
    ) {}

    /** «كم طُبع؟» for one drawn line — what is printed becomes scrap (decision ١٣). */
    public static function printed(int $itemId, string $lineName, string $unit, string $drawn): self
    {
        return new self(
            key: "printed.{$itemId}",
            kind: self::NUMBER,
            label: "كم طُبع من «{$lineName}»؟",
            hint: 'المطبوع يُسجَّل هالكاً ولا يعود إلى المخزن، والباقي يرجع إلى الرفّ. اكتب ٠ إن لم يُطبع شيء.',
            unit: $unit,
            max: $drawn,
        );
    }

    /** A scrap on the order: real, or entered by mistake (decision ١٤). */
    public static function scrap(int $entryId, string $lineName, string $quantity, string $unit): self
    {
        return new self(
            key: "scrap.{$entryId}",
            kind: self::CHOICE,
            label: "هالك «{$lineName}»: {$quantity} {$unit}",
            hint: null,
            options: [
                ['value' => UndoAnswers::KEEP, 'label' => 'يبقى خسارة'],
                ['value' => UndoAnswers::REVERSE, 'label' => 'أُدخل خطأً — يُعكس ويرجع إلى المخزن'],
            ],
        );
    }

    /** Money recorded with the move being undone: kept or reversed, nothing pre-selected (decision ١٩). */
    public static function payment(string $amount): self
    {
        return new self(
            key: 'payment',
            kind: self::CHOICE,
            label: "المبلغ {$amount} د.ل سُجّل مع هذه الخطوة",
            hint: 'إن سُجّل على الطلبية الخطأ فاعكسه ثم سجّله على الطلبية الصحيحة، وإلا صار مسجّلاً مرّتين.',
            options: [
                ['value' => UndoAnswers::KEEP, 'label' => 'استُلم لهذه الطلبية — يبقى'],
                ['value' => UndoAnswers::REVERSE, 'label' => 'سُجّل خطأً — يُعكس'],
            ],
        );
    }

    /** A partial delivery wrote printed bags off; they come back only if they are here (decision ١٢). */
    public static function stillHasPrintedBags(string $summary): self
    {
        return new self(
            key: 'still_has_printed',
            kind: self::YES_NO,
            label: "هل ما زالت عندك الأكياس المطبوعة التي سُجّلت خسارة؟ ({$summary})",
            hint: 'لا: يُرفض التراجع، لأن الطلبية سترجع بكامل كمّيتها.',
        );
    }

    /** Whether `$answers` answers this question with something it accepts. */
    public function isAnsweredBy(UndoAnswers $answers): bool
    {
        if (! $answers->has($this->key)) {
            return false;
        }

        $value = $answers->get($this->key);

        return match ($this->kind) {
            self::NUMBER => is_numeric($value)
                && bccomp((string) $value, '0', 3) >= 0
                && ($this->max === null || bccomp((string) $value, $this->max, 3) <= 0),
            self::CHOICE => in_array($value, array_column($this->options, 'value'), true),
            self::YES_NO => filter_var($value, FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE) !== null,
            default => false,
        };
    }

    /** @return array<string, mixed> */
    public function toArray(): array
    {
        return [
            'key' => $this->key,
            'kind' => $this->kind,
            'label' => $this->label,
            'hint' => $this->hint,
            'options' => $this->options,
            'unit' => $this->unit,
            'max' => $this->max,
        ];
    }
}
