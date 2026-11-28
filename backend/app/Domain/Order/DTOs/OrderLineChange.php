<?php

declare(strict_types=1);

namespace App\Domain\Order\DTOs;

use App\Domain\Order\Support\ManageLineFields;

/**
 * What «إدارة بنود الطلبية» sent for one line: only the boxes that changed, so either may be null.
 *
 * Keyed by the line's id, never its position, so a refusal finds its way back to the box it is
 * about. {@see answers()} lays it out the way {@see ManageLineFields} keys its fields.
 */
final readonly class OrderLineChange
{
    public function __construct(
        public int $itemId,
        public ?string $quantity = null,
        public ?string $stockQuantity = null,
    ) {}

    /**
     * @param  list<self>  $changes
     * @return array<string, string> `lines.{id}.quantity` / `lines.{id}.stock_quantity` => answer
     */
    public static function answers(array $changes): array
    {
        $answers = [];

        foreach ($changes as $change) {
            if ($change->quantity !== null) {
                $answers["lines.{$change->itemId}.quantity"] = $change->quantity;
            }

            if ($change->stockQuantity !== null) {
                $answers["lines.{$change->itemId}.stock_quantity"] = $change->stockQuantity;
            }
        }

        return $answers;
    }
}
