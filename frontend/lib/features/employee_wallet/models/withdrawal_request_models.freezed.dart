// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'withdrawal_request_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WithdrawalRequest {

 int get id;@JsonKey(name: 'user_id') int get userId;/// The queue alone sends it: elsewhere the wallet already says whose it is.
 WithdrawalRequestPerson? get employee; String get amount;/// `cash` · `bank_transfer`.
 String get method;@JsonKey(name: 'method_label') String get methodLabel;/// A transfer only. The request's own copy: editing the saved account never changes it.
@JsonKey(name: 'bank_name') String? get bankName;@JsonKey(name: 'account_name') String? get accountName;@JsonKey(name: 'account_number') String? get accountNumber; String? get note;/// `pending` · `approved` · `rejected` · `cancelled`. One this build does not know is drawn
/// with the server's [statusLabel].
 String get status;@JsonKey(name: 'status_label') String get statusLabel;@JsonKey(name: 'rejection_reason') String? get rejectionReason;/// Paid, then the payment was undone. The status stays `approved`.
@JsonKey(name: 'is_payout_reversed') bool get isPayoutReversed;/// A paid transfer's, for its owner and for whoever pays. The link is signed and expires.
@JsonKey(name: 'has_receipt') bool get hasReceipt;@JsonKey(name: 'receipt_is_image') bool get receiptIsImage;@JsonKey(name: 'receipt_url') String? get receiptUrl;@JsonKey(name: 'receipt_filename') String? get receiptFilename;/// Finance alone is told who decided.
 WithdrawalRequestPerson? get decider;@JsonKey(name: 'decided_at', fromJson: _localDate) DateTime? get decidedAt;@JsonKey(name: 'created_at', fromJson: _localDate) DateTime? get createdAt;/// The server alone says whether this reader may cancel it, or pay and refuse it.
@JsonKey(name: 'can_cancel') bool get canCancel;@JsonKey(name: 'can_decide') bool get canDecide;
/// Create a copy of WithdrawalRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WithdrawalRequestCopyWith<WithdrawalRequest> get copyWith => _$WithdrawalRequestCopyWithImpl<WithdrawalRequest>(this as WithdrawalRequest, _$identity);

  /// Serializes this WithdrawalRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WithdrawalRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.employee, _this.employee) || other.employee == _this.employee)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.methodLabel, _this.methodLabel) || other.methodLabel == _this.methodLabel)&&(identical(other.bankName, _this.bankName) || other.bankName == _this.bankName)&&(identical(other.accountName, _this.accountName) || other.accountName == _this.accountName)&&(identical(other.accountNumber, _this.accountNumber) || other.accountNumber == _this.accountNumber)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.statusLabel, _this.statusLabel) || other.statusLabel == _this.statusLabel)&&(identical(other.rejectionReason, _this.rejectionReason) || other.rejectionReason == _this.rejectionReason)&&(identical(other.isPayoutReversed, _this.isPayoutReversed) || other.isPayoutReversed == _this.isPayoutReversed)&&(identical(other.hasReceipt, _this.hasReceipt) || other.hasReceipt == _this.hasReceipt)&&(identical(other.receiptIsImage, _this.receiptIsImage) || other.receiptIsImage == _this.receiptIsImage)&&(identical(other.receiptUrl, _this.receiptUrl) || other.receiptUrl == _this.receiptUrl)&&(identical(other.receiptFilename, _this.receiptFilename) || other.receiptFilename == _this.receiptFilename)&&(identical(other.decider, _this.decider) || other.decider == _this.decider)&&(identical(other.decidedAt, _this.decidedAt) || other.decidedAt == _this.decidedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.canCancel, _this.canCancel) || other.canCancel == _this.canCancel)&&(identical(other.canDecide, _this.canDecide) || other.canDecide == _this.canDecide));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WithdrawalRequest;
  return Object.hashAll([runtimeType,_this.id,_this.userId,_this.employee,_this.amount,_this.method,_this.methodLabel,_this.bankName,_this.accountName,_this.accountNumber,_this.note,_this.status,_this.statusLabel,_this.rejectionReason,_this.isPayoutReversed,_this.hasReceipt,_this.receiptIsImage,_this.receiptUrl,_this.receiptFilename,_this.decider,_this.decidedAt,_this.createdAt,_this.canCancel,_this.canDecide]);
}

@override
String toString() {
  final _this = this as WithdrawalRequest;
  return 'WithdrawalRequest(id: ${_this.id}, userId: ${_this.userId}, employee: ${_this.employee}, amount: ${_this.amount}, method: ${_this.method}, methodLabel: ${_this.methodLabel}, bankName: ${_this.bankName}, accountName: ${_this.accountName}, accountNumber: ${_this.accountNumber}, note: ${_this.note}, status: ${_this.status}, statusLabel: ${_this.statusLabel}, rejectionReason: ${_this.rejectionReason}, isPayoutReversed: ${_this.isPayoutReversed}, hasReceipt: ${_this.hasReceipt}, receiptIsImage: ${_this.receiptIsImage}, receiptUrl: ${_this.receiptUrl}, receiptFilename: ${_this.receiptFilename}, decider: ${_this.decider}, decidedAt: ${_this.decidedAt}, createdAt: ${_this.createdAt}, canCancel: ${_this.canCancel}, canDecide: ${_this.canDecide})';
}


}

/// @nodoc
abstract mixin class $WithdrawalRequestCopyWith<$Res>  {
  factory $WithdrawalRequestCopyWith(WithdrawalRequest value, $Res Function(WithdrawalRequest) _then) = _$WithdrawalRequestCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'user_id') int userId, WithdrawalRequestPerson? employee, String amount, String method,@JsonKey(name: 'method_label') String methodLabel,@JsonKey(name: 'bank_name') String? bankName,@JsonKey(name: 'account_name') String? accountName,@JsonKey(name: 'account_number') String? accountNumber, String? note, String status,@JsonKey(name: 'status_label') String statusLabel,@JsonKey(name: 'rejection_reason') String? rejectionReason,@JsonKey(name: 'is_payout_reversed') bool isPayoutReversed,@JsonKey(name: 'has_receipt') bool hasReceipt,@JsonKey(name: 'receipt_is_image') bool receiptIsImage,@JsonKey(name: 'receipt_url') String? receiptUrl,@JsonKey(name: 'receipt_filename') String? receiptFilename, WithdrawalRequestPerson? decider,@JsonKey(name: 'decided_at', fromJson: _localDate) DateTime? decidedAt,@JsonKey(name: 'created_at', fromJson: _localDate) DateTime? createdAt,@JsonKey(name: 'can_cancel') bool canCancel,@JsonKey(name: 'can_decide') bool canDecide
});


