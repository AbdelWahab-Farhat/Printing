import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';

/// Withdrawal requests — EMPLOYEE-WALLET-DESIGN.md §16.
///
/// **[clientToken] is made by the app before it sends**, and stays the same while the sheet is
/// open, so a second tap or a retry after a lost connection asks once and pays once.
abstract interface class WithdrawalRequestRepository {
  /// The reader's own requests, newest first.
  Future<Either<Failure, Paginated<WithdrawalRequest>>> mine({
    required int page,
    WithdrawalRequestFilter filter = WithdrawalRequestFilter.all,
  });

  Future<Either<Failure, WithdrawalRequestWrite>> submit(
    WithdrawalRequestDraft draft, {
    required String clientToken,
  });

  /// The employee's own, while it is pending.
  Future<Either<Failure, WithdrawalRequestWrite>> cancel(int requestId);

  /// Answers with the reader's wallet, which carries the account.
  Future<Either<Failure, EmployeeWallet>> saveBankAccount(EmployeeBankAccount account);

  Future<Either<Failure, EmployeeWallet>> removeBankAccount();

  /// Everybody's, for finance: pending oldest first, the rest newest first. `extraMeta` carries
  /// `pending_count`.
  Future<Either<Failure, Paginated<WithdrawalRequest>>> queue({
    required int page,
    required WithdrawalRequestFilter filter,
    String? search,
  });

  /// Pays the request. A transfer carries its receipt.
  Future<Either<Failure, WithdrawalRequestWrite>> approve(
    int requestId,
    WithdrawalApprovalDraft draft, {
    required String clientToken,
  });

  Future<Either<Failure, WithdrawalRequestWrite>> reject(int requestId, {required String reason});
}
