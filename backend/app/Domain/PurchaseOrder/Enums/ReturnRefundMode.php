<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Enums;

/** How the money side of a purchase return is worked out. */
enum ReturnRefundMode: string
{
    case ItemPrice = 'item_price';
    case WithCostShare = 'with_cost_share';
    case Custom = 'custom';

    public function label(): string
    {
        return match ($this) {
            self::ItemPrice => 'سعر الصنف',
            self::WithCostShare => 'سعر الصنف مع حصته من التكاليف',
            self::Custom => 'مبلغ آخر',
        };
    }
}