$WithdrawalRequestPersonCopyWith<$Res>? get employee;$WithdrawalRequestPersonCopyWith<$Res>? get decider;

}
/// @nodoc
class _$WithdrawalRequestCopyWithImpl<$Res>
    implements $WithdrawalRequestCopyWith<$Res> {
  _$WithdrawalRequestCopyWithImpl(this._self, this._then);

  final WithdrawalRequest _self;
  final $Res Function(WithdrawalRequest) _then;

/// Create a copy of WithdrawalRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? employee = freezed,Object? amount = null,Object? method = null,Object? methodLabel = null,Object? bankName = freezed,Object? accountName = freezed,Object? accountNumber = freezed,Object? note = freezed,Object? status = null,Object? statusLabel = null,Object? rejectionReason = freezed,Object? isPayoutReversed = null,Object? hasReceipt = null,Object? receiptIsImage = null,Object? receiptUrl = freezed,Object? receiptFilename = freezed,Object? decider = freezed,Object? decidedAt = freezed,Object? createdAt = freezed,Object? canCancel = null,Object? canDecide = null,}) {
  return _then(WithdrawalRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,employee: freezed == employee ? _self.employee : employee // ignore: cast_nullable_to_non_nullable
as WithdrawalRequestPerson?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,methodLabel: null == methodLabel ? _self.methodLabel : methodLabel // ignore: cast_nullable_to_non_nullable
as String,bankName: freezed == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String?,accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,accountNumber: freezed == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,isPayoutReversed: null == isPayoutReversed ? _self.isPayoutReversed : isPayoutReversed // ignore: cast_nullable_to_non_nullable
as bool,hasReceipt: null == hasReceipt ? _self.hasReceipt : hasReceipt // ignore: cast_nullable_to_non_nullable
as bool,receiptIsImage: null == receiptIsImage ? _self.receiptIsImage : receiptIsImage // ignore: cast_nullable_to_non_nullable
as bool,receiptUrl: freezed == receiptUrl ? _self.receiptUrl : receiptUrl // ignore: cast_nullable_to_non_nullable
as String?,receiptFilename: freezed == receiptFilename ? _self.receiptFilename : receiptFilename // ignore: cast_nullable_to_non_nullable
as String?,decider: freezed == decider ? _self.decider : decider // ignore: cast_nullable_to_non_nullable
as WithdrawalRequestPerson?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canDecide: null == canDecide ? _self.canDecide : canDecide // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of WithdrawalRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalRequestPersonCopyWith<$Res>? get employee {
    if (_self.employee == null) {
    return null;
  }

  return $WithdrawalRequestPersonCopyWith<$Res>(_self.employee!, (value) {
    return _then(_self.copyWith(employee: value));
  });
}/// Create a copy of WithdrawalRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalRequestPersonCopyWith<$Res>? get decider {
    if (_self.decider == null) {
    return null;
  }

  return $WithdrawalRequestPersonCopyWith<$Res>(_self.decider!, (value) {
    return _then(_self.copyWith(decider: value));
  });
}
}


