// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'withdrawal_action_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WithdrawalActionState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalActionState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WithdrawalActionState()';
}


}

/// @nodoc
class $WithdrawalActionStateCopyWith<$Res>  {
$WithdrawalActionStateCopyWith(WithdrawalActionState _, $Res Function(WithdrawalActionState) __);
}


/// Adds pattern-matching-related methods to [WithdrawalActionState].
extension WithdrawalActionStatePatterns on WithdrawalActionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( WithdrawalActionIdle value)?  idle,TResult Function( WithdrawalActionWorking value)?  working,TResult Function( WithdrawalActionFailed value)?  failed,TResult Function( WithdrawalActionDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case WithdrawalActionIdle() when idle != null:
return idle(_that);case WithdrawalActionWorking() when working != null:
return working(_that);case WithdrawalActionFailed() when failed != null:
return failed(_that);case WithdrawalActionDone() when done != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( WithdrawalActionIdle value)  idle,required TResult Function( WithdrawalActionWorking value)  working,required TResult Function( WithdrawalActionFailed value)  failed,required TResult Function( WithdrawalActionDone value)  done,}){
final _that = this;
switch (_that) {
case WithdrawalActionIdle():
return idle(_that);case WithdrawalActionWorking():
return working(_that);case WithdrawalActionFailed():
return failed(_that);case WithdrawalActionDone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( WithdrawalActionIdle value)?  idle,TResult? Function( WithdrawalActionWorking value)?  working,TResult? Function( WithdrawalActionFailed value)?  failed,TResult? Function( WithdrawalActionDone value)?  done,}){
final _that = this;
switch (_that) {
case WithdrawalActionIdle() when idle != null:
return idle(_that);case WithdrawalActionWorking() when working != null:
return working(_that);case WithdrawalActionFailed() when failed != null:
return failed(_that);case WithdrawalActionDone() when done != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  working,TResult Function( Failure failure)?  failed,TResult Function( WithdrawalRequestWrite write)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case WithdrawalActionIdle() when idle != null:
return idle();case WithdrawalActionWorking() when working != null:
return working();case WithdrawalActionFailed() when failed != null:
return failed(_that.failure);case WithdrawalActionDone() when done != null:
return done(_that.write);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  working,required TResult Function( Failure failure)  failed,required TResult Function( WithdrawalRequestWrite write)  done,}) {final _that = this;
switch (_that) {
case WithdrawalActionIdle():
return idle();case WithdrawalActionWorking():
return working();case WithdrawalActionFailed():
return failed(_that.failure);case WithdrawalActionDone():
return done(_that.write);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  working,TResult? Function( Failure failure)?  failed,TResult? Function( WithdrawalRequestWrite write)?  done,}) {final _that = this;
switch (_that) {
case WithdrawalActionIdle() when idle != null:
return idle();case WithdrawalActionWorking() when working != null:
return working();case WithdrawalActionFailed() when failed != null:
return failed(_that.failure);case WithdrawalActionDone() when done != null:
return done(_that.write);case _:
  return null;

}
}

}

/// @nodoc


class WithdrawalActionIdle implements WithdrawalActionState {
  const WithdrawalActionIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalActionIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WithdrawalActionState.idle()';
}


}




/// @nodoc


class WithdrawalActionWorking implements WithdrawalActionState {
  const WithdrawalActionWorking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalActionWorking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'WithdrawalActionState.working()';
}


}




/// @nodoc


class WithdrawalActionFailed implements WithdrawalActionState {
  const WithdrawalActionFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of WithdrawalActionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WithdrawalActionFailedCopyWith<WithdrawalActionFailed> get copyWith => _$WithdrawalActionFailedCopyWithImpl<WithdrawalActionFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalActionFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'WithdrawalActionState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $WithdrawalActionFailedCopyWith<$Res> implements $WithdrawalActionStateCopyWith<$Res> {
  factory $WithdrawalActionFailedCopyWith(WithdrawalActionFailed value, $Res Function(WithdrawalActionFailed) _then) = _$WithdrawalActionFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$WithdrawalActionFailedCopyWithImpl<$Res>
    implements $WithdrawalActionFailedCopyWith<$Res> {
  _$WithdrawalActionFailedCopyWithImpl(this._self, this._then);

  final WithdrawalActionFailed _self;
  final $Res Function(WithdrawalActionFailed) _then;

/// Create a copy of WithdrawalActionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(WithdrawalActionFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of WithdrawalActionState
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


class WithdrawalActionDone implements WithdrawalActionState {
  const WithdrawalActionDone(this.write);
  

 final  WithdrawalRequestWrite write;

/// Create a copy of WithdrawalActionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WithdrawalActionDoneCopyWith<WithdrawalActionDone> get copyWith => _$WithdrawalActionDoneCopyWithImpl<WithdrawalActionDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is WithdrawalActionDone&&(identical(other.write, write) || other.write == write));
}


@override
int get hashCode {
    return Object.hash(runtimeType,write);
}

@override
String toString() {
    return 'WithdrawalActionState.done(write: $write)';
}


}

/// @nodoc
abstract mixin class $WithdrawalActionDoneCopyWith<$Res> implements $WithdrawalActionStateCopyWith<$Res> {
  factory $WithdrawalActionDoneCopyWith(WithdrawalActionDone value, $Res Function(WithdrawalActionDone) _then) = _$WithdrawalActionDoneCopyWithImpl;
@useResult
$Res call({
 WithdrawalRequestWrite write
});


$WithdrawalRequestWriteCopyWith<$Res> get write;

}
/// @nodoc
class _$WithdrawalActionDoneCopyWithImpl<$Res>
    implements $WithdrawalActionDoneCopyWith<$Res> {
  _$WithdrawalActionDoneCopyWithImpl(this._self, this._then);

  final WithdrawalActionDone _self;
  final $Res Function(WithdrawalActionDone) _then;

/// Create a copy of WithdrawalActionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? write = null,}) {
  return _then(WithdrawalActionDone(
null == write ? _self.write : write // ignore: cast_nullable_to_non_nullable
as WithdrawalRequestWrite,
  ));
}

/// Create a copy of WithdrawalActionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WithdrawalRequestWriteCopyWith<$Res> get write {
  
  return $WithdrawalRequestWriteCopyWith<$Res>(_self.write, (value) {
    return _then(_self.copyWith(write: value));
  });
}
}

// dart format on
