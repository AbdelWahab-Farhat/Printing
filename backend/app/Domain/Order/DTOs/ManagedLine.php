<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Order\Support\ManageLineFields;

/**
 * One line as "Manage order lines" describes it: what it is, what it costs now, and the boxes the
 * screen draws for it. Built by {@see ManageLineFields}.
 */
final readonly class ManagedLine
{
    /**
     * @param  list<TransitionField>  $fields
     */
    public function __construct(
        public int $id,
        public string $title,
        public ?string $unitPrice,
        public ?string $lineTotal,
        public array $fields,
    ) {}

    public function field(string $key): ?TransitionField
    {
        foreach ($this->fields as $field) {
            if ($field->key === $key) {
                return $field;
            }
        }

        return null;
    }

    /**
     * @return array<string, mixed>
     */
    public function toArray(): array
    {
        return [
            'id' => $this->id,
            'title' => $this->title,
            // Shown, never sent: the price follows the quantity on the server.
            'unit_price' => $this->unitPrice,
            'line_total' => $this->lineTotal,
            'fields' => array_map(fn (TransitionField $field): array => $field->toArray(), $this->fields),
        ];
    }
}
