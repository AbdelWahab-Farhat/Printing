<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\Enums;

/** How much of an order's received goods has gone back to the vendor. */
enum ReturnState: string
{
    case None = 'none';
    case Partial = 'partial';
    case Full = 'full';
}
