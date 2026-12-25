// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'return_to_vendor_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ReturnToVendorState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReturnToVendorState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReturnToVendorState()';
}


}

/// @nodoc
class $ReturnToVendorStateCopyWith<$Res>  {
$ReturnToVendorStateCopyWith(ReturnToVendorState _, $Res Function(ReturnToVendorState) __);
}


/// Adds pattern-matching-related methods to [ReturnToVendorState].
extension ReturnToVendorStatePatterns on ReturnToVendorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ReturnToVendorLoading value)?  loading,TResult Function( ReturnToVendorUnavailable value)?  unavailable,TResult Function( ReturnToVendorReady value)?  ready,TResult Function( ReturnToVendorSending value)?  sending,TResult Function( ReturnToVendorReturned value)?  returned,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ReturnToVendorLoading() when loading != null:
return loading(_that);case ReturnToVendorUnavailable() when unavailable != null:
return unavailable(_that);case ReturnToVendorReady() when ready != null:
return ready(_that);case ReturnToVendorSending() when sending != null:
return sending(_that);case ReturnToVendorReturned() when returned != null:
return returned(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ReturnToVendorLoading value)  loading,required TResult Function( ReturnToVendorUnavailable value)  unavailable,required TResult Function( ReturnToVendorReady value)  ready,required TResult Function( ReturnToVendorSending value)  sending,required TResult Function( ReturnToVendorReturned value)  returned,}){
final _that = this;
switch (_that) {
case ReturnToVendorLoading():
return loading(_that);case ReturnToVendorUnavailable():
return unavailable(_that);case ReturnToVendorReady():
return ready(_that);case ReturnToVendorSending():
return sending(_that);case ReturnToVendorReturned():
return returned(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ReturnToVendorLoading value)?  loading,TResult? Function( ReturnToVendorUnavailable value)?  unavailable,TResult? Function( ReturnToVendorReady value)?  ready,TResult? Function( ReturnToVendorSending value)?  sending,TResult? Function( ReturnToVendorReturned value)?  returned,}){
final _that = this;
switch (_that) {
case ReturnToVendorLoading() when loading != null:
return loading(_that);case ReturnToVendorUnavailable() when unavailable != null:
return unavailable(_that);case ReturnToVendorReady() when ready != null:
return ready(_that);case ReturnToVendorSending() when sending != null:
return sending(_that);case ReturnToVendorReturned() when returned != null:
return returned(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Failure failure)?  unavailable,TResult Function( PurchaseOrderReturnables returnables,  Failure? refusal)?  ready,TResult Function( PurchaseOrderReturnables returnables)?  sending,TResult Function( PurchaseOrderReturnables returnables)?  returned,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ReturnToVendorLoading() when loading != null:
return loading();case ReturnToVendorUnavailable() when unavailable != null:
return unavailable(_that.failure);case ReturnToVendorReady() when ready != null:
return ready(_that.returnables,_that.refusal);case ReturnToVendorSending() when sending != null:
return sending(_that.returnables);case ReturnToVendorReturned() when returned != null:
return returned(_that.returnables);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Failure failure)  unavailable,required TResult Function( PurchaseOrderReturnables returnables,  Failure? refusal)  ready,required TResult Function( PurchaseOrderReturnables returnables)  sending,required TResult Function( PurchaseOrderReturnables returnables)  returned,}) {final _that = this;
switch (_that) {
case ReturnToVendorLoading():
return loading();case ReturnToVendorUnavailable():
return unavailable(_that.failure);case ReturnToVendorReady():
return ready(_that.returnables,_that.refusal);case ReturnToVendorSending():
return sending(_that.returnables);case ReturnToVendorReturned():
return returned(_that.returnables);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Failure failure)?  unavailable,TResult? Function( PurchaseOrderReturnables returnables,  Failure? refusal)?  ready,TResult? Function( PurchaseOrderReturnables returnables)?  sending,TResult? Function( PurchaseOrderReturnables returnables)?  returned,}) {final _that = this;
switch (_that) {
case ReturnToVendorLoading() when loading != null:
return loading();case ReturnToVendorUnavailable() when unavailable != null:
return unavailable(_that.failure);case ReturnToVendorReady() when ready != null:
return ready(_that.returnables,_that.refusal);case ReturnToVendorSending() when sending != null:
return sending(_that.returnables);case ReturnToVendorReturned() when returned != null:
return returned(_that.returnables);case _:
  return null;

}
}

}

