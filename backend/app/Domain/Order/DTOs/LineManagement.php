<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Order\Support\ManageLineFields;

/**
 * Everything «إدارة بنود الطلبية» may do to one order, as {@see ManageLineFields} worked it out.
 *
 * **The description and the rules are the same object**, as they are for a status change: the
 * resource sends {@see toArray()}, the request derives its validation from {@see fields()}, and
 * the action refuses whatever {@see ManageLineFields::refusals()} finds against the same fields.
 */
final readonly class LineManagement
{
    /**
     * @param  list<ManagedLine>  $lines
     * @param  list<TransitionField>  $notices  sentences for the whole screen, never answered
     */
    public function __construct(
        public bool $available,
        public ?string $reason,
        public array $lines,
        public array $notices,
    ) {}

    public function line(int $id): ?ManagedLine
    {
        foreach ($this->lines as $line) {
            if ($line->id === $id) {
                return $line;
            }
        }

        return null;
    }

    /**
     * Every box of every line, in screen order.
     *
     * @return list<TransitionField>
     */
    public function fields(): array
    {
        return array_merge(...array_map(fn (ManagedLine $line): array => $line->fields, $this->lines));
    }

    public function field(string $key): ?TransitionField
    {
        foreach ($this->fields() as $field) {
            if ($field->key === $key) {
                return $field;
            }
        }

        return null;
    }

    /**
     * What the order resource sends as `manage_lines`.
     *
     * @return array<string, mixed>
     */
    public function toArray(): array
    {
        return [
            'available' => $this->available,
            'reason' => $this->reason,
            'lines' => array_map(fn (ManagedLine $line): array => $line->toArray(), $this->lines),
            'notices' => array_map(fn (TransitionField $notice): array => $notice->toArray(), $this->notices),
        ];
    }
}
