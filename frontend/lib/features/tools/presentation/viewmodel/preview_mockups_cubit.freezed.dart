// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'preview_mockups_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PreviewMockupsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewMockupsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PreviewMockupsState()';
}


}

/// @nodoc
class $PreviewMockupsStateCopyWith<$Res>  {
$PreviewMockupsStateCopyWith(PreviewMockupsState _, $Res Function(PreviewMockupsState) __);
}


/// Adds pattern-matching-related methods to [PreviewMockupsState].
extension PreviewMockupsStatePatterns on PreviewMockupsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PreviewMockupsLoading value)?  loading,TResult Function( PreviewMockupsFailed value)?  failed,TResult Function( PreviewMockupsEmpty value)?  empty,TResult Function( PreviewMockupsReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PreviewMockupsLoading() when loading != null:
return loading(_that);case PreviewMockupsFailed() when failed != null:
return failed(_that);case PreviewMockupsEmpty() when empty != null:
return empty(_that);case PreviewMockupsReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PreviewMockupsLoading value)  loading,required TResult Function( PreviewMockupsFailed value)  failed,required TResult Function( PreviewMockupsEmpty value)  empty,required TResult Function( PreviewMockupsReady value)  ready,}){
final _that = this;
switch (_that) {
case PreviewMockupsLoading():
return loading(_that);case PreviewMockupsFailed():
return failed(_that);case PreviewMockupsEmpty():
return empty(_that);case PreviewMockupsReady():
return ready(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PreviewMockupsLoading value)?  loading,TResult? Function( PreviewMockupsFailed value)?  failed,TResult? Function( PreviewMockupsEmpty value)?  empty,TResult? Function( PreviewMockupsReady value)?  ready,}){
final _that = this;
switch (_that) {
case PreviewMockupsLoading() when loading != null:
return loading(_that);case PreviewMockupsFailed() when failed != null:
return failed(_that);case PreviewMockupsEmpty() when empty != null:
return empty(_that);case PreviewMockupsReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Failure failure)?  failed,TResult Function()?  empty,TResult Function( List<PreviewMockup> mockups)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PreviewMockupsLoading() when loading != null:
return loading();case PreviewMockupsFailed() when failed != null:
return failed(_that.failure);case PreviewMockupsEmpty() when empty != null:
return empty();case PreviewMockupsReady() when ready != null:
return ready(_that.mockups);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Failure failure)  failed,required TResult Function()  empty,required TResult Function( List<PreviewMockup> mockups)  ready,}) {final _that = this;
switch (_that) {
case PreviewMockupsLoading():
return loading();case PreviewMockupsFailed():
return failed(_that.failure);case PreviewMockupsEmpty():
return empty();case PreviewMockupsReady():
return ready(_that.mockups);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Failure failure)?  failed,TResult? Function()?  empty,TResult? Function( List<PreviewMockup> mockups)?  ready,}) {final _that = this;
switch (_that) {
case PreviewMockupsLoading() when loading != null:
return loading();case PreviewMockupsFailed() when failed != null:
return failed(_that.failure);case PreviewMockupsEmpty() when empty != null:
return empty();case PreviewMockupsReady() when ready != null:
return ready(_that.mockups);case _:
  return null;

}
}

}

/// @nodoc


class PreviewMockupsLoading implements PreviewMockupsState {
  const PreviewMockupsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewMockupsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PreviewMockupsState.loading()';
}


}




/// @nodoc


class PreviewMockupsFailed implements PreviewMockupsState {
  const PreviewMockupsFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of PreviewMockupsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreviewMockupsFailedCopyWith<PreviewMockupsFailed> get copyWith => _$PreviewMockupsFailedCopyWithImpl<PreviewMockupsFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewMockupsFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'PreviewMockupsState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $PreviewMockupsFailedCopyWith<$Res> implements $PreviewMockupsStateCopyWith<$Res> {
  factory $PreviewMockupsFailedCopyWith(PreviewMockupsFailed value, $Res Function(PreviewMockupsFailed) _then) = _$PreviewMockupsFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$PreviewMockupsFailedCopyWithImpl<$Res>
    implements $PreviewMockupsFailedCopyWith<$Res> {
  _$PreviewMockupsFailedCopyWithImpl(this._self, this._then);

  final PreviewMockupsFailed _self;
  final $Res Function(PreviewMockupsFailed) _then;

/// Create a copy of PreviewMockupsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(PreviewMockupsFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of PreviewMockupsState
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


class PreviewMockupsEmpty implements PreviewMockupsState {
  const PreviewMockupsEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewMockupsEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PreviewMockupsState.empty()';
}


}




/// @nodoc


class PreviewMockupsReady implements PreviewMockupsState {
  const PreviewMockupsReady( List<PreviewMockup> mockups): _mockups = mockups;
  

 final  List<PreviewMockup> _mockups;
 List<PreviewMockup> get mockups {
  if (_mockups is EqualUnmodifiableListView) return _mockups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mockups);
}


/// Create a copy of PreviewMockupsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreviewMockupsReadyCopyWith<PreviewMockupsReady> get copyWith => _$PreviewMockupsReadyCopyWithImpl<PreviewMockupsReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewMockupsReady&&const DeepCollectionEquality().equals(other.mockups, _mockups));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_mockups));
}

@override
String toString() {
    return 'PreviewMockupsState.ready(mockups: $mockups)';
}


}

/// @nodoc
abstract mixin class $PreviewMockupsReadyCopyWith<$Res> implements $PreviewMockupsStateCopyWith<$Res> {
  factory $PreviewMockupsReadyCopyWith(PreviewMockupsReady value, $Res Function(PreviewMockupsReady) _then) = _$PreviewMockupsReadyCopyWithImpl;
@useResult
$Res call({
 List<PreviewMockup> mockups
});




}
/// @nodoc
class _$PreviewMockupsReadyCopyWithImpl<$Res>
    implements $PreviewMockupsReadyCopyWith<$Res> {
  _$PreviewMockupsReadyCopyWithImpl(this._self, this._then);

  final PreviewMockupsReady _self;
  final $Res Function(PreviewMockupsReady) _then;

/// Create a copy of PreviewMockupsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mockups = null,}) {
  return _then(PreviewMockupsReady(
null == mockups ? _self._mockups : mockups // ignore: cast_nullable_to_non_nullable
as List<PreviewMockup>,
  ));
}


}

// dart format on
