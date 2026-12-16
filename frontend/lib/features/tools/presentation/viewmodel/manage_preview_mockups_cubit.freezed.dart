// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'manage_preview_mockups_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ManagePreviewMockupsState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ManagePreviewMockupsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ManagePreviewMockupsState()';
}


}

/// @nodoc
class $ManagePreviewMockupsStateCopyWith<$Res>  {
$ManagePreviewMockupsStateCopyWith(ManagePreviewMockupsState _, $Res Function(ManagePreviewMockupsState) __);
}


/// Adds pattern-matching-related methods to [ManagePreviewMockupsState].
extension ManagePreviewMockupsStatePatterns on ManagePreviewMockupsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ManagePreviewMockupsLoading value)?  loading,TResult Function( ManagePreviewMockupsFailed value)?  failed,TResult Function( ManagePreviewMockupsReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ManagePreviewMockupsLoading() when loading != null:
return loading(_that);case ManagePreviewMockupsFailed() when failed != null:
return failed(_that);case ManagePreviewMockupsReady() when ready != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ManagePreviewMockupsLoading value)  loading,required TResult Function( ManagePreviewMockupsFailed value)  failed,required TResult Function( ManagePreviewMockupsReady value)  ready,}){
final _that = this;
switch (_that) {
case ManagePreviewMockupsLoading():
return loading(_that);case ManagePreviewMockupsFailed():
return failed(_that);case ManagePreviewMockupsReady():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ManagePreviewMockupsLoading value)?  loading,TResult? Function( ManagePreviewMockupsFailed value)?  failed,TResult? Function( ManagePreviewMockupsReady value)?  ready,}){
final _that = this;
switch (_that) {
case ManagePreviewMockupsLoading() when loading != null:
return loading(_that);case ManagePreviewMockupsFailed() when failed != null:
return failed(_that);case ManagePreviewMockupsReady() when ready != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Failure failure)?  failed,TResult Function( List<PreviewMockup> mockups)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ManagePreviewMockupsLoading() when loading != null:
return loading();case ManagePreviewMockupsFailed() when failed != null:
return failed(_that.failure);case ManagePreviewMockupsReady() when ready != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Failure failure)  failed,required TResult Function( List<PreviewMockup> mockups)  ready,}) {final _that = this;
switch (_that) {
case ManagePreviewMockupsLoading():
return loading();case ManagePreviewMockupsFailed():
return failed(_that.failure);case ManagePreviewMockupsReady():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Failure failure)?  failed,TResult? Function( List<PreviewMockup> mockups)?  ready,}) {final _that = this;
switch (_that) {
case ManagePreviewMockupsLoading() when loading != null:
return loading();case ManagePreviewMockupsFailed() when failed != null:
return failed(_that.failure);case ManagePreviewMockupsReady() when ready != null:
return ready(_that.mockups);case _:
  return null;

}
}

}

/// @nodoc


class ManagePreviewMockupsLoading implements ManagePreviewMockupsState {
  const ManagePreviewMockupsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ManagePreviewMockupsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ManagePreviewMockupsState.loading()';
}


}




/// @nodoc


class ManagePreviewMockupsFailed implements ManagePreviewMockupsState {
  const ManagePreviewMockupsFailed(this.failure);
  

 final  Failure failure;

/// Create a copy of ManagePreviewMockupsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManagePreviewMockupsFailedCopyWith<ManagePreviewMockupsFailed> get copyWith => _$ManagePreviewMockupsFailedCopyWithImpl<ManagePreviewMockupsFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ManagePreviewMockupsFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'ManagePreviewMockupsState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ManagePreviewMockupsFailedCopyWith<$Res> implements $ManagePreviewMockupsStateCopyWith<$Res> {
  factory $ManagePreviewMockupsFailedCopyWith(ManagePreviewMockupsFailed value, $Res Function(ManagePreviewMockupsFailed) _then) = _$ManagePreviewMockupsFailedCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$ManagePreviewMockupsFailedCopyWithImpl<$Res>
    implements $ManagePreviewMockupsFailedCopyWith<$Res> {
  _$ManagePreviewMockupsFailedCopyWithImpl(this._self, this._then);

  final ManagePreviewMockupsFailed _self;
  final $Res Function(ManagePreviewMockupsFailed) _then;

/// Create a copy of ManagePreviewMockupsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ManagePreviewMockupsFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of ManagePreviewMockupsState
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


class ManagePreviewMockupsReady implements ManagePreviewMockupsState {
  const ManagePreviewMockupsReady( List<PreviewMockup> mockups): _mockups = mockups;
  

 final  List<PreviewMockup> _mockups;
 List<PreviewMockup> get mockups {
  if (_mockups is EqualUnmodifiableListView) return _mockups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mockups);
}


/// Create a copy of ManagePreviewMockupsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManagePreviewMockupsReadyCopyWith<ManagePreviewMockupsReady> get copyWith => _$ManagePreviewMockupsReadyCopyWithImpl<ManagePreviewMockupsReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ManagePreviewMockupsReady&&const DeepCollectionEquality().equals(other.mockups, _mockups));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_mockups));
}

@override
String toString() {
    return 'ManagePreviewMockupsState.ready(mockups: $mockups)';
}


}

/// @nodoc
abstract mixin class $ManagePreviewMockupsReadyCopyWith<$Res> implements $ManagePreviewMockupsStateCopyWith<$Res> {
  factory $ManagePreviewMockupsReadyCopyWith(ManagePreviewMockupsReady value, $Res Function(ManagePreviewMockupsReady) _then) = _$ManagePreviewMockupsReadyCopyWithImpl;
@useResult
$Res call({
 List<PreviewMockup> mockups
});




}
/// @nodoc
class _$ManagePreviewMockupsReadyCopyWithImpl<$Res>
    implements $ManagePreviewMockupsReadyCopyWith<$Res> {
  _$ManagePreviewMockupsReadyCopyWithImpl(this._self, this._then);

  final ManagePreviewMockupsReady _self;
  final $Res Function(ManagePreviewMockupsReady) _then;

/// Create a copy of ManagePreviewMockupsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mockups = null,}) {
  return _then(ManagePreviewMockupsReady(
null == mockups ? _self._mockups : mockups // ignore: cast_nullable_to_non_nullable
as List<PreviewMockup>,
  ));
}


}

// dart format on
