<?php

declare(strict_types=1);

namespace App\Domain\EmployeeWallet\Actions;

use App\Domain\EmployeeWallet\DTOs\WithdrawalRequestData;
use App\Domain\EmployeeWallet\Enums\WithdrawalRequestStatus;
use App\Domain\EmployeeWallet\Exceptions\WithdrawalRequestRefused;
use App\Domain\EmployeeWallet\Models\EmployeeWithdrawalRequest;
use App\Domain\EmployeeWallet\Queries\EmployeeWalletBalances;
use App\Domain\EmployeeWallet\Support\Money;
use App\Domain\Identity\AccessService;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;

/**
 * An employee asks for money from their wallet. Nothing moves: the row reserves the amount until
 * somebody pays it, refuses it, or its owner takes it back.
 *
 * Read and written under the employee lock, like everything that touches a wallet, so a withdrawal
 * happening at the same moment sees this reservation or this sees that withdrawal.
 */
final class RequestWithdrawal
{
    public function __construct(
        private readonly AccessService $access,
        private readonly EmployeeWalletBalances $balances,
    ) {}

    public function __invoke(int $userId, WithdrawalRequestData $data): EmployeeWithdrawalRequest
    {
        if (! Money::isPositive($data->amount)) {
            throw new InvalidArgumentException('A withdrawal request asks for a positive amount.');
        }

        return DB::transaction(function () use ($userId, $data): EmployeeWithdrawalRequest {
            $employee = $this->access->lockEmployee($userId);

            // Before every other question: a repeat is the first request itself, whatever has
            // happened to it since.
            if (($sent = $this->alreadySent($userId, $data->clientToken)) !== null) {
                return $sent;
            }

            $this->guardNoneOpen($userId);
            $this->guardAvailable($userId, $data->amount);

            $request = new EmployeeWithdrawalRequest([
                'amount' => $data->amount,
                'bank_name' => $data->bankName,
                'account_name' => $data->accountName,
                'account_number' => $data->accountNumber,
                'note' => $data->note,
            ]);

            $request->user_id = $employee->getKey();
            $request->method = $data->method;
            $request->status = WithdrawalRequestStatus::Pending;
            $request->client_token = $data->clientToken;
            $request->save();

            return $request;
        });
    }

    private function alreadySent(int $userId, ?string $clientToken): ?EmployeeWithdrawalRequest
    {
        return $clientToken === null ? null : EmployeeWithdrawalRequest::query()
            ->where('user_id', $userId)
            ->where('client_token', $clientToken)
            ->first();
    }

    private function guardNoneOpen(int $userId): void
    {
        $open = EmployeeWithdrawalRequest::query()
            ->where('user_id', $userId)
            ->where('status', WithdrawalRequestStatus::Pending)
            ->exists();

        if ($open) {
            throw WithdrawalRequestRefused::alreadyOpen();
        }
    }

    /** With no request open nothing is held, so what is available is the balance. */
    private function guardAvailable(int $userId, string $amount): void
    {
        $available = $this->balances->of($userId);

        if (bccomp($available, '0', Money::SCALE) < 0) {
            throw WithdrawalRequestRefused::walletInDebt($available);
        }

        if (bccomp($amount, $available, Money::SCALE) > 0) {
            throw WithdrawalRequestRefused::moreThanAvailable($amount, $available);
        }
    }
}
