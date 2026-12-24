/// Withdrawal requests and the saved bank account — EMPLOYEE-WALLET-DESIGN.md §16.
///
/// An employee asks, finance pays or refuses. Asking moves no money: it reserves the amount.
library;

import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'withdrawal_request_models.freezed.dart';
part 'withdrawal_request_models.g.dart';

DateTime? _localDate(Object? value) => value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// One request, as the employee reads it or as finance does.
///
/// **One model for both readers**: finance is also sent [employee] and [decider], and whoever may
/// not pay is sent a masked [accountNumber]. What the server does not send stays null.
@freezed
abstract class WithdrawalRequest with _$WithdrawalRequest {
  const WithdrawalRequest._();

  const factory WithdrawalRequest({
    required int id,
    @JsonKey(name: 'user_id') required int userId,

    /// The queue alone sends it: elsewhere the wallet already says whose it is.
    WithdrawalRequestPerson? employee,

    required String amount,

    /// `cash` · `bank_transfer`.
    required String method,
    @JsonKey(name: 'method_label') required String methodLabel,

    /// A transfer only. The request's own copy: editing the saved account never changes it.
    @JsonKey(name: 'bank_name') String? bankName,
    @JsonKey(name: 'account_name') String? accountName,
    @JsonKey(name: 'account_number') String? accountNumber,

    String? note,

    /// `pending` · `approved` · `rejected` · `cancelled`. One this build does not know is drawn
    /// with the server's [statusLabel].
    required String status,
    @JsonKey(name: 'status_label') required String statusLabel,
    @JsonKey(name: 'rejection_reason') String? rejectionReason,

    /// Paid, then the payment was undone. The status stays `approved`.
    @JsonKey(name: 'is_payout_reversed') @Default(false) bool isPayoutReversed,

    /// A paid transfer's, for its owner and for whoever pays. The link is signed and expires.
    @JsonKey(name: 'has_receipt') @Default(false) bool hasReceipt,
    @JsonKey(name: 'receipt_is_image') @Default(false) bool receiptIsImage,
    @JsonKey(name: 'receipt_url') String? receiptUrl,
    @JsonKey(name: 'receipt_filename') String? receiptFilename,

    /// Finance alone is told who decided.
    WithdrawalRequestPerson? decider,
    @JsonKey(name: 'decided_at', fromJson: _localDate) DateTime? decidedAt,
    @JsonKey(name: 'created_at', fromJson: _localDate) DateTime? createdAt,

    /// The server alone says whether this reader may cancel it, or pay and refuse it.
    @JsonKey(name: 'can_cancel') @Default(false) bool canCancel,
    @JsonKey(name: 'can_decide') @Default(false) bool canDecide,
  }) = _WithdrawalRequest;

  factory WithdrawalRequest.fromJson(Map<String, dynamic> json) =>
      _$WithdrawalRequestFromJson(json);

  bool get isPending => status == 'pending';

  bool get isTransfer => method == EmployeeWalletMethod.bankTransfer.wire;

  /// What finance is told once it has answered.
  String get decisionMessage => status == 'approved' ? 'تم صرف الطلب' : 'رُفض الطلب';
}

/// The employee who asked, or whoever decided.
@freezed
abstract class WithdrawalRequestPerson with _$WithdrawalRequestPerson {
  const factory WithdrawalRequestPerson({
    required int id,
    required String name,
    String? code,
    String? phone,
  }) = _WithdrawalRequestPerson;

  factory WithdrawalRequestPerson.fromJson(Map<String, dynamic> json) =>
      _$WithdrawalRequestPersonFromJson(json);
}

/// The one account an employee keeps for transfers.
@freezed
abstract class EmployeeBankAccount with _$EmployeeBankAccount {
  const factory EmployeeBankAccount({
    @JsonKey(name: 'account_name') required String accountName,
    @JsonKey(name: 'bank_name') required String bankName,
    required String iban,
  }) = _EmployeeBankAccount;

  factory EmployeeBankAccount.fromJson(Map<String, dynamic> json) =>
      _$EmployeeBankAccountFromJson(json);
}

/// What every write on a request answers with: the request after it, and the wallet after it.
@freezed
abstract class WithdrawalRequestWrite with _$WithdrawalRequestWrite {
  const factory WithdrawalRequestWrite({
    required WithdrawalRequest request,
    required EmployeeWallet wallet,
  }) = _WithdrawalRequestWrite;

  factory WithdrawalRequestWrite.fromJson(Map<String, dynamic> json) =>
      _$WithdrawalRequestWriteFromJson(json);
}

/// What an employee asks for. The bank details go with a transfer alone.
@freezed
abstract class WithdrawalRequestDraft with _$WithdrawalRequestDraft {
  const factory WithdrawalRequestDraft({
    required String amount,
    required EmployeeWalletMethod method,
    String? bankName,
    String? accountName,
    String? accountNumber,
    String? note,
  }) = _WithdrawalRequestDraft;
}

/// What finance adds when paying. The amount and the method are the request's own.
@freezed
abstract class WithdrawalApprovalDraft with _$WithdrawalApprovalDraft {
  const factory WithdrawalApprovalDraft({
    /// `null` for «تلقائي»: the server picks the account.
    int? treasuryAccountId,
    String? reference,
    String? receiptPath,
    String? receiptFilename,
  }) = _WithdrawalApprovalDraft;
}

/// The status chips. The queue has no «الكل»: it opens on what waits.
enum WithdrawalRequestFilter {
  all(null, 'الكل'),
  pending('pending', 'معلّقة'),
  approved('approved', 'تم الصرف'),
  rejected('rejected', 'مرفوضة'),
  cancelled('cancelled', 'ملغاة');

  const WithdrawalRequestFilter(this.wire, this.label);

  static const List<WithdrawalRequestFilter> queue = [pending, approved, rejected, cancelled];

  final String? wire;
  final String label;

  /// Whether [request] stays on the list while this chip is chosen.
  bool covers(WithdrawalRequest request) => wire == null || request.status == wire;
}

extension WithdrawalRequestFailure on Failure {
  /// 409: somebody decided the request, or the employee cancelled it, before this answer.
  bool get isAlreadyDecided => switch (this) {
    ServerFailure(:final statusCode) => statusCode == 409,
    _ => false,
  };
}
