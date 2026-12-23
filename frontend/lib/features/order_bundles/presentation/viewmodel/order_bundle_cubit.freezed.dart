// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_bundle_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrderBundleState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderBundleState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrderBundleState()';
}


}

/// @nodoc
class $OrderBundleStateCopyWith<$Res>  {
$OrderBundleStateCopyWith(OrderBundleState _, $Res Function(OrderBundleState) __);
}


/// Adds pattern-matching-related methods to [OrderBundleState].
extension OrderBundleStatePatterns on OrderBundleState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OrderBundleLoading value)?  loading,TResult Function( OrderBundleLoaded value)?  loaded,TResult Function( OrderBundleDeleted value)?  deleted,TResult Function( OrderBundleFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OrderBundleLoading() when loading != null:
return loading(_that);case OrderBundleLoaded() when loaded != null:
return loaded(_that);case OrderBundleDeleted() when deleted != null:
return deleted(_that);case OrderBundleFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OrderBundleLoading value)  loading,required TResult Function( OrderBundleLoaded value)  loaded,required TResult Function( OrderBundleDeleted value)  deleted,required TResult Function( OrderBundleFailure value)  failure,}){
final _that = this;
switch (_that) {
case OrderBundleLoading():
return loading(_that);case OrderBundleLoaded():
return loaded(_that);case OrderBundleDeleted():
return deleted(_that);case OrderBundleFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OrderBundleLoading value)?  loading,TResult? Function( OrderBundleLoaded value)?  loaded,TResult? Function( OrderBundleDeleted value)?  deleted,TResult? Function( OrderBundleFailure value)?  failure,}){
final _that = this;
switch (_that) {
case OrderBundleLoading() when loading != null:
return loading(_that);case OrderBundleLoaded() when loaded != null:
return loaded(_that);case OrderBundleDeleted() when deleted != null:
return deleted(_that);case OrderBundleFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( OrderBundle bundle,  bool busy,  bool outdated,  Failure? actionFailure,  Set<int> unfolded)?  loaded,TResult Function()?  deleted,TResult Function( Failure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OrderBundleLoading() when loading != null:
return loading();case OrderBundleLoaded() when loaded != null:
return loaded(_that.bundle,_that.busy,_that.outdated,_that.actionFailure,_that.unfolded);case OrderBundleDeleted() when deleted != null:
return deleted();case OrderBundleFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( OrderBundle bundle,  bool busy,  bool outdated,  Failure? actionFailure,  Set<int> unfolded)  loaded,required TResult Function()  deleted,required TResult Function( Failure failure)  failure,}) {final _that = this;
switch (_that) {
case OrderBundleLoading():
return loading();case OrderBundleLoaded():
return loaded(_that.bundle,_that.busy,_that.outdated,_that.actionFailure,_that.unfolded);case OrderBundleDeleted():
return deleted();case OrderBundleFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( OrderBundle bundle,  bool busy,  bool outdated,  Failure? actionFailure,  Set<int> unfolded)?  loaded,TResult? Function()?  deleted,TResult? Function( Failure failure)?  failure,}) {final _that = this;
switch (_that) {
case OrderBundleLoading() when loading != null:
return loading();case OrderBundleLoaded() when loaded != null:
return loaded(_that.bundle,_that.busy,_that.outdated,_that.actionFailure,_that.unfolded);case OrderBundleDeleted() when deleted != null:
return deleted();case OrderBundleFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class OrderBundleLoading implements OrderBundleState {
  const OrderBundleLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderBundleLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrderBundleState.loading()';
}


}




/// @nodoc


class OrderBundleLoaded implements OrderBundleState {
  const OrderBundleLoaded({required this.bundle, this.busy = false, this.outdated = false, this.actionFailure,  Set<int> unfolded = const <int>{}}): _unfolded = unfolded;
  

 final  OrderBundle bundle;
@JsonKey() final  bool busy;
/// The server may already hold something newer: a re-read is under way, or was refused.
@JsonKey() final  bool outdated;
 final  Failure? actionFailure;
/// The orders whose cards are open. They start folded, and stay open over a reload.
 final  Set<int> _unfolded;
/// The orders whose cards are open. They start folded, and stay open over a reload.
@JsonKey() Set<int> get unfolded {
  if (_unfolded is EqualUnmodifiableSetView) return _unfolded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_unfolded);
}


/// Create a copy of OrderBundleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderBundleLoadedCopyWith<OrderBundleLoaded> get copyWith => _$OrderBundleLoadedCopyWithImpl<OrderBundleLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderBundleLoaded&&(identical(other.bundle, bundle) || other.bundle == bundle)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.outdated, outdated) || other.outdated == outdated)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure)&&const DeepCollectionEquality().equals(other.unfolded, _unfolded));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bundle,busy,outdated,actionFailure,const DeepCollectionEquality().hash(_unfolded));
}

@override
String toString() {
    return 'OrderBundleState.loaded(bundle: $bundle, busy: $busy, outdated: $outdated, actionFailure: $actionFailure, unfolded: $unfolded)';
}


}

