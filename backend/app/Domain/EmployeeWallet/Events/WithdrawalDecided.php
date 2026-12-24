<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Events;

use Illuminate\Foundation\Events\Dispatchable;

/** A withdrawal request was paid or refused. A cancellation is not announced: its owner did it. */
final class WithdrawalDecided
{
    use Dispatchable;

    public function __construct(
        public readonly int $requestId,
        public readonly int $employeeId,
        public readonly bool $approved,
        public readonly int $actorId,
    ) {}
}
