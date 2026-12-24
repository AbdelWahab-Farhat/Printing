import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/local_files.dart';
import 'package:dayaa/core/network/api_endpoints.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/network/safe_request.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/repositories/withdrawal_request_repository.dart';
import 'package:dio/dio.dart';

class WithdrawalRequestRepositoryImpl implements WithdrawalRequestRepository {
  const WithdrawalRequestRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Either<Failure, Paginated<WithdrawalRequest>>> mine({
    required int page,
    WithdrawalRequestFilter filter = WithdrawalRequestFilter.all,
  }) => _list(WithdrawalRequestEndpoints.mine, page: page, filter: filter);

  @override
  Future<Either<Failure, Paginated<WithdrawalRequest>>> queue({
    required int page,
    required WithdrawalRequestFilter filter,
    String? search,
  }) => _list(WithdrawalRequestEndpoints.queue, page: page, filter: filter, search: search);

  Future<Either<Failure, Paginated<WithdrawalRequest>>> _list(
    String path, {
    required int page,
    required WithdrawalRequestFilter filter,
    String? search,
  }) {
    return safePaginatedRequest<WithdrawalRequest>(
      () => _dio.get(
        path,
        queryParameters: {'page': page, 'status': ?filter.wire, 'q': ?_filled(search)},
      ),
      parseItem: WithdrawalRequest.fromJson,
    );
  }

  @override
  Future<Either<Failure, WithdrawalRequestWrite>> submit(
    WithdrawalRequestDraft draft, {
    required String clientToken,
  }) {
    return safeRequest<WithdrawalRequestWrite>(
      () => _dio.post(
        WithdrawalRequestEndpoints.mine,
        data: <String, dynamic>{
          'amount': draft.amount,
          'method': draft.method.wire,
          'bank_name': ?_filled(draft.bankName),
          'account_name': ?_filled(draft.accountName),
          'account_number': ?_filled(draft.accountNumber),
          'note': ?_filled(draft.note),
          'client_token': clientToken,
        },
      ),
      parse: _write,
    );
  }

  @override
  Future<Either<Failure, WithdrawalRequestWrite>> cancel(int requestId) {
    return safeRequest<WithdrawalRequestWrite>(
      () => _dio.post(WithdrawalRequestEndpoints.cancel(requestId)),
      parse: _write,
    );
  }

  @override
  Future<Either<Failure, EmployeeWallet>> saveBankAccount(EmployeeBankAccount account) {
    return safeRequest<EmployeeWallet>(
      () => _dio.put(
        WithdrawalRequestEndpoints.bankAccount,
        data: <String, dynamic>{
          'account_name': account.accountName.trim(),
          'bank_name': account.bankName.trim(),
          'iban': account.iban,
        },
      ),
      parse: _wallet,
    );
  }

  @override
  Future<Either<Failure, EmployeeWallet>> removeBankAccount() {
    return safeRequest<EmployeeWallet>(
      () => _dio.delete(WithdrawalRequestEndpoints.bankAccount),
      parse: _wallet,
    );
  }

  /// **Multipart**, because a transfer carries its receipt.
  @override
  Future<Either<Failure, WithdrawalRequestWrite>> approve(
    int requestId,
    WithdrawalApprovalDraft draft, {
    required String clientToken,
  }) {
    return safeRequest<WithdrawalRequestWrite>(
      () async => _dio.post(
        WithdrawalRequestEndpoints.approve(requestId),
        data: FormData.fromMap(<String, dynamic>{
          'client_token': clientToken,
          'treasury_account_id': ?draft.treasuryAccountId,
          'reference': ?_filled(draft.reference),
          if (draft.receiptPath case final receipt?)
            'receipt': await LocalFiles.multipart(
              receipt,
              filename: draft.receiptFilename ?? 'receipt',
            ),
        }),
      ),
      parse: _write,
    );
  }

  @override
  Future<Either<Failure, WithdrawalRequestWrite>> reject(int requestId, {required String reason}) {
    return safeRequest<WithdrawalRequestWrite>(
      () => _dio.post(
        WithdrawalRequestEndpoints.reject(requestId),
        data: <String, dynamic>{'reason': reason.trim()},
      ),
      parse: _write,
    );
  }

  static WithdrawalRequestWrite _write(Object? data) =>
      WithdrawalRequestWrite.fromJson(data as Map<String, dynamic>);

  static EmployeeWallet _wallet(Object? data) =>
      EmployeeWallet.fromJson((data as Map<String, dynamic>)['wallet'] as Map<String, dynamic>);

  /// Trimmed, or null when there is nothing in it, so no empty key is sent.
  static String? _filled(String? text) {
    final trimmed = text?.trim();

    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