/// Adds pattern-matching-related methods to [WithdrawalRequest].
extension WithdrawalRequestPatterns on WithdrawalRequest {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WithdrawalRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WithdrawalRequest() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WithdrawalRequest value)  $default,){
final _that = this;
switch (_that) {
case _WithdrawalRequest():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WithdrawalRequest value)?  $default,){
final _that = this;
switch (_that) {
case _WithdrawalRequest() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'user_id')  int userId,  WithdrawalRequestPerson? employee,  String amount,  String method, @JsonKey(name: 'method_label')  String methodLabel, @JsonKey(name: 'bank_name')  String? bankName, @JsonKey(name: 'account_name')  String? accountName, @JsonKey(name: 'account_number')  String? accountNumber,  String? note,  String status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'rejection_reason')  String? rejectionReason, @JsonKey(name: 'is_payout_reversed')  bool isPayoutReversed, @JsonKey(name: 'has_receipt')  bool hasReceipt, @JsonKey(name: 'receipt_is_image')  bool receiptIsImage, @JsonKey(name: 'receipt_url')  String? receiptUrl, @JsonKey(name: 'receipt_filename')  String? receiptFilename,  WithdrawalRequestPerson? decider, @JsonKey(name: 'decided_at', fromJson: _localDate)  DateTime? decidedAt, @JsonKey(name: 'created_at', fromJson: _localDate)  DateTime? createdAt, @JsonKey(name: 'can_cancel')  bool canCancel, @JsonKey(name: 'can_decide')  bool canDecide)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WithdrawalRequest() when $default != null:
return $default(_that.id,_that.userId,_that.employee,_that.amount,_that.method,_that.methodLabel,_that.bankName,_that.accountName,_that.accountNumber,_that.note,_that.status,_that.statusLabel,_that.rejectionReason,_that.isPayoutReversed,_that.hasReceipt,_that.receiptIsImage,_that.receiptUrl,_that.receiptFilename,_that.decider,_that.decidedAt,_that.createdAt,_that.canCancel,_that.canDecide);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'user_id')  int userId,  WithdrawalRequestPerson? employee,  String amount,  String method, @JsonKey(name: 'method_label')  String methodLabel, @JsonKey(name: 'bank_name')  String? bankName, @JsonKey(name: 'account_name')  String? accountName, @JsonKey(name: 'account_number')  String? accountNumber,  String? note,  String status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'rejection_reason')  String? rejectionReason, @JsonKey(name: 'is_payout_reversed')  bool isPayoutReversed, @JsonKey(name: 'has_receipt')  bool hasReceipt, @JsonKey(name: 'receipt_is_image')  bool receiptIsImage, @JsonKey(name: 'receipt_url')  String? receiptUrl, @JsonKey(name: 'receipt_filename')  String? receiptFilename,  WithdrawalRequestPerson? decider, @JsonKey(name: 'decided_at', fromJson: _localDate)  DateTime? decidedAt, @JsonKey(name: 'created_at', fromJson: _localDate)  DateTime? createdAt, @JsonKey(name: 'can_cancel')  bool canCancel, @JsonKey(name: 'can_decide')  bool canDecide)  $default,) {final _that = this;
switch (_that) {
case _WithdrawalRequest():
return $default(_that.id,_that.userId,_that.employee,_that.amount,_that.method,_that.methodLabel,_that.bankName,_that.accountName,_that.accountNumber,_that.note,_that.status,_that.statusLabel,_that.rejectionReason,_that.isPayoutReversed,_that.hasReceipt,_that.receiptIsImage,_that.receiptUrl,_that.receiptFilename,_that.decider,_that.decidedAt,_that.createdAt,_that.canCancel,_that.canDecide);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'user_id')  int userId,  WithdrawalRequestPerson? employee,  String amount,  String method, @JsonKey(name: 'method_label')  String methodLabel, @JsonKey(name: 'bank_name')  String? bankName, @JsonKey(name: 'account_name')  String? accountName, @JsonKey(name: 'account_number')  String? accountNumber,  String? note,  String status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'rejection_reason')  String? rejectionReason, @JsonKey(name: 'is_payout_reversed')  bool isPayoutReversed, @JsonKey(name: 'has_receipt')  bool hasReceipt, @JsonKey(name: 'receipt_is_image')  bool receiptIsImage, @JsonKey(name: 'receipt_url')  String? receiptUrl, @JsonKey(name: 'receipt_filename')  String? receiptFilename,  WithdrawalRequestPerson? decider, @JsonKey(name: 'decided_at', fromJson: _localDate)  DateTime? decidedAt, @JsonKey(name: 'created_at', fromJson: _localDate)  DateTime? createdAt, @JsonKey(name: 'can_cancel')  bool canCancel, @JsonKey(name: 'can_decide')  bool canDecide)?  $default,) {final _that = this;
switch (_that) {
case _WithdrawalRequest() when $default != null:
return $default(_that.id,_that.userId,_that.employee,_that.amount,_that.method,_that.methodLabel,_that.bankName,_that.accountName,_that.accountNumber,_that.note,_that.status,_that.statusLabel,_that.rejectionReason,_that.isPayoutReversed,_that.hasReceipt,_that.receiptIsImage,_that.receiptUrl,_that.receiptFilename,_that.decider,_that.decidedAt,_that.createdAt,_that.canCancel,_that.canDecide);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WithdrawalRequest extends WithdrawalRequest {
  const _WithdrawalRequest({required this.id, @JsonKey(name: 'user_id') required this.userId, this.employee, required this.amount, required this.method, @JsonKey(name: 'method_label') required this.methodLabel, @JsonKey(name: 'bank_name') this.bankName, @JsonKey(name: 'account_name') this.accountName, @JsonKey(name: 'account_number') this.accountNumber, this.note, required this.status, @JsonKey(name: 'status_label') required this.statusLabel, @JsonKey(name: 'rejection_reason') this.rejectionReason, @JsonKey(name: 'is_payout_reversed') this.isPayoutReversed = false, @JsonKey(name: 'has_receipt') this.hasReceipt = false, @JsonKey(name: 'receipt_is_image') this.receiptIsImage = false, @JsonKey(name: 'receipt_url') this.receiptUrl, @JsonKey(name: 'receipt_filename') this.receiptFilename, this.decider, @JsonKey(name: 'decided_at', fromJson: _localDate) this.decidedAt, @JsonKey(name: 'created_at', fromJson: _localDate) this.createdAt, @JsonKey(name: 'can_cancel') this.canCancel = false, @JsonKey(name: 'can_decide') this.canDecide = false}): super._();
  factory _WithdrawalRequest.fromJson(Map<String, dynamic> json) => _$WithdrawalRequestFromJson(json);

@override final  int id;
@override@JsonKey(name: 'user_id') final  int userId;
/// The queue alone sends it: elsewhere the wallet already says whose it is.
@override final  WithdrawalRequestPerson? employee;
@override final  String amount;
/// `cash` · `bank_transfer`.
@override final  String method;
@override@JsonKey(name: 'method_label') final  String methodLabel;
/// A transfer only. The request's own copy: editing the saved account never changes it.
@override@JsonKey(name: 'bank_name') final  String? bankName;
@override@JsonKey(name: 'account_name') final  String? accountName;
@override@JsonKey(name: 'account_number') final  String? accountNumber;
@override final  String? note;
/// `pending` · `approved` · `rejected` · `cancelled`. One this build does not know is drawn
/// with the server's [statusLabel].
@override final  String status;
@override@JsonKey(name: 'status_label') final  String statusLabel;
@override@JsonKey(name: 'rejection_reason') final  String? rejectionReason;
/// Paid, then the payment was undone. The status stays `approved`.
@override@JsonKey(name: 'is_payout_reversed') final  bool isPayoutReversed;
/// A paid transfer's, for its owner and for whoever pays. The link is signed and expires.
@override@JsonKey(name: 'has_receipt') final  bool hasReceipt;
@override@JsonKey(name: 'receipt_is_image') final  bool receiptIsImage;
@override@JsonKey(name: 'receipt_url') final  String? receiptUrl;
@override@JsonKey(name: 'receipt_filename') final  String? receiptFilename;
/// Finance alone is told who decided.
@override final  WithdrawalRequestPerson? decider;
@override@JsonKey(name: 'decided_at', fromJson: _localDate) final  DateTime? decidedAt;
@override@JsonKey(name: 'created_at', fromJson: _localDate) final  DateTime? createdAt;
/// The server alone says whether this reader may cancel it, or pay and refuse it.
@override@JsonKey(name: 'can_cancel') final  bool canCancel;
@override@JsonKey(name: 'can_decide') final  bool canDecide;

/// Create a copy of WithdrawalRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WithdrawalRequestCopyWith<_WithdrawalRequest> get copyWith => __$WithdrawalRequestCopyWithImpl<_WithdrawalRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WithdrawalRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WithdrawalRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.employee, employee) || other.employee == employee)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.method, method) || other.method == method)&&(identical(other.methodLabel, methodLabel) || other.methodLabel == methodLabel)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber)&&(identical(other.note, note) || other.note == note)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason)&&(identical(other.isPayoutReversed, isPayoutReversed) || other.isPayoutReversed == isPayoutReversed)&&(identical(other.hasReceipt, hasReceipt) || other.hasReceipt == hasReceipt)&&(identical(other.receiptIsImage, receiptIsImage) || other.receiptIsImage == receiptIsImage)&&(identical(other.receiptUrl, receiptUrl) || other.receiptUrl == receiptUrl)&&(identical(other.receiptFilename, receiptFilename) || other.receiptFilename == receiptFilename)&&(identical(other.decider, decider) || other.decider == decider)&&(identical(other.decidedAt, decidedAt) || other.decidedAt == decidedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.canCancel, canCancel) || other.canCancel == canCancel)&&(identical(other.canDecide, canDecide) || other.canDecide == canDecide));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,userId,employee,amount,method,methodLabel,bankName,accountName,accountNumber,note,status,statusLabel,rejectionReason,isPayoutReversed,hasReceipt,receiptIsImage,receiptUrl,receiptFilename,decider,decidedAt,createdAt,canCancel,canDecide]);
}

@override
String toString() {
    return 'WithdrawalRequest(id: $id, userId: $userId, employee: $employee, amount: $amount, method: $method, methodLabel: $methodLabel, bankName: $bankName, accountName: $accountName, accountNumber: $accountNumber, note: $note, status: $status, statusLabel: $statusLabel, rejectionReason: $rejectionReason, isPayoutReversed: $isPayoutReversed, hasReceipt: $hasReceipt, receiptIsImage: $receiptIsImage, receiptUrl: $receiptUrl, receiptFilename: $receiptFilename, decider: $decider, decidedAt: $decidedAt, createdAt: $createdAt, canCancel: $canCancel, canDecide: $canDecide)';
}


}

/// @nodoc
abstract mixin class _$WithdrawalRequestCopyWith<$Res> implements $WithdrawalRequestCopyWith<$Res> {
  factory _$WithdrawalRequestCopyWith(_WithdrawalRequest value, $Res Function(_WithdrawalRequest) _then) = __$WithdrawalRequestCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'user_id') int userId, WithdrawalRequestPerson? employee, String amount, String method,@JsonKey(name: 'method_label') String methodLabel,@JsonKey(name: 'bank_name') String? bankName,@JsonKey(name: 'account_name') String? accountName,@JsonKey(name: 'account_number') String? accountNumber, String? note, String status,@JsonKey(name: 'status_label') String statusLabel,@JsonKey(name: 'rejection_reason') String? rejectionReason,@JsonKey(name: 'is_payout_reversed') bool isPayoutReversed,@JsonKey(name: 'has_receipt') bool hasReceipt,@JsonKey(name: 'receipt_is_image') bool receiptIsImage,@JsonKey(name: 'receipt_url') String? receiptUrl,@JsonKey(name: 'receipt_filename') String? receiptFilename, WithdrawalRequestPerson? decider,@JsonKey(name: 'decided_at', fromJson: _localDate) DateTime? decidedAt,@JsonKey(name: 'created_at', fromJson: _localDate) DateTime? createdAt,@JsonKey(name: 'can_cancel') bool canCancel,@JsonKey(name: 'can_decide') bool canDecide
});


