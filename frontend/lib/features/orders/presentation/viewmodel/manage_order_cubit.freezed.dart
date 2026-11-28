// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'manage_order_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ManageOrderState {

 int get orderId; LineManagement get management;/// What each box holds now, keyed by its field key — `lines.12.quantity`.
 Map<String, String> get values;/// What the server said about a box, under the key it said it about.
 Map<String, String> get errors;/// A refusal that names no box on this screen — the whole form, or `lines`.
 String? get formError; bool get isWorking;/// The order as the server left it, once a save went through.
 Order? get saved;/// A failure that is not a refusal: no connection, no grant. Shown, not drawn under a box.
 Failure? get failure;
/// Create a copy of ManageOrderState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManageOrderStateCopyWith<ManageOrderState> get copyWith => _$ManageOrderStateCopyWithImpl<ManageOrderState>(this as ManageOrderState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ManageOrderState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManageOrderState&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.management, _this.management) || other.management == _this.management)&&const DeepCollectionEquality().equals(other.values, _this.values)&&const DeepCollectionEquality().equals(other.errors, _this.errors)&&(identical(other.formError, _this.formError) || other.formError == _this.formError)&&(identical(other.isWorking, _this.isWorking) || other.isWorking == _this.isWorking)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ManageOrderState;
  return Object.hash(runtimeType,_this.orderId,_this.management,const DeepCollectionEquality().hash(_this.values),const DeepCollectionEquality().hash(_this.errors),_this.formError,_this.isWorking,_this.saved,_this.failure);
}