/// @nodoc
abstract mixin class $OrderBundleLoadedCopyWith<$Res> implements $OrderBundleStateCopyWith<$Res> {
  factory $OrderBundleLoadedCopyWith(OrderBundleLoaded value, $Res Function(OrderBundleLoaded) _then) = _$OrderBundleLoadedCopyWithImpl;
@useResult
$Res call({
 OrderBundle bundle, bool busy, bool outdated, Failure? actionFailure, Set<int> unfolded
});


$OrderBundleCopyWith<$Res> get bundle;$FailureCopyWith<$Res>? get actionFailure;

}
/// @nodoc
class _$OrderBundleLoadedCopyWithImpl<$Res>
    implements $OrderBundleLoadedCopyWith<$Res> {
  _$OrderBundleLoadedCopyWithImpl(this._self, this._then);

  final OrderBundleLoaded _self;
  final $Res Function(OrderBundleLoaded) _then;

/// Create a copy of OrderBundleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? bundle = null,Object? busy = null,Object? outdated = null,Object? actionFailure = freezed,Object? unfolded = null,}) {
  return _then(OrderBundleLoaded(
bundle: null == bundle ? _self.bundle : bundle // ignore: cast_nullable_to_non_nullable
as OrderBundle,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,outdated: null == outdated ? _self.outdated : outdated // ignore: cast_nullable_to_non_nullable
as bool,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as Failure?,unfolded: null == unfolded ? _self._unfolded : unfolded // ignore: cast_nullable_to_non_nullable
as Set<int>,
  ));
}

/// Create a copy of OrderBundleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderBundleCopyWith<$Res> get bundle {
  
  return $OrderBundleCopyWith<$Res>(_self.bundle, (value) {
    return _then(_self.copyWith(bundle: value));
  });
}/// Create a copy of OrderBundleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get actionFailure {
    if (_self.actionFailure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.actionFailure!, (value) {
    return _then(_self.copyWith(actionFailure: value));
  });
}
}

/// @nodoc


class OrderBundleDeleted implements OrderBundleState {
  const OrderBundleDeleted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderBundleDeleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OrderBundleState.deleted()';
}


}




/// @nodoc


class OrderBundleFailure implements OrderBundleState {
  const OrderBundleFailure(this.failure);
  

 final  Failure failure;

/// Create a copy of OrderBundleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderBundleFailureCopyWith<OrderBundleFailure> get copyWith => _$OrderBundleFailureCopyWithImpl<OrderBundleFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderBundleFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'OrderBundleState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $OrderBundleFailureCopyWith<$Res> implements $OrderBundleStateCopyWith<$Res> {
  factory $OrderBundleFailureCopyWith(OrderBundleFailure value, $Res Function(OrderBundleFailure) _then) = _$OrderBundleFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$OrderBundleFailureCopyWithImpl<$Res>
    implements $OrderBundleFailureCopyWith<$Res> {
  _$OrderBundleFailureCopyWithImpl(this._self, this._then);

  final OrderBundleFailure _self;
  final $Res Function(OrderBundleFailure) _then;

/// Create a copy of OrderBundleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(OrderBundleFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of OrderBundleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