@override $WithdrawalRequestPersonCopyWith<$Res>? get employee;@override $WithdrawalRequestPersonCopyWith<$Res>? get decider;

}
/// @nodoc
class __$WithdrawalRequestCopyWithImpl<$Res>
    implements _$WithdrawalRequestCopyWith<$Res> {
  __$WithdrawalRequestCopyWithImpl(this._self, this._then);

  final _WithdrawalRequest _self;
  final $Res Function(_WithdrawalRequest) _then;

/// Create a copy of WithdrawalRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? employee = freezed,Object? amount = null,Object? method = null,Object? methodLabel = null,Object? bankName = freezed,Object? accountName = freezed,Object? accountNumber = freezed,Object? note = freezed,Object? status = null,Object? statusLabel = null,Object? rejectionReason = freezed,Object? isPayoutReversed = null,Object? hasReceipt = null,Object? receiptIsImage = null,Object? receiptUrl = freezed,Object? receiptFilename = freezed,Object? decider = freezed,Object? decidedAt = freezed,Object? createdAt = freezed,Object? canCancel = null,Object? canDecide = null,}) {
  return _then(_WithdrawalRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as int,employee: freezed == employee ? _self.employee : employee // ignore: cast_nullable_to_non_nullable
as WithdrawalRequestPerson?,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,methodLabel: null == methodLabel ? _self.methodLabel : methodLabel // ignore: cast_nullable_to_non_nullable
as String,bankName: freezed == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String?,accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,accountNumber: freezed == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,isPayoutReversed: null == isPayoutReversed ? _self.isPayoutReversed : isPayoutReversed // ignore: cast_nullable_to_non_nullable
as bool,hasReceipt: null == hasReceipt ? _self.hasReceipt : hasReceipt // ignore: cast_nullable_to_non_nullable
as bool,receiptIsImage: null == receiptIsImage ? _self.receiptIsImage : receiptIsImage // ignore: cast_nullable_to_non_nullable
as bool,receiptUrl: freezed == receiptUrl ? _self.receiptUrl : receiptUrl // ignore: cast_nullable_to_non_nullable
as String?,receiptFilename: freezed == receiptFilename ? _self.receiptFilename : receiptFilename // ignore: cast_nullable_to_non_nullable
as String?,decider: freezed == decider ? _self.decider : decider // ignore: cast_nullable_to_non_nullable
as WithdrawalRequestPerson?,decidedAt: freezed == decidedAt ? _self.decidedAt : decidedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,canCancel: null == canCancel ? _self.canCancel : canCancel // ignore: cast_nullable_to_non_nullable
as bool,canDecide: null == canDecide ? _self.canDecide : canDecide // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of WithdrawalRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalRequestPersonCopyWith<$Res>? get employee {
    if (_self.employee == null) {
    return null;
  }

  return $WithdrawalRequestPersonCopyWith<$Res>(_self.employee!, (value) {
    return _then(_self.copyWith(employee: value));
  });
}/// Create a copy of WithdrawalRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalRequestPersonCopyWith<$Res>? get decider {
    if (_self.decider == null) {
    return null;
  }

  return $WithdrawalRequestPersonCopyWith<$Res>(_self.decider!, (value) {
    return _then(_self.copyWith(decider: value));
  });
}
}


/// @nodoc
mixin _$WithdrawalRequestPerson {

 int get id; String get name; String? get code; String? get phone;
/// Create a copy of WithdrawalRequestPerson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WithdrawalRequestPersonCopyWith<WithdrawalRequestPerson> get copyWith => _$WithdrawalRequestPersonCopyWithImpl<WithdrawalRequestPerson>(this as WithdrawalRequestPerson, _$identity);

  /// Serializes this WithdrawalRequestPerson to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WithdrawalRequestPerson;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalRequestPerson&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.phone, _this.phone) || other.phone == _this.phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WithdrawalRequestPerson;
  return Object.hash(runtimeType,_this.id,_this.name,_this.code,_this.phone);
}

@override
String toString() {
  final _this = this as WithdrawalRequestPerson;
  return 'WithdrawalRequestPerson(id: ${_this.id}, name: ${_this.name}, code: ${_this.code}, phone: ${_this.phone})';
}


}