/// @nodoc


class ReturnToVendorLoading implements ReturnToVendorState {
  const ReturnToVendorLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReturnToVendorLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ReturnToVendorState.loading()';
}


}




/// @nodoc


class ReturnToVendorUnavailable implements ReturnToVendorState {
  const ReturnToVendorUnavailable(this.failure);
  

 final  Failure failure;

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReturnToVendorUnavailableCopyWith<ReturnToVendorUnavailable> get copyWith => _$ReturnToVendorUnavailableCopyWithImpl<ReturnToVendorUnavailable>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReturnToVendorUnavailable&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ReturnToVendorState.unavailable(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ReturnToVendorUnavailableCopyWith<$Res> implements $ReturnToVendorStateCopyWith<$Res> {
  factory $ReturnToVendorUnavailableCopyWith(ReturnToVendorUnavailable value, $Res Function(ReturnToVendorUnavailable) _then) = _$ReturnToVendorUnavailableCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$ReturnToVendorUnavailableCopyWithImpl<$Res>
    implements $ReturnToVendorUnavailableCopyWith<$Res> {
  _$ReturnToVendorUnavailableCopyWithImpl(this._self, this._then);

  final ReturnToVendorUnavailable _self;
  final $Res Function(ReturnToVendorUnavailable) _then;

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ReturnToVendorUnavailable(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of ReturnToVendorState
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


class ReturnToVendorReady implements ReturnToVendorState {
  const ReturnToVendorReady(this.returnables, {this.refusal});
  

 final  PurchaseOrderReturnables returnables;
 final  Failure? refusal;

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReturnToVendorReadyCopyWith<ReturnToVendorReady> get copyWith => _$ReturnToVendorReadyCopyWithImpl<ReturnToVendorReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReturnToVendorReady&&(identical(other.returnables, returnables) || other.returnables == returnables)&&(identical(other.refusal, refusal) || other.refusal == refusal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,returnables,refusal);
}

@override
String toString() {
    return 'ReturnToVendorState.ready(returnables: $returnables, refusal: $refusal)';
}


}

/// @nodoc
abstract mixin class $ReturnToVendorReadyCopyWith<$Res> implements $ReturnToVendorStateCopyWith<$Res> {
  factory $ReturnToVendorReadyCopyWith(ReturnToVendorReady value, $Res Function(ReturnToVendorReady) _then) = _$ReturnToVendorReadyCopyWithImpl;
@useResult
$Res call({
 PurchaseOrderReturnables returnables, Failure? refusal
});


$PurchaseOrderReturnablesCopyWith<$Res> get returnables;$FailureCopyWith<$Res>? get refusal;

}
/// @nodoc
class _$ReturnToVendorReadyCopyWithImpl<$Res>
    implements $ReturnToVendorReadyCopyWith<$Res> {
  _$ReturnToVendorReadyCopyWithImpl(this._self, this._then);

  final ReturnToVendorReady _self;
  final $Res Function(ReturnToVendorReady) _then;

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? returnables = null,Object? refusal = freezed,}) {
  return _then(ReturnToVendorReady(
null == returnables ? _self.returnables : returnables // ignore: cast_nullable_to_non_nullable
as PurchaseOrderReturnables,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PurchaseOrderReturnablesCopyWith<$Res> get returnables {
  
  return $PurchaseOrderReturnablesCopyWith<$Res>(_self.returnables, (value) {
    return _then(_self.copyWith(returnables: value));
  });
}/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get refusal {
    if (_self.refusal == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.refusal!, (value) {
    return _then(_self.copyWith(refusal: value));
  });
}
}

/// @nodoc


class ReturnToVendorSending implements ReturnToVendorState {
  const ReturnToVendorSending(this.returnables);
  

 final  PurchaseOrderReturnables returnables;

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReturnToVendorSendingCopyWith<ReturnToVendorSending> get copyWith => _$ReturnToVendorSendingCopyWithImpl<ReturnToVendorSending>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReturnToVendorSending&&(identical(other.returnables, returnables) || other.returnables == returnables));
}


@override
int get hashCode {
    return Object.hash(runtimeType,returnables);
}

@override
String toString() {
    return 'ReturnToVendorState.sending(returnables: $returnables)';
}


}

/// @nodoc
abstract mixin class $ReturnToVendorSendingCopyWith<$Res> implements $ReturnToVendorStateCopyWith<$Res> {
  factory $ReturnToVendorSendingCopyWith(ReturnToVendorSending value, $Res Function(ReturnToVendorSending) _then) = _$ReturnToVendorSendingCopyWithImpl;
@useResult
$Res call({
 PurchaseOrderReturnables returnables
});


$PurchaseOrderReturnablesCopyWith<$Res> get returnables;

}
/// @nodoc
class _$ReturnToVendorSendingCopyWithImpl<$Res>
    implements $ReturnToVendorSendingCopyWith<$Res> {
  _$ReturnToVendorSendingCopyWithImpl(this._self, this._then);

  final ReturnToVendorSending _self;
  final $Res Function(ReturnToVendorSending) _then;

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? returnables = null,}) {
  return _then(ReturnToVendorSending(
null == returnables ? _self.returnables : returnables // ignore: cast_nullable_to_non_nullable
as PurchaseOrderReturnables,
  ));
}

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PurchaseOrderReturnablesCopyWith<$Res> get returnables {
  
  return $PurchaseOrderReturnablesCopyWith<$Res>(_self.returnables, (value) {
    return _then(_self.copyWith(returnables: value));
  });
}
}

/// @nodoc


class ReturnToVendorReturned implements ReturnToVendorState {
  const ReturnToVendorReturned(this.returnables);
  

