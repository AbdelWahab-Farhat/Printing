import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/libyan_iban.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/repositories/withdrawal_request_repository.dart';
import 'package:dayaa/features/orders/usecases/manage_order_payments.dart' show normaliseAmount;

class GetMyWithdrawalRequests {
  const GetMyWithdrawalRequests(this._repository);

  final WithdrawalRequestRepository _repository;

  Future<Either<Failure, Paginated<WithdrawalRequest>>> call({
    required int page,
    WithdrawalRequestFilter filter = WithdrawalRequestFilter.all,
  }) => _repository.mine(page: page, filter: filter);
}

class SubmitWithdrawalRequest {
  const SubmitWithdrawalRequest(this._repository);

  final WithdrawalRequestRepository _repository;

  Future<Either<Failure, WithdrawalRequestWrite>> call(
    WithdrawalRequestDraft draft, {
    required String clientToken,
  }) => _repository.submit(
    draft.copyWith(amount: normaliseAmount(draft.amount)),
    clientToken: clientToken,
  );
}

class CancelWithdrawalRequest {
  const CancelWithdrawalRequest(this._repository);

  final WithdrawalRequestRepository _repository;

  Future<Either<Failure, WithdrawalRequestWrite>> call(int requestId) =>
      _repository.cancel(requestId);
}

class SaveMyBankAccount {
  const SaveMyBankAccount(this._repository);

  final WithdrawalRequestRepository _repository;

  /// The IBAN goes out cleaned, the way the server stores it.
  Future<Either<Failure, EmployeeWallet>> call(EmployeeBankAccount account) =>
      _repository.saveBankAccount(account.copyWith(iban: LibyanIban.normalize(account.iban)));
}

class RemoveMyBankAccount {
  const RemoveMyBankAccount(this._repository);

  final WithdrawalRequestRepository _repository;

  Future<Either<Failure, EmployeeWallet>> call() => _repository.removeBankAccount();
}

class GetWithdrawalQueue {
  const GetWithdrawalQueue(this._repository);

  final WithdrawalRequestRepository _repository;

  Future<Either<Failure, Paginated<WithdrawalRequest>>> call({
    required int page,
    required WithdrawalRequestFilter filter,
    String? search,
  }) => _repository.queue(page: page, filter: filter, search: search);
}

class ApproveWithdrawalRequest {
  const ApproveWithdrawalRequest(this._repository);

  final WithdrawalRequestRepository _repository;

  Future<Either<Failure, WithdrawalRequestWrite>> call(
    int requestId,
    WithdrawalApprovalDraft draft, {
    required String clientToken,
  }) => _repository.approve(requestId, draft, clientToken: clientToken);
}

class RejectWithdrawalRequest {
  const RejectWithdrawalRequest(this._repository);

  final WithdrawalRequestRepository _repository;

  Future<Either<Failure, WithdrawalRequestWrite>> call(int requestId, {required String reason}) =>
      _repository.reject(requestId, reason: reason);
}
