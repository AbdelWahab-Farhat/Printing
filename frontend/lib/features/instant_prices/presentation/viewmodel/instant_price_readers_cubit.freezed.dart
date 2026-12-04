// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'instant_price_readers_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InstantPriceReadersState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceReadersState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InstantPriceReadersState()';
}


}

/// @nodoc
class $InstantPriceReadersStateCopyWith<$Res>  {
$InstantPriceReadersStateCopyWith(InstantPriceReadersState _, $Res Function(InstantPriceReadersState) __);
}


/// Adds pattern-matching-related methods to [InstantPriceReadersState].
extension InstantPriceReadersStatePatterns on InstantPriceReadersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InstantPriceReadersLoading value)?  loading,TResult Function( InstantPriceReadersLoaded value)?  loaded,TResult Function( InstantPriceReadersFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InstantPriceReadersLoading() when loading != null:
return loading(_that);case InstantPriceReadersLoaded() when loaded != null:
return loaded(_that);case InstantPriceReadersFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InstantPriceReadersLoading value)  loading,required TResult Function( InstantPriceReadersLoaded value)  loaded,required TResult Function( InstantPriceReadersFailure value)  failure,}){
final _that = this;
switch (_that) {
case InstantPriceReadersLoading():
return loading(_that);case InstantPriceReadersLoaded():
return loaded(_that);case InstantPriceReadersFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InstantPriceReadersLoading value)?  loading,TResult? Function( InstantPriceReadersLoaded value)?  loaded,TResult? Function( InstantPriceReadersFailure value)?  failure,}){
final _that = this;
switch (_that) {
case InstantPriceReadersLoading() when loading != null:
return loading(_that);case InstantPriceReadersLoaded() when loaded != null:
return loaded(_that);case InstantPriceReadersFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( InstantPriceReadership readership)?  loaded,TResult Function( Failure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InstantPriceReadersLoading() when loading != null:
return loading();case InstantPriceReadersLoaded() when loaded != null:
return loaded(_that.readership);case InstantPriceReadersFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( InstantPriceReadership readership)  loaded,required TResult Function( Failure failure)  failure,}) {final _that = this;
switch (_that) {
case InstantPriceReadersLoading():
return loading();case InstantPriceReadersLoaded():
return loaded(_that.readership);case InstantPriceReadersFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( InstantPriceReadership readership)?  loaded,TResult? Function( Failure failure)?  failure,}) {final _that = this;
switch (_that) {
case InstantPriceReadersLoading() when loading != null:
return loading();case InstantPriceReadersLoaded() when loaded != null:
return loaded(_that.readership);case InstantPriceReadersFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class InstantPriceReadersLoading implements InstantPriceReadersState {
  const InstantPriceReadersLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceReadersLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InstantPriceReadersState.loading()';
}


}




/// @nodoc


class InstantPriceReadersLoaded implements InstantPriceReadersState {
  const InstantPriceReadersLoaded(this.readership);
  

 final  InstantPriceReadership readership;

/// Create a copy of InstantPriceReadersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPriceReadersLoadedCopyWith<InstantPriceReadersLoaded> get copyWith => _$InstantPriceReadersLoadedCopyWithImpl<InstantPriceReadersLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceReadersLoaded&&(identical(other.readership, readership) || other.readership == readership));
}


@override
int get hashCode {
    return Object.hash(runtimeType,readership);
}

@override
String toString() {
    return 'InstantPriceReadersState.loaded(readership: $readership)';
}


}

/// @nodoc
abstract mixin class $InstantPriceReadersLoadedCopyWith<$Res> implements $InstantPriceReadersStateCopyWith<$Res> {
  factory $InstantPriceReadersLoadedCopyWith(InstantPriceReadersLoaded value, $Res Function(InstantPriceReadersLoaded) _then) = _$InstantPriceReadersLoadedCopyWithImpl;
@useResult
$Res call({
 InstantPriceReadership readership
});


$InstantPriceReadershipCopyWith<$Res> get readership;

}
/// @nodoc
class _$InstantPriceReadersLoadedCopyWithImpl<$Res>
    implements $InstantPriceReadersLoadedCopyWith<$Res> {
  _$InstantPriceReadersLoadedCopyWithImpl(this._self, this._then);

  final InstantPriceReadersLoaded _self;
  final $Res Function(InstantPriceReadersLoaded) _then;

/// Create a copy of InstantPriceReadersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? readership = null,}) {
  return _then(InstantPriceReadersLoaded(
null == readership ? _self.readership : readership // ignore: cast_nullable_to_non_nullable
as InstantPriceReadership,
  ));
}

/// Create a copy of InstantPriceReadersState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InstantPriceReadershipCopyWith<$Res> get readership {
  
  return $InstantPriceReadershipCopyWith<$Res>(_self.readership, (value) {
    return _then(_self.copyWith(readership: value));
  });
}
}

/// @nodoc


class InstantPriceReadersFailure implements InstantPriceReadersState {
  const InstantPriceReadersFailure(this.failure);
  

 final  Failure failure;

/// Create a copy of InstantPriceReadersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InstantPriceReadersFailureCopyWith<InstantPriceReadersFailure> get copyWith => _$InstantPriceReadersFailureCopyWithImpl<InstantPriceReadersFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InstantPriceReadersFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'InstantPriceReadersState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $InstantPriceReadersFailureCopyWith<$Res> implements $InstantPriceReadersStateCopyWith<$Res> {
  factory $InstantPriceReadersFailureCopyWith(InstantPriceReadersFailure value, $Res Function(InstantPriceReadersFailure) _then) = _$InstantPriceReadersFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$InstantPriceReadersFailureCopyWithImpl<$Res>
    implements $InstantPriceReadersFailureCopyWith<$Res> {
  _$InstantPriceReadersFailureCopyWithImpl(this._self, this._then);

  final InstantPriceReadersFailure _self;
  final $Res Function(InstantPriceReadersFailure) _then;

/// Create a copy of InstantPriceReadersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(InstantPriceReadersFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of InstantPriceReadersState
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