@override
String toString() {
  final _this = this as ManageOrderState;
  return 'ManageOrderState(orderId: ${_this.orderId}, management: ${_this.management}, values: ${_this.values}, errors: ${_this.errors}, formError: ${_this.formError}, isWorking: ${_this.isWorking}, saved: ${_this.saved}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ManageOrderStateCopyWith<$Res>  {
  factory $ManageOrderStateCopyWith(ManageOrderState value, $Res Function(ManageOrderState) _then) = _$ManageOrderStateCopyWithImpl;
@useResult
$Res call({
 int orderId, LineManagement management, Map<String, String> values, Map<String, String> errors, String? formError, bool isWorking, Order? saved, Failure? failure
});


$LineManagementCopyWith<$Res> get management;$OrderCopyWith<$Res>? get saved;$FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$ManageOrderStateCopyWithImpl<$Res>
    implements $ManageOrderStateCopyWith<$Res> {
  _$ManageOrderStateCopyWithImpl(this._self, this._then);

  final ManageOrderState _self;
  final $Res Function(ManageOrderState) _then;

/// Create a copy of ManageOrderState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderId = null,Object? management = null,Object? values = null,Object? errors = null,Object? formError = freezed,Object? isWorking = null,Object? saved = freezed,Object? failure = freezed,}) {
  return _then(ManageOrderState(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,management: null == management ? _self.management : management // ignore: cast_nullable_to_non_nullable
as LineManagement,values: null == values ? _self.values : values // ignore: cast_nullable_to_non_nullable
as Map<String, String>,errors: null == errors ? _self.errors : errors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,formError: freezed == formError ? _self.formError : formError // ignore: cast_nullable_to_non_nullable
as String?,isWorking: null == isWorking ? _self.isWorking : isWorking // ignore: cast_nullable_to_non_nullable
as bool,saved: freezed == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as Order?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of ManageOrderState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LineManagementCopyWith<$Res> get management {
  
  return $LineManagementCopyWith<$Res>(_self.management, (value) {
    return _then(_self.copyWith(management: value));
  });
}/// Create a copy of ManageOrderState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderCopyWith<$Res>? get saved {
    if (_self.saved == null) {
    return null;
  }

  return $OrderCopyWith<$Res>(_self.saved!, (value) {
    return _then(_self.copyWith(saved: value));
  });
}/// Create a copy of ManageOrderState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [ManageOrderState].
extension ManageOrderStatePatterns on ManageOrderState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManageOrderState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManageOrderState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManageOrderState value)  $default,){
final _that = this;
switch (_that) {
case _ManageOrderState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManageOrderState value)?  $default,){
final _that = this;
switch (_that) {
case _ManageOrderState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int orderId,  LineManagement management,  Map<String, String> values,  Map<String, String> errors,  String? formError,  bool isWorking,  Order? saved,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManageOrderState() when $default != null:
return $default(_that.orderId,_that.management,_that.values,_that.errors,_that.formError,_that.isWorking,_that.saved,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int orderId,  LineManagement management,  Map<String, String> values,  Map<String, String> errors,  String? formError,  bool isWorking,  Order? saved,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _ManageOrderState():
return $default(_that.orderId,_that.management,_that.values,_that.errors,_that.formError,_that.isWorking,_that.saved,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int orderId,  LineManagement management,  Map<String, String> values,  Map<String, String> errors,  String? formError,  bool isWorking,  Order? saved,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ManageOrderState() when $default != null:
return $default(_that.orderId,_that.management,_that.values,_that.errors,_that.formError,_that.isWorking,_that.saved,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ManageOrderState implements ManageOrderState {
  const _ManageOrderState({required this.orderId, required this.management,  Map<String, String> values = const <String, String>{},  Map<String, String> errors = const <String, String>{}, this.formError, this.isWorking = false, this.saved, this.failure}): _values = values,_errors = errors;
  

@override final  int orderId;
@override final  LineManagement management;
/// What each box holds now, keyed by its field key — `lines.12.quantity`.
 final  Map<String, String> _values;
/// What each box holds now, keyed by its field key — `lines.12.quantity`.
@override@JsonKey() Map<String, String> get values {
  if (_values is EqualUnmodifiableMapView) return _values;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_values);
}

/// What the server said about a box, under the key it said it about.
 final  Map<String, String> _errors;
/// What the server said about a box, under the key it said it about.
@override@JsonKey() Map<String, String> get errors {
  if (_errors is EqualUnmodifiableMapView) return _errors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_errors);
}

/// A refusal that names no box on this screen — the whole form, or `lines`.
@override final  String? formError;
@override@JsonKey() final  bool isWorking;
/// The order as the server left it, once a save went through.
@override final  Order? saved;
/// A failure that is not a refusal: no connection, no grant. Shown, not drawn under a box.
@override final  Failure? failure;

/// Create a copy of ManageOrderState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManageOrderStateCopyWith<_ManageOrderState> get copyWith => __$ManageOrderStateCopyWithImpl<_ManageOrderState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManageOrderState&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.management, management) || other.management == management)&&const DeepCollectionEquality().equals(other.values, _values)&&const DeepCollectionEquality().equals(other.errors, _errors)&&(identical(other.formError, formError) || other.formError == formError)&&(identical(other.isWorking, isWorking) || other.isWorking == isWorking)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,orderId,management,const DeepCollectionEquality().hash(_values),const DeepCollectionEquality().hash(_errors),formError,isWorking,saved,failure);
}

@override
String toString() {
    return 'ManageOrderState(orderId: $orderId, management: $management, values: $values, errors: $errors, formError: $formError, isWorking: $isWorking, saved: $saved, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ManageOrderStateCopyWith<$Res> implements $ManageOrderStateCopyWith<$Res> {
  factory _$ManageOrderStateCopyWith(_ManageOrderState value, $Res Function(_ManageOrderState) _then) = __$ManageOrderStateCopyWithImpl;
@override @useResult
$Res call({
 int orderId, LineManagement management, Map<String, String> values, Map<String, String> errors, String? formError, bool isWorking, Order? saved, Failure? failure
});


@override $LineManagementCopyWith<$Res> get management;@override $OrderCopyWith<$Res>? get saved;@override $FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$ManageOrderStateCopyWithImpl<$Res>
    implements _$ManageOrderStateCopyWith<$Res> {
  __$ManageOrderStateCopyWithImpl(this._self, this._then);

  final _ManageOrderState _self;
  final $Res Function(_ManageOrderState) _then;

/// Create a copy of ManageOrderState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderId = null,Object? management = null,Object? values = null,Object? errors = null,Object? formError = freezed,Object? isWorking = null,Object? saved = freezed,Object? failure = freezed,}) {
  return _then(_ManageOrderState(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,management: null == management ? _self.management : management // ignore: cast_nullable_to_non_nullable
as LineManagement,values: null == values ? _self._values : values // ignore: cast_nullable_to_non_nullable
as Map<String, String>,errors: null == errors ? _self._errors : errors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,formError: freezed == formError ? _self.formError : formError // ignore: cast_nullable_to_non_nullable
as String?,isWorking: null == isWorking ? _self.isWorking : isWorking // ignore: cast_nullable_to_non_nullable
as bool,saved: freezed == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as Order?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of ManageOrderState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LineManagementCopyWith<$Res> get management {
  
  return $LineManagementCopyWith<$Res>(_self.management, (value) {
    return _then(_self.copyWith(management: value));
  });
}/// Create a copy of ManageOrderState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderCopyWith<$Res>? get saved {
    if (_self.saved == null) {
    return null;
  }

  return $OrderCopyWith<$Res>(_self.saved!, (value) {
    return _then(_self.copyWith(saved: value));
  });
}/// Create a copy of ManageOrderState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
