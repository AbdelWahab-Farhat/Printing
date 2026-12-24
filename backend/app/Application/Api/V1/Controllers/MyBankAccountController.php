<?php

declare(strict_types=1);

namespace App\Application\Api\V1\Controllers;

use App\Application\Api\V1\Controllers\Concerns\SummarisesEmployeeWallet;
use App\Application\Api\V1\Requests\EmployeeWallet\SaveBankAccountRequest;
use App\Application\Controller;
use App\Domain\EmployeeWallet\DTOs\BankAccountData;
use App\Domain\EmployeeWallet\EmployeeWalletService;
use App\Domain\Identity\Models\User;
use App\Support\ResponseTrait;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * My bank account
 *
 * The one account an employee keeps so they stop retyping it. Only they write it; finance reads it.
 */
class MyBankAccountController extends Controller
{
    use ResponseTrait, SummarisesEmployeeWallet;

    public function __construct(private readonly EmployeeWalletService $wallet) {}

    /**
     * Save my bank account
     *
     * Creates it or changes it. A withdrawal request already sent keeps its own copy of the
     * details, and never changes with it.
     */
    public function update(SaveBankAccountRequest $request): JsonResponse
    {
        $userId = $this->userId($request);

        $this->wallet->saveBankAccount($userId, BankAccountData::fromArray($request->validated()));

        return $this->success(['wallet' => $this->walletSummary($this->wallet, $userId)], 'حُفظ الحساب المصرفي');
    }

    /** Delete my bank account */
    public function destroy(Request $request): JsonResponse
    {
        $userId = $this->userId($request);

        $this->wallet->removeBankAccount($userId);

        return $this->success(['wallet' => $this->walletSummary($this->wallet, $userId)], 'حُذف الحساب المصرفي');
    }

    private function userId(Request $request): int
    {
        /** @var User $user */
        $user = $request->user();

        return (int) $user->getKey();
    }
}
