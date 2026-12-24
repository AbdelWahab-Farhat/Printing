<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Queries;

use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;

/** Withdrawal requests as lists: one employee's own, and the queue finance works from. */
final class WithdrawalRequests
{
    /** The employee's open request, or null. There is never more than one. */
    public function openOf(int $userId): ?EmployeeWithdrawalRequest
    {
        return EmployeeWithdrawalRequest::query()
            ->where('user_id', $userId)
            ->where('status', WithdrawalRequestStatus::Pending)
            ->first();
    }

    public function openCount(): int
    {
        return EmployeeWithdrawalRequest::query()->where('status', WithdrawalRequestStatus::Pending)->count();
    }

    /**
     * One employee's requests, newest first. Who decided them is not loaded: the owner of a wallet
     * is not told who recorded its rows, and the same goes for these.
     *
     * @return LengthAwarePaginator<int, EmployeeWithdrawalRequest>
     */
    public function of(int $userId, ?string $status, int $perPage): LengthAwarePaginator
    {
        return EmployeeWithdrawalRequest::query()
            ->where('user_id', $userId)
            ->when($status, fn (Builder $q, string $status) => $q->where('status', $status))
            ->with('entry.reversal')
            ->orderByDesc('id')
            ->paginate($perPage);
    }

    /**
     * Everybody's. What is waiting is read oldest first, so nobody is overtaken; the rest is
     * history, newest first.
     *
     * @param  array{status?: ?string, user_id?: ?int, q?: ?string}  $filters
     * @return LengthAwarePaginator<int, EmployeeWithdrawalRequest>
     */
    public function queue(array $filters, int $perPage): LengthAwarePaginator
    {
        $status = $filters['status'] ?? null;

        return EmployeeWithdrawalRequest::query()
            ->when($status, fn (Builder $q, string $status) => $q->where('status', $status))
            ->when($filters['user_id'] ?? null, fn (Builder $q, $id) => $q->where('user_id', $id))
            ->when(trim((string) ($filters['q'] ?? '')), fn (Builder $q, string $term) => $q
                ->whereHas('employee', fn (Builder $employee) => $employee->where(fn (Builder $match) => $match
                    ->where('name', 'ilike', "%{$term}%")
                    ->orWhere('phone', 'ilike', "%{$term}%")
                    ->orWhere('employee_code', 'ilike', "%{$term}%"))))
            ->with(['employee', 'decider', 'entry.reversal'])
            ->orderBy('id', $status === WithdrawalRequestStatus::Pending->value ? 'asc' : 'desc')
            ->paginate($perPage);
    }
}
