// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'withdrawal_request_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WithdrawalRequest _$WithdrawalRequestFromJson(Map<String, dynamic> json) =>
    _WithdrawalRequest(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      employee: json['employee'] == null
          ? null
          : WithdrawalRequestPerson.fromJson(
              json['employee'] as Map<String, dynamic>,
            ),
      amount: json['amount'] as String,
      method: json['method'] as String,
      methodLabel: json['method_label'] as String,
      bankName: json['bank_name'] as String?,
      accountName: json['account_name'] as String?,
      accountNumber: json['account_number'] as String?,
      note: json['note'] as String?,
      status: json['status'] as String,
      statusLabel: json['status_label'] as String,
      rejectionReason: json['rejection_reason'] as String?,
      isPayoutReversed: json['is_payout_reversed'] as bool? ?? false,
      hasReceipt: json['has_receipt'] as bool? ?? false,
      receiptIsImage: json['receipt_is_image'] as bool? ?? false,
      receiptUrl: json['receipt_url'] as String?,
      receiptFilename: json['receipt_filename'] as String?,
      decider: json['decider'] == null
          ? null
          : WithdrawalRequestPerson.fromJson(
              json['decider'] as Map<String, dynamic>,
            ),
      decidedAt: _localDate(json['decided_at']),
      createdAt: _localDate(json['created_at']),
      canCancel: json['can_cancel'] as bool? ?? false,
      canDecide: json['can_decide'] as bool? ?? false,
    );

Map<String, dynamic> _$WithdrawalRequestToJson(_WithdrawalRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'employee': instance.employee?.toJson(),
      'amount': instance.amount,
      'method': instance.method,
      'method_label': instance.methodLabel,
      'bank_name': instance.bankName,
      'account_name': instance.accountName,
      'account_number': instance.accountNumber,
      'note': instance.note,
      'status': instance.status,
      'status_label': instance.statusLabel,
      'rejection_reason': instance.rejectionReason,
      'is_payout_reversed': instance.isPayoutReversed,
      'has_receipt': instance.hasReceipt,
      'receipt_is_image': instance.receiptIsImage,
      'receipt_url': instance.receiptUrl,
      'receipt_filename': instance.receiptFilename,
      'decider': instance.decider?.toJson(),
      'decided_at': instance.decidedAt?.toIso8601String(),
      'created_at': instance.createdAt?.toIso8601String(),
      'can_cancel': instance.canCancel,
      'can_decide': instance.canDecide,
    };

_WithdrawalRequestPerson _$WithdrawalRequestPersonFromJson(
  Map<String, dynamic> json,
) => _WithdrawalRequestPerson(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  code: json['code'] as String?,
  phone: json['phone'] as String?,
);

Map<String, dynamic> _$WithdrawalRequestPersonToJson(
  _WithdrawalRequestPerson instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'code': instance.code,
  'phone': instance.phone,
};

_EmployeeBankAccount _$EmployeeBankAccountFromJson(Map<String, dynamic> json) =>
    _EmployeeBankAccount(
      accountName: json['account_name'] as String,
      bankName: json['bank_name'] as String,
      iban: json['iban'] as String,
    );

Map<String, dynamic> _$EmployeeBankAccountToJson(
  _EmployeeBankAccount instance,
) => <String, dynamic>{
  'account_name': instance.accountName,
  'bank_name': instance.bankName,
  'iban': instance.iban,
};

_WithdrawalRequestWrite _$WithdrawalRequestWriteFromJson(
  Map<String, dynamic> json,
) => _WithdrawalRequestWrite(
  request: WithdrawalRequest.fromJson(json['request'] as Map<String, dynamic>),
  wallet: EmployeeWallet.fromJson(json['wallet'] as Map<String, dynamic>),
);

Map<String, dynamic> _$WithdrawalRequestWriteToJson(
  _WithdrawalRequestWrite instance,
) => <String, dynamic>{
  'request': instance.request.toJson(),
  'wallet': instance.wallet.toJson(),
};