/// @nodoc
abstract mixin class $WithdrawalRequestPersonCopyWith<$Res>  {
  factory $WithdrawalRequestPersonCopyWith(WithdrawalRequestPerson value, $Res Function(WithdrawalRequestPerson) _then) = _$WithdrawalRequestPersonCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? code, String? phone
});




}
/// @nodoc
class _$WithdrawalRequestPersonCopyWithImpl<$Res>
    implements $WithdrawalRequestPersonCopyWith<$Res> {
  _$WithdrawalRequestPersonCopyWithImpl(this._self, this._then);

  final WithdrawalRequestPerson _self;
  final $Res Function(WithdrawalRequestPerson) _then;

/// Create a copy of WithdrawalRequestPerson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? code = freezed,Object? phone = freezed,}) {
  return _then(WithdrawalRequestPerson(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WithdrawalRequestPerson].
extension WithdrawalRequestPersonPatterns on WithdrawalRequestPerson {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WithdrawalRequestPerson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WithdrawalRequestPerson() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WithdrawalRequestPerson value)  $default,){
final _that = this;
switch (_that) {
case _WithdrawalRequestPerson():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WithdrawalRequestPerson value)?  $default,){
final _that = this;
switch (_that) {
case _WithdrawalRequestPerson() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? code,  String? phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WithdrawalRequestPerson() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.phone);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? code,  String? phone)  $default,) {final _that = this;
switch (_that) {
case _WithdrawalRequestPerson():
return $default(_that.id,_that.name,_that.code,_that.phone);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? code,  String? phone)?  $default,) {final _that = this;
switch (_that) {
case _WithdrawalRequestPerson() when $default != null:
return $default(_that.id,_that.name,_that.code,_that.phone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WithdrawalRequestPerson implements WithdrawalRequestPerson {
  const _WithdrawalRequestPerson({required this.id, required this.name, this.code, this.phone});
  factory _WithdrawalRequestPerson.fromJson(Map<String, dynamic> json) => _$WithdrawalRequestPersonFromJson(json);

@override final  int id;
@override final  String name;
@override final  String? code;
@override final  String? phone;

/// Create a copy of WithdrawalRequestPerson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WithdrawalRequestPersonCopyWith<_WithdrawalRequestPerson> get copyWith => __$WithdrawalRequestPersonCopyWithImpl<_WithdrawalRequestPerson>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WithdrawalRequestPersonToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WithdrawalRequestPerson&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.code, code) || other.code == code)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,code,phone);
}

@override
String toString() {
    return 'WithdrawalRequestPerson(id: $id, name: $name, code: $code, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$WithdrawalRequestPersonCopyWith<$Res> implements $WithdrawalRequestPersonCopyWith<$Res> {
  factory _$WithdrawalRequestPersonCopyWith(_WithdrawalRequestPerson value, $Res Function(_WithdrawalRequestPerson) _then) = __$WithdrawalRequestPersonCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? code, String? phone
});




}
/// @nodoc
class __$WithdrawalRequestPersonCopyWithImpl<$Res>
    implements _$WithdrawalRequestPersonCopyWith<$Res> {
  __$WithdrawalRequestPersonCopyWithImpl(this._self, this._then);

  final _WithdrawalRequestPerson _self;
  final $Res Function(_WithdrawalRequestPerson) _then;

/// Create a copy of WithdrawalRequestPerson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? code = freezed,Object? phone = freezed,}) {
  return _then(_WithdrawalRequestPerson(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$EmployeeBankAccount {

@JsonKey(name: 'account_name') String get accountName;@JsonKey(name: 'bank_name') String get bankName; String get iban;
/// Create a copy of EmployeeBankAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmployeeBankAccountCopyWith<EmployeeBankAccount> get copyWith => _$EmployeeBankAccountCopyWithImpl<EmployeeBankAccount>(this as EmployeeBankAccount, _$identity);

  /// Serializes this EmployeeBankAccount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EmployeeBankAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmployeeBankAccount&&(identical(other.accountName, _this.accountName) || other.accountName == _this.accountName)&&(identical(other.bankName, _this.bankName) || other.bankName == _this.bankName)&&(identical(other.iban, _this.iban) || other.iban == _this.iban));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EmployeeBankAccount;
  return Object.hash(runtimeType,_this.accountName,_this.bankName,_this.iban);
}

@override
String toString() {
  final _this = this as EmployeeBankAccount;
  return 'EmployeeBankAccount(accountName: ${_this.accountName}, bankName: ${_this.bankName}, iban: ${_this.iban})';
}


}

/// @nodoc
abstract mixin class $EmployeeBankAccountCopyWith<$Res>  {
  factory $EmployeeBankAccountCopyWith(EmployeeBankAccount value, $Res Function(EmployeeBankAccount) _then) = _$EmployeeBankAccountCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'account_name') String accountName,@JsonKey(name: 'bank_name') String bankName, String iban
});




}
/// @nodoc
class _$EmployeeBankAccountCopyWithImpl<$Res>
    implements $EmployeeBankAccountCopyWith<$Res> {
  _$EmployeeBankAccountCopyWithImpl(this._self, this._then);

  final EmployeeBankAccount _self;
  final $Res Function(EmployeeBankAccount) _then;

/// Create a copy of EmployeeBankAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? accountName = null,Object? bankName = null,Object? iban = null,}) {
  return _then(EmployeeBankAccount(
accountName: null == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,iban: null == iban ? _self.iban : iban // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [EmployeeBankAccount].
extension EmployeeBankAccountPatterns on EmployeeBankAccount {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EmployeeBankAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EmployeeBankAccount() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EmployeeBankAccount value)  $default,){
final _that = this;
switch (_that) {
case _EmployeeBankAccount():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EmployeeBankAccount value)?  $default,){
final _that = this;
switch (_that) {
case _EmployeeBankAccount() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'account_name')  String accountName, @JsonKey(name: 'bank_name')  String bankName,  String iban)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EmployeeBankAccount() when $default != null:
return $default(_that.accountName,_that.bankName,_that.iban);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'account_name')  String accountName, @JsonKey(name: 'bank_name')  String bankName,  String iban)  $default,) {final _that = this;
switch (_that) {
case _EmployeeBankAccount():
return $default(_that.accountName,_that.bankName,_that.iban);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'account_name')  String accountName, @JsonKey(name: 'bank_name')  String bankName,  String iban)?  $default,) {final _that = this;
switch (_that) {
case _EmployeeBankAccount() when $default != null:
return $default(_that.accountName,_that.bankName,_that.iban);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EmployeeBankAccount implements EmployeeBankAccount {
  const _EmployeeBankAccount({@JsonKey(name: 'account_name') required this.accountName, @JsonKey(name: 'bank_name') required this.bankName, required this.iban});
  factory _EmployeeBankAccount.fromJson(Map<String, dynamic> json) => _$EmployeeBankAccountFromJson(json);

@override@JsonKey(name: 'account_name') final  String accountName;
@override@JsonKey(name: 'bank_name') final  String bankName;
@override final  String iban;

/// Create a copy of EmployeeBankAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmployeeBankAccountCopyWith<_EmployeeBankAccount> get copyWith => __$EmployeeBankAccountCopyWithImpl<_EmployeeBankAccount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EmployeeBankAccountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EmployeeBankAccount&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.iban, iban) || other.iban == iban));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,accountName,bankName,iban);
}

@override
String toString() {
    return 'EmployeeBankAccount(accountName: $accountName, bankName: $bankName, iban: $iban)';
}


}

/// @nodoc
abstract mixin class _$EmployeeBankAccountCopyWith<$Res> implements $EmployeeBankAccountCopyWith<$Res> {
  factory _$EmployeeBankAccountCopyWith(_EmployeeBankAccount value, $Res Function(_EmployeeBankAccount) _then) = __$EmployeeBankAccountCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'account_name') String accountName,@JsonKey(name: 'bank_name') String bankName, String iban
});




}
/// @nodoc
class __$EmployeeBankAccountCopyWithImpl<$Res>
    implements _$EmployeeBankAccountCopyWith<$Res> {
  __$EmployeeBankAccountCopyWithImpl(this._self, this._then);

  final _EmployeeBankAccount _self;
  final $Res Function(_EmployeeBankAccount) _then;

/// Create a copy of EmployeeBankAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? accountName = null,Object? bankName = null,Object? iban = null,}) {
  return _then(_EmployeeBankAccount(
accountName: null == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,iban: null == iban ? _self.iban : iban // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$WithdrawalRequestWrite {

 WithdrawalRequest get request; EmployeeWallet get wallet;
/// Create a copy of WithdrawalRequestWrite
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WithdrawalRequestWriteCopyWith<WithdrawalRequestWrite> get copyWith => _$WithdrawalRequestWriteCopyWithImpl<WithdrawalRequestWrite>(this as WithdrawalRequestWrite, _$identity);

  /// Serializes this WithdrawalRequestWrite to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WithdrawalRequestWrite;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalRequestWrite&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.wallet, _this.wallet) || other.wallet == _this.wallet));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WithdrawalRequestWrite;
  return Object.hash(runtimeType,_this.request,_this.wallet);
}

@override
String toString() {
  final _this = this as WithdrawalRequestWrite;
  return 'WithdrawalRequestWrite(request: ${_this.request}, wallet: ${_this.wallet})';
}


}

/// @nodoc
abstract mixin class $WithdrawalRequestWriteCopyWith<$Res>  {
  factory $WithdrawalRequestWriteCopyWith(WithdrawalRequestWrite value, $Res Function(WithdrawalRequestWrite) _then) = _$WithdrawalRequestWriteCopyWithImpl;
@useResult
$Res call({
 WithdrawalRequest request, EmployeeWallet wallet
});


$WithdrawalRequestCopyWith<$Res> get request;$EmployeeWalletCopyWith<$Res> get wallet;

}
/// @nodoc
class _$WithdrawalRequestWriteCopyWithImpl<$Res>
    implements $WithdrawalRequestWriteCopyWith<$Res> {
  _$WithdrawalRequestWriteCopyWithImpl(this._self, this._then);

  final WithdrawalRequestWrite _self;
  final $Res Function(WithdrawalRequestWrite) _then;

/// Create a copy of WithdrawalRequestWrite
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? request = null,Object? wallet = null,}) {
  return _then(WithdrawalRequestWrite(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as WithdrawalRequest,wallet: null == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as EmployeeWallet,
  ));
}
/// Create a copy of WithdrawalRequestWrite
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalRequestCopyWith<$Res> get request {
  
  return $WithdrawalRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}/// Create a copy of WithdrawalRequestWrite
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EmployeeWalletCopyWith<$Res> get wallet {
  
  return $EmployeeWalletCopyWith<$Res>(_self.wallet, (value) {
    return _then(_self.copyWith(wallet: value));
  });
}
}


