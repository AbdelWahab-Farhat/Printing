<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Order\Actions\ManageOrderLines;

/**
 * Everything one save of «إدارة بنود الطلبية» will change, worked out before it is written — what
 * the confirmation shows («الإجمالي: 330 ← 275») and what {@see ManageOrderLines} then applies.
 */
final readonly class LineEditPlan
{
    /**
     * @param  list<PlannedLineEdit>  $edits  only the lines whose quantity or draw moves
     */
    public function __construct(
        public array $edits,
        public string $oldItemsTotal,
        public string $newItemsTotal,
        public string $oldGrandTotal,
        public string $newGrandTotal,
    ) {}

    /**
     * @return array<string, mixed>
     */
    public function toArray(): array
    {
        return [
            'items_total_before' => $this->oldItemsTotal,
            'items_total_after' => $this->newItemsTotal,
            'grand_total_before' => $this->oldGrandTotal,
            'grand_total_after' => $this->newGrandTotal,
            'lines' => array_map(fn (PlannedLineEdit $edit): array => $edit->toArray(), $this->edits),
        ];
    }
}
