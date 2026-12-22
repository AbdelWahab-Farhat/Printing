<?php

declare(strict_types=1);

namespace App\Domain\PurchaseOrder\DTOs;

use App\Domain\Order\Enums\PaymentMethod;

/**
 * The vendor's cash handed back with the return itself, into a drawer the user names.
 * Docs/superpowers/specs/2026-12-19-return-refund-now-design.md.
 */
final readonly class ReturnCashRefund
{
    public function __construct(
        public PaymentMethod $method,
        public int $treasuryAccountId,
        /** Two places, in the order's currency. */
        public string $amount,
        public ?string $reference,
    ) {}
}