/// Adds pattern-matching-related methods to [WithdrawalRequestWrite].
extension WithdrawalRequestWritePatterns on WithdrawalRequestWrite {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WithdrawalRequestWrite value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WithdrawalRequestWrite() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WithdrawalRequestWrite value)  $default,){
final _that = this;
switch (_that) {
case _WithdrawalRequestWrite():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WithdrawalRequestWrite value)?  $default,){
final _that = this;
switch (_that) {
case _WithdrawalRequestWrite() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WithdrawalRequest request,  EmployeeWallet wallet)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WithdrawalRequestWrite() when $default != null:
return $default(_that.request,_that.wallet);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WithdrawalRequest request,  EmployeeWallet wallet)  $default,) {final _that = this;
switch (_that) {
case _WithdrawalRequestWrite():
return $default(_that.request,_that.wallet);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WithdrawalRequest request,  EmployeeWallet wallet)?  $default,) {final _that = this;
switch (_that) {
case _WithdrawalRequestWrite() when $default != null:
return $default(_that.request,_that.wallet);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WithdrawalRequestWrite implements WithdrawalRequestWrite {
  const _WithdrawalRequestWrite({required this.request, required this.wallet});
  factory _WithdrawalRequestWrite.fromJson(Map<String, dynamic> json) => _$WithdrawalRequestWriteFromJson(json);

@override final  WithdrawalRequest request;
@override final  EmployeeWallet wallet;

/// Create a copy of WithdrawalRequestWrite
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WithdrawalRequestWriteCopyWith<_WithdrawalRequestWrite> get copyWith => __$WithdrawalRequestWriteCopyWithImpl<_WithdrawalRequestWrite>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WithdrawalRequestWriteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WithdrawalRequestWrite&&(identical(other.request, request) || other.request == request)&&(identical(other.wallet, wallet) || other.wallet == wallet));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,request,wallet);
}

@override
String toString() {
    return 'WithdrawalRequestWrite(request: $request, wallet: $wallet)';
}


}

/// @nodoc
abstract mixin class _$WithdrawalRequestWriteCopyWith<$Res> implements $WithdrawalRequestWriteCopyWith<$Res> {
  factory _$WithdrawalRequestWriteCopyWith(_WithdrawalRequestWrite value, $Res Function(_WithdrawalRequestWrite) _then) = __$WithdrawalRequestWriteCopyWithImpl;
@override @useResult
$Res call({
 WithdrawalRequest request, EmployeeWallet wallet
});


@override $WithdrawalRequestCopyWith<$Res> get request;@override $EmployeeWalletCopyWith<$Res> get wallet;

}
/// @nodoc
class __$WithdrawalRequestWriteCopyWithImpl<$Res>
    implements _$WithdrawalRequestWriteCopyWith<$Res> {
  __$WithdrawalRequestWriteCopyWithImpl(this._self, this._then);

  final _WithdrawalRequestWrite _self;
  final $Res Function(_WithdrawalRequestWrite) _then;

/// Create a copy of WithdrawalRequestWrite
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? request = null,Object? wallet = null,}) {
  return _then(_WithdrawalRequestWrite(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as WithdrawalRequest,wallet: null == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as EmployeeWallet,
  ));
}

/// Create a copy of WithdrawalRequestWrite
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalRequestCopyWith<$Res> get request {
  
  return $WithdrawalRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}/// Create a copy of WithdrawalRequestWrite
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EmployeeWalletCopyWith<$Res> get wallet {
  
  return $EmployeeWalletCopyWith<$Res>(_self.wallet, (value) {
    return _then(_self.copyWith(wallet: value));
  });
}
}

