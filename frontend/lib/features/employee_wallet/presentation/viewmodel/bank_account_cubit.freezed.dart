// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bank_account_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BankAccountState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BankAccountState()';
}


}

/// @nodoc
class $BankAccountStateCopyWith<$Res>  {
$BankAccountStateCopyWith(BankAccountState _, $Res Function(BankAccountState) __);
}


/// Adds pattern-matching-related methods to [BankAccountState].
extension BankAccountStatePatterns on BankAccountState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BankAccountIdle value)?  idle,TResult Function( BankAccountSaving value)?  saving,TResult Function( BankAccountRemoving value)?  removing,TResult Function( BankAccountFailed value)?  failed,TResult Function( BankAccountDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BankAccountIdle() when idle != null:
return idle(_that);case BankAccountSaving() when saving != null:
return saving(_that);case BankAccountRemoving() when removing != null:
return removing(_that);case BankAccountFailed() when failed != null:
return failed(_that);case BankAccountDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BankAccountIdle value)  idle,required TResult Function( BankAccountSaving value)  saving,required TResult Function( BankAccountRemoving value)  removing,required TResult Function( BankAccountFailed value)  failed,required TResult Function( BankAccountDone value)  done,}){
final _that = this;
switch (_that) {
case BankAccountIdle():
return idle(_that);case BankAccountSaving():
return saving(_that);case BankAccountRemoving():
return removing(_that);case BankAccountFailed():
return failed(_that);case BankAccountDone():
return done(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BankAccountIdle value)?  idle,TResult? Function( BankAccountSaving value)?  saving,TResult? Function( BankAccountRemoving value)?  removing,TResult? Function( BankAccountFailed value)?  failed,TResult? Function( BankAccountDone value)?  done,}){
final _that = this;
switch (_that) {
case BankAccountIdle() when idle != null:
return idle(_that);case BankAccountSaving() when saving != null:
return saving(_that);case BankAccountRemoving() when removing != null:
return removing(_that);case BankAccountFailed() when failed != null:
return failed(_that);case BankAccountDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  saving,TResult Function()?  removing,TResult Function( Failure failure)?  failed,TResult Function( EmployeeWallet wallet)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BankAccountIdle() when idle != null:
return idle();case BankAccountSaving() when saving != null:
return saving();case BankAccountRemoving() when removing != null:
return removing();case BankAccountFailed() when failed != null:
return failed(_that.failure);case BankAccountDone() when done != null:
return done(_that.wallet);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  saving,required TResult Function()  removing,required TResult Function( Failure failure)  failed,required TResult Function( EmployeeWallet wallet)  done,}) {final _that = this;
switch (_that) {
case BankAccountIdle():
return idle();case BankAccountSaving():
return saving();case BankAccountRemoving():
return removing();case BankAccountFailed():
return failed(_that.failure);case BankAccountDone():
return done(_that.wallet);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  saving,TResult? Function()?  removing,TResult? Function( Failure failure)?  failed,TResult? Function( EmployeeWallet wallet)?  done,}) {final _that = this;
switch (_that) {
case BankAccountIdle() when idle != null:
return idle();case BankAccountSaving() when saving != null:
return saving();case BankAccountRemoving() when removing != null:
return removing();case BankAccountFailed() when failed != null:
return failed(_that.failure);case BankAccountDone() when done != null:
return done(_that.wallet);case _:
  return null;

}
}

}

/// @nodoc


class BankAccountIdle implements BankAccountState {
  const BankAccountIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BankAccountState.idle()';
}


}




/// @nodoc


class BankAccountSaving implements BankAccountState {
  const BankAccountSaving();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountSaving);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BankAccountState.saving()';
}


}




/// @nodoc


class BankAccountRemoving implements BankAccountState {
  const BankAccountRemoving();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountRemoving);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BankAccountState.removing()';
}


}




/// @nodoc


class BankAccountFailed implements BankAccountState {
  const BankAccountFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of BankAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankAccountFailedCopyWith<BankAccountFailed> get copyWith => _$BankAccountFailedCopyWithImpl<BankAccountFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'BankAccountState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $BankAccountFailedCopyWith<$Res> implements $BankAccountStateCopyWith<$Res> {
  factory $BankAccountFailedCopyWith(BankAccountFailed value, $Res Function(BankAccountFailed) _then) = _$BankAccountFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$BankAccountFailedCopyWithImpl<$Res>
    implements $BankAccountFailedCopyWith<$Res> {
  _$BankAccountFailedCopyWithImpl(this._self, this._then);

  final BankAccountFailed _self;
  final $Res Function(BankAccountFailed) _then;

/// Create a copy of BankAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(BankAccountFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of BankAccountState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc


class BankAccountDone implements BankAccountState {
  const BankAccountDone(this.wallet);
  

 final  EmployeeWallet wallet;

/// Create a copy of BankAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BankAccountDoneCopyWith<BankAccountDone> get copyWith => _$BankAccountDoneCopyWithImpl<BankAccountDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BankAccountDone&&(identical(other.wallet, wallet) || other.wallet == wallet));
}


@override
int get hashCode {
    return Object.hash(runtimeType,wallet);
}

@override
String toString() {
    return 'BankAccountState.done(wallet: $wallet)';
}


}

/// @nodoc
abstract mixin class $BankAccountDoneCopyWith<$Res> implements $BankAccountStateCopyWith<$Res> {
  factory $BankAccountDoneCopyWith(BankAccountDone value, $Res Function(BankAccountDone) _then) = _$BankAccountDoneCopyWithImpl;
@useResult
$Res call({
 EmployeeWallet wallet
});


$EmployeeWalletCopyWith<$Res> get wallet;

}
/// @nodoc
class _$BankAccountDoneCopyWithImpl<$Res>
    implements $BankAccountDoneCopyWith<$Res> {
  _$BankAccountDoneCopyWithImpl(this._self, this._then);

  final BankAccountDone _self;
  final $Res Function(BankAccountDone) _then;

/// Create a copy of BankAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? wallet = null,}) {
  return _then(BankAccountDone(
null == wallet ? _self.wallet : wallet // ignore: cast_nullable_to_non_nullable
as EmployeeWallet,
  ));
}

/// Create a copy of BankAccountState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EmployeeWalletCopyWith<$Res> get wallet {
  
  return $EmployeeWalletCopyWith<$Res>(_self.wallet, (value) {
    return _then(_self.copyWith(wallet: value));
  });
}
}

// dart format on