 final  PurchaseOrderReturnables returnables;

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReturnToVendorReturnedCopyWith<ReturnToVendorReturned> get copyWith => _$ReturnToVendorReturnedCopyWithImpl<ReturnToVendorReturned>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReturnToVendorReturned&&(identical(other.returnables, returnables) || other.returnables == returnables));
}


@override
int get hashCode {
    return Object.hash(runtimeType,returnables);
}

@override
String toString() {
    return 'ReturnToVendorState.returned(returnables: $returnables)';
}


}

/// @nodoc
abstract mixin class $ReturnToVendorReturnedCopyWith<$Res> implements $ReturnToVendorStateCopyWith<$Res> {
  factory $ReturnToVendorReturnedCopyWith(ReturnToVendorReturned value, $Res Function(ReturnToVendorReturned) _then) = _$ReturnToVendorReturnedCopyWithImpl;
@useResult
$Res call({
 PurchaseOrderReturnables returnables
});


$PurchaseOrderReturnablesCopyWith<$Res> get returnables;

}
/// @nodoc
class _$ReturnToVendorReturnedCopyWithImpl<$Res>
    implements $ReturnToVendorReturnedCopyWith<$Res> {
  _$ReturnToVendorReturnedCopyWithImpl(this._self, this._then);

  final ReturnToVendorReturned _self;
  final $Res Function(ReturnToVendorReturned) _then;

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? returnables = null,}) {
  return _then(ReturnToVendorReturned(
null == returnables ? _self.returnables : returnables // ignore: cast_nullable_to_non_nullable
as PurchaseOrderReturnables,
  ));
}

/// Create a copy of ReturnToVendorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PurchaseOrderReturnablesCopyWith<$Res> get returnables {
  
  return $PurchaseOrderReturnablesCopyWith<$Res>(_self.returnables, (value) {
    return _then(_self.copyWith(returnables: value));
  });
}
}

// dart format on