/// @nodoc
mixin _$WithdrawalRequestDraft {

 String get amount; EmployeeWalletMethod get method; String? get bankName; String? get accountName; String? get accountNumber; String? get note;
/// Create a copy of WithdrawalRequestDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WithdrawalRequestDraftCopyWith<WithdrawalRequestDraft> get copyWith => _$WithdrawalRequestDraftCopyWithImpl<WithdrawalRequestDraft>(this as WithdrawalRequestDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WithdrawalRequestDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalRequestDraft&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.bankName, _this.bankName) || other.bankName == _this.bankName)&&(identical(other.accountName, _this.accountName) || other.accountName == _this.accountName)&&(identical(other.accountNumber, _this.accountNumber) || other.accountNumber == _this.accountNumber)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as WithdrawalRequestDraft;
  return Object.hash(runtimeType,_this.amount,_this.method,_this.bankName,_this.accountName,_this.accountNumber,_this.note);
}

@override
String toString() {
  final _this = this as WithdrawalRequestDraft;
  return 'WithdrawalRequestDraft(amount: ${_this.amount}, method: ${_this.method}, bankName: ${_this.bankName}, accountName: ${_this.accountName}, accountNumber: ${_this.accountNumber}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $WithdrawalRequestDraftCopyWith<$Res>  {
  factory $WithdrawalRequestDraftCopyWith(WithdrawalRequestDraft value, $Res Function(WithdrawalRequestDraft) _then) = _$WithdrawalRequestDraftCopyWithImpl;
@useResult
$Res call({
 String amount, EmployeeWalletMethod method, String? bankName, String? accountName, String? accountNumber, String? note
});




}
/// @nodoc
class _$WithdrawalRequestDraftCopyWithImpl<$Res>
    implements $WithdrawalRequestDraftCopyWith<$Res> {
  _$WithdrawalRequestDraftCopyWithImpl(this._self, this._then);

  final WithdrawalRequestDraft _self;
  final $Res Function(WithdrawalRequestDraft) _then;

/// Create a copy of WithdrawalRequestDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? amount = null,Object? method = null,Object? bankName = freezed,Object? accountName = freezed,Object? accountNumber = freezed,Object? note = freezed,}) {
  return _then(WithdrawalRequestDraft(
amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as EmployeeWalletMethod,bankName: freezed == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String?,accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,accountNumber: freezed == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WithdrawalRequestDraft].
extension WithdrawalRequestDraftPatterns on WithdrawalRequestDraft {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WithdrawalRequestDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WithdrawalRequestDraft() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WithdrawalRequestDraft value)  $default,){
final _that = this;
switch (_that) {
case _WithdrawalRequestDraft():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WithdrawalRequestDraft value)?  $default,){
final _that = this;
switch (_that) {
case _WithdrawalRequestDraft() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String amount,  EmployeeWalletMethod method,  String? bankName,  String? accountName,  String? accountNumber,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WithdrawalRequestDraft() when $default != null:
return $default(_that.amount,_that.method,_that.bankName,_that.accountName,_that.accountNumber,_that.note);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String amount,  EmployeeWalletMethod method,  String? bankName,  String? accountName,  String? accountNumber,  String? note)  $default,) {final _that = this;
switch (_that) {
case _WithdrawalRequestDraft():
return $default(_that.amount,_that.method,_that.bankName,_that.accountName,_that.accountNumber,_that.note);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String amount,  EmployeeWalletMethod method,  String? bankName,  String? accountName,  String? accountNumber,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _WithdrawalRequestDraft() when $default != null:
return $default(_that.amount,_that.method,_that.bankName,_that.accountName,_that.accountNumber,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _WithdrawalRequestDraft implements WithdrawalRequestDraft {
  const _WithdrawalRequestDraft({required this.amount, required this.method, this.bankName, this.accountName, this.accountNumber, this.note});
  

@override final  String amount;
@override final  EmployeeWalletMethod method;
@override final  String? bankName;
@override final  String? accountName;
@override final  String? accountNumber;
@override final  String? note;

/// Create a copy of WithdrawalRequestDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WithdrawalRequestDraftCopyWith<_WithdrawalRequestDraft> get copyWith => __$WithdrawalRequestDraftCopyWithImpl<_WithdrawalRequestDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WithdrawalRequestDraft&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.method, method) || other.method == method)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.accountName, accountName) || other.accountName == accountName)&&(identical(other.accountNumber, accountNumber) || other.accountNumber == accountNumber)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,amount,method,bankName,accountName,accountNumber,note);
}

@override
String toString() {
    return 'WithdrawalRequestDraft(amount: $amount, method: $method, bankName: $bankName, accountName: $accountName, accountNumber: $accountNumber, note: $note)';
}


}

/// @nodoc
abstract mixin class _$WithdrawalRequestDraftCopyWith<$Res> implements $WithdrawalRequestDraftCopyWith<$Res> {
  factory _$WithdrawalRequestDraftCopyWith(_WithdrawalRequestDraft value, $Res Function(_WithdrawalRequestDraft) _then) = __$WithdrawalRequestDraftCopyWithImpl;
@override @useResult
$Res call({
 String amount, EmployeeWalletMethod method, String? bankName, String? accountName, String? accountNumber, String? note
});




}
/// @nodoc
class __$WithdrawalRequestDraftCopyWithImpl<$Res>
    implements _$WithdrawalRequestDraftCopyWith<$Res> {
  __$WithdrawalRequestDraftCopyWithImpl(this._self, this._then);

  final _WithdrawalRequestDraft _self;
  final $Res Function(_WithdrawalRequestDraft) _then;

/// Create a copy of WithdrawalRequestDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? amount = null,Object? method = null,Object? bankName = freezed,Object? accountName = freezed,Object? accountNumber = freezed,Object? note = freezed,}) {
  return _then(_WithdrawalRequestDraft(
amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as EmployeeWalletMethod,bankName: freezed == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String?,accountName: freezed == accountName ? _self.accountName : accountName // ignore: cast_nullable_to_non_nullable
as String?,accountNumber: freezed == accountNumber ? _self.accountNumber : accountNumber // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$WithdrawalApprovalDraft {

/// `null` for «تلقائي»: the server picks the account.
 int? get treasuryAccountId; String? get reference; String? get receiptPath; String? get receiptFilename;
/// Create a copy of WithdrawalApprovalDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WithdrawalApprovalDraftCopyWith<WithdrawalApprovalDraft> get copyWith => _$WithdrawalApprovalDraftCopyWithImpl<WithdrawalApprovalDraft>(this as WithdrawalApprovalDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WithdrawalApprovalDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalApprovalDraft&&(identical(other.treasuryAccountId, _this.treasuryAccountId) || other.treasuryAccountId == _this.treasuryAccountId)&&(identical(other.reference, _this.reference) || other.reference == _this.reference)&&(identical(other.receiptPath, _this.receiptPath) || other.receiptPath == _this.receiptPath)&&(identical(other.receiptFilename, _this.receiptFilename) || other.receiptFilename == _this.receiptFilename));
}


@override
int get hashCode {
  final _this = this as WithdrawalApprovalDraft;
  return Object.hash(runtimeType,_this.treasuryAccountId,_this.reference,_this.receiptPath,_this.receiptFilename);
}

@override
String toString() {
  final _this = this as WithdrawalApprovalDraft;
  return 'WithdrawalApprovalDraft(treasuryAccountId: ${_this.treasuryAccountId}, reference: ${_this.reference}, receiptPath: ${_this.receiptPath}, receiptFilename: ${_this.receiptFilename})';
}


}

/// @nodoc
abstract mixin class $WithdrawalApprovalDraftCopyWith<$Res>  {
  factory $WithdrawalApprovalDraftCopyWith(WithdrawalApprovalDraft value, $Res Function(WithdrawalApprovalDraft) _then) = _$WithdrawalApprovalDraftCopyWithImpl;
@useResult
$Res call({
 int? treasuryAccountId, String? reference, String? receiptPath, String? receiptFilename
});




}
/// @nodoc
class _$WithdrawalApprovalDraftCopyWithImpl<$Res>
    implements $WithdrawalApprovalDraftCopyWith<$Res> {
  _$WithdrawalApprovalDraftCopyWithImpl(this._self, this._then);

  final WithdrawalApprovalDraft _self;
  final $Res Function(WithdrawalApprovalDraft) _then;

/// Create a copy of WithdrawalApprovalDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? treasuryAccountId = freezed,Object? reference = freezed,Object? receiptPath = freezed,Object? receiptFilename = freezed,}) {
  return _then(WithdrawalApprovalDraft(
treasuryAccountId: freezed == treasuryAccountId ? _self.treasuryAccountId : treasuryAccountId // ignore: cast_nullable_to_non_nullable
as int?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,receiptPath: freezed == receiptPath ? _self.receiptPath : receiptPath // ignore: cast_nullable_to_non_nullable
as String?,receiptFilename: freezed == receiptFilename ? _self.receiptFilename : receiptFilename // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WithdrawalApprovalDraft].
extension WithdrawalApprovalDraftPatterns on WithdrawalApprovalDraft {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WithdrawalApprovalDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WithdrawalApprovalDraft() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WithdrawalApprovalDraft value)  $default,){
final _that = this;
switch (_that) {
case _WithdrawalApprovalDraft():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WithdrawalApprovalDraft value)?  $default,){
final _that = this;
switch (_that) {
case _WithdrawalApprovalDraft() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? treasuryAccountId,  String? reference,  String? receiptPath,  String? receiptFilename)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WithdrawalApprovalDraft() when $default != null:
return $default(_that.treasuryAccountId,_that.reference,_that.receiptPath,_that.receiptFilename);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? treasuryAccountId,  String? reference,  String? receiptPath,  String? receiptFilename)  $default,) {final _that = this;
switch (_that) {
case _WithdrawalApprovalDraft():
return $default(_that.treasuryAccountId,_that.reference,_that.receiptPath,_that.receiptFilename);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? treasuryAccountId,  String? reference,  String? receiptPath,  String? receiptFilename)?  $default,) {final _that = this;
switch (_that) {
case _WithdrawalApprovalDraft() when $default != null:
return $default(_that.treasuryAccountId,_that.reference,_that.receiptPath,_that.receiptFilename);case _:
  return null;

}
}

}

/// @nodoc


class _WithdrawalApprovalDraft implements WithdrawalApprovalDraft {
  const _WithdrawalApprovalDraft({this.treasuryAccountId, this.reference, this.receiptPath, this.receiptFilename});
  

/// `null` for «تلقائي»: the server picks the account.
@override final  int? treasuryAccountId;
@override final  String? reference;
@override final  String? receiptPath;
@override final  String? receiptFilename;

/// Create a copy of WithdrawalApprovalDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WithdrawalApprovalDraftCopyWith<_WithdrawalApprovalDraft> get copyWith => __$WithdrawalApprovalDraftCopyWithImpl<_WithdrawalApprovalDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WithdrawalApprovalDraft&&(identical(other.treasuryAccountId, treasuryAccountId) || other.treasuryAccountId == treasuryAccountId)&&(identical(other.reference, reference) || other.reference == reference)&&(identical(other.receiptPath, receiptPath) || other.receiptPath == receiptPath)&&(identical(other.receiptFilename, receiptFilename) || other.receiptFilename == receiptFilename));
}


@override
int get hashCode {
    return Object.hash(runtimeType,treasuryAccountId,reference,receiptPath,receiptFilename);
}

@override
String toString() {
    return 'WithdrawalApprovalDraft(treasuryAccountId: $treasuryAccountId, reference: $reference, receiptPath: $receiptPath, receiptFilename: $receiptFilename)';
}


}

/// @nodoc
abstract mixin class _$WithdrawalApprovalDraftCopyWith<$Res> implements $WithdrawalApprovalDraftCopyWith<$Res> {
  factory _$WithdrawalApprovalDraftCopyWith(_WithdrawalApprovalDraft value, $Res Function(_WithdrawalApprovalDraft) _then) = __$WithdrawalApprovalDraftCopyWithImpl;
@override @useResult
$Res call({
 int? treasuryAccountId, String? reference, String? receiptPath, String? receiptFilename
});




}
/// @nodoc
class __$WithdrawalApprovalDraftCopyWithImpl<$Res>
    implements _$WithdrawalApprovalDraftCopyWith<$Res> {
  __$WithdrawalApprovalDraftCopyWithImpl(this._self, this._then);

  final _WithdrawalApprovalDraft _self;
  final $Res Function(_WithdrawalApprovalDraft) _then;

/// Create a copy of WithdrawalApprovalDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? treasuryAccountId = freezed,Object? reference = freezed,Object? receiptPath = freezed,Object? receiptFilename = freezed,}) {
  return _then(_WithdrawalApprovalDraft(
treasuryAccountId: freezed == treasuryAccountId ? _self.treasuryAccountId : treasuryAccountId // ignore: cast_nullable_to_non_nullable
as int?,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,receiptPath: freezed == receiptPath ? _self.receiptPath : receiptPath // ignore: cast_nullable_to_non_nullable
as String?,receiptFilename: freezed == receiptFilename ? _self.receiptFilename : receiptFilename // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
