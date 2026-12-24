<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Events;

use Illuminate\Foundation\Events\Dispatchable;

/** An employee asked for money from their wallet, and somebody has to decide. */
final class WithdrawalRequested
{
    use Dispatchable;

    public function __construct(
        public readonly int $requestId,
        public readonly int $employeeId,
        public readonly string $employeeName,
    ) {}
}
