// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'instant_prices_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InstantPricesState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPricesState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InstantPricesState()';
}


}

/// @nodoc
class $InstantPricesStateCopyWith<$Res>  {
$InstantPricesStateCopyWith(InstantPricesState _, $Res Function(InstantPricesState) __);
}


/// Adds pattern-matching-related methods to [InstantPricesState].
extension InstantPricesStatePatterns on InstantPricesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InstantPricesLoading value)?  loading,TResult Function( InstantPricesLoaded value)?  loaded,TResult Function( InstantPricesFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InstantPricesLoading() when loading != null:
return loading(_that);case InstantPricesLoaded() when loaded != null:
return loaded(_that);case InstantPricesFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InstantPricesLoading value)  loading,required TResult Function( InstantPricesLoaded value)  loaded,required TResult Function( InstantPricesFailure value)  failure,}){
final _that = this;
switch (_that) {
case InstantPricesLoading():
return loading(_that);case InstantPricesLoaded():
return loaded(_that);case InstantPricesFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InstantPricesLoading value)?  loading,TResult? Function( InstantPricesLoaded value)?  loaded,TResult? Function( InstantPricesFailure value)?  failure,}){
final _that = this;
switch (_that) {
case InstantPricesLoading() when loading != null:
return loading(_that);case InstantPricesLoaded() when loaded != null:
return loaded(_that);case InstantPricesFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( InstantPriceBoard board,  bool isStale,  bool isRefreshing,  Set<int> acknowledging)?  loaded,TResult Function( Failure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InstantPricesLoading() when loading != null:
return loading();case InstantPricesLoaded() when loaded != null:
return loaded(_that.board,_that.isStale,_that.isRefreshing,_that.acknowledging);case InstantPricesFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( InstantPriceBoard board,  bool isStale,  bool isRefreshing,  Set<int> acknowledging)  loaded,required TResult Function( Failure failure)  failure,}) {final _that = this;
switch (_that) {
case InstantPricesLoading():
return loading();case InstantPricesLoaded():
return loaded(_that.board,_that.isStale,_that.isRefreshing,_that.acknowledging);case InstantPricesFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( InstantPriceBoard board,  bool isStale,  bool isRefreshing,  Set<int> acknowledging)?  loaded,TResult? Function( Failure failure)?  failure,}) {final _that = this;
switch (_that) {
case InstantPricesLoading() when loading != null:
return loading();case InstantPricesLoaded() when loaded != null:
return loaded(_that.board,_that.isStale,_that.isRefreshing,_that.acknowledging);case InstantPricesFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class InstantPricesLoading implements InstantPricesState {
  const InstantPricesLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPricesLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InstantPricesState.loading()';
}


}




/// @nodoc


class InstantPricesLoaded implements InstantPricesState {
  const InstantPricesLoaded({required this.board, this.isStale = false, this.isRefreshing = false,  Set<int> acknowledging = const <int>{}}): _acknowledging = acknowledging;
  

 final  InstantPriceBoard board;
/// The server could not confirm these prices: they are the last ones known, shown with
/// «الأسعار قد لا تكون محدثة», and an instant order cannot be created until they are
/// confirmed again (spec §8).
@JsonKey() final  bool isStale;
/// Reading again over prices already on screen.
@JsonKey() final  bool isRefreshing;
/// Products whose «تم الاطلاع» is on its way to the server.
 final  Set<int> _acknowledging;
/// Products whose «تم الاطلاع» is on its way to the server.
@JsonKey() Set<int> get acknowledging {
  if (_acknowledging is EqualUnmodifiableSetView) return _acknowledging;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_acknowledging);
}


/// Create a copy of InstantPricesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPricesLoadedCopyWith<InstantPricesLoaded> get copyWith => _$InstantPricesLoadedCopyWithImpl<InstantPricesLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPricesLoaded&&(identical(other.board, board) || other.board == board)&&(identical(other.isStale, isStale) || other.isStale == isStale)&&(identical(other.isRefreshing, isRefreshing) || other.isRefreshing == isRefreshing)&&const DeepCollectionEquality().equals(other.acknowledging, _acknowledging));
}


@override
int get hashCode {
    return Object.hash(runtimeType,board,isStale,isRefreshing,const DeepCollectionEquality().hash(_acknowledging));
}

@override
String toString() {
    return 'InstantPricesState.loaded(board: $board, isStale: $isStale, isRefreshing: $isRefreshing, acknowledging: $acknowledging)';
}


}

/// @nodoc
abstract mixin class $InstantPricesLoadedCopyWith<$Res> implements $InstantPricesStateCopyWith<$Res> {
  factory $InstantPricesLoadedCopyWith(InstantPricesLoaded value, $Res Function(InstantPricesLoaded) _then) = _$InstantPricesLoadedCopyWithImpl;
@useResult
$Res call({
 InstantPriceBoard board, bool isStale, bool isRefreshing, Set<int> acknowledging
});


$InstantPriceBoardCopyWith<$Res> get board;

}
/// @nodoc
class _$InstantPricesLoadedCopyWithImpl<$Res>
    implements $InstantPricesLoadedCopyWith<$Res> {
  _$InstantPricesLoadedCopyWithImpl(this._self, this._then);

  final InstantPricesLoaded _self;
  final $Res Function(InstantPricesLoaded) _then;

/// Create a copy of InstantPricesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? board = null,Object? isStale = null,Object? isRefreshing = null,Object? acknowledging = null,}) {
  return _then(InstantPricesLoaded(
board: null == board ? _self.board : board // ignore: cast_nullable_to_non_nullable
as InstantPriceBoard,isStale: null == isStale ? _self.isStale : isStale // ignore: cast_nullable_to_non_nullable
as bool,isRefreshing: null == isRefreshing ? _self.isRefreshing : isRefreshing // ignore: cast_nullable_to_non_nullable
as bool,acknowledging: null == acknowledging ? _self._acknowledging : acknowledging // ignore: cast_nullable_to_non_nullable
as Set<int>,
  ));
}

/// Create a copy of InstantPricesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InstantPriceBoardCopyWith<$Res> get board {
  
  return $InstantPriceBoardCopyWith<$Res>(_self.board, (value) {
    return _then(_self.copyWith(board: value));
  });
}
}

/// @nodoc


class InstantPricesFailure implements InstantPricesState {
  const InstantPricesFailure(this.failure);
  

 final  Failure failure;

/// Create a copy of InstantPricesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPricesFailureCopyWith<InstantPricesFailure> get copyWith => _$InstantPricesFailureCopyWithImpl<InstantPricesFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPricesFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'InstantPricesState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $InstantPricesFailureCopyWith<$Res> implements $InstantPricesStateCopyWith<$Res> {
  factory $InstantPricesFailureCopyWith(InstantPricesFailure value, $Res Function(InstantPricesFailure) _then) = _$InstantPricesFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$InstantPricesFailureCopyWithImpl<$Res>
    implements $InstantPricesFailureCopyWith<$Res> {
  _$InstantPricesFailureCopyWithImpl(this._self, this._then);

  final InstantPricesFailure _self;
  final $Res Function(InstantPricesFailure) _then;

/// Create a copy of InstantPricesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(InstantPricesFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of InstantPricesState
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
