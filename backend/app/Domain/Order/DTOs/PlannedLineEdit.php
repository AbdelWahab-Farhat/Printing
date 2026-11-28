<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Order\Actions\ManageOrderLines;
use App\Domain\Order\Models\OrderItem;

/**
 * One line as {@see ManageOrderLines} will leave it: every figure before and after, worked out
 * before anything is written, so the preview and the save are the same arithmetic.
 *
 * [$stockFigure] is what the line will draw from the shelf when its draw moves, in the shelf's
 * unit; null when the draw stays as it is (or there is none). [$stockField] is the box that asked
 * for that move, so a shelf that cannot cover it is refused under the right line.
 */
final readonly class PlannedLineEdit
{
    public function __construct(
        public OrderItem $item,
        public string $oldQuantity,
        public string $newQuantity,
        public ?string $oldStockQuantity,
        public ?string $newStockQuantity,
        public ?string $stockFigure,
        public string $stockField,
        public ?string $oldUnitPrice,
        public ?string $newUnitPrice,
        public ?string $oldLineTotal,
        public ?string $newLineTotal,
    ) {}

    public function quantityMoved(): bool
    {
        return bccomp($this->oldQuantity, $this->newQuantity, 3) !== 0;
    }

    public function redraws(): bool
    {
        return $this->stockFigure !== null;
    }

    /**
     * @return array<string, mixed>
     */
    public function toArray(): array
    {
        return [
            'id' => (int) $this->item->getKey(),
            'title' => "{$this->item->product_name} — {$this->item->variant_label}",
            'unit' => $this->item->pricing_unit->label(),
            'stock_unit' => $this->item->stockUnit()->label(),
            'quantity_before' => $this->oldQuantity,
            'quantity_after' => $this->newQuantity,
            'stock_quantity_before' => $this->oldStockQuantity,
            'stock_quantity_after' => $this->newStockQuantity,
            'unit_price_before' => $this->oldUnitPrice,
            'unit_price_after' => $this->newUnitPrice,
            'line_total_before' => $this->oldLineTotal,
            'line_total_after' => $this->newLineTotal,
        ];
    }
}
