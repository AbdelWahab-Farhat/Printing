// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'save_preview_mockup_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SavePreviewMockupState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavePreviewMockupState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SavePreviewMockupState()';
}


}

/// @nodoc
class $SavePreviewMockupStateCopyWith<$Res>  {
$SavePreviewMockupStateCopyWith(SavePreviewMockupState _, $Res Function(SavePreviewMockupState) __);
}


/// Adds pattern-matching-related methods to [SavePreviewMockupState].
extension SavePreviewMockupStatePatterns on SavePreviewMockupState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SavePreviewMockupInitial value)?  initial,TResult Function( SavePreviewMockupSubmitting value)?  submitting,TResult Function( SavePreviewMockupSuccess value)?  success,TResult Function( SavePreviewMockupImageFailed value)?  imageFailed,TResult Function( SavePreviewMockupDeleted value)?  deleted,TResult Function( SavePreviewMockupFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SavePreviewMockupInitial() when initial != null:
return initial(_that);case SavePreviewMockupSubmitting() when submitting != null:
return submitting(_that);case SavePreviewMockupSuccess() when success != null:
return success(_that);case SavePreviewMockupImageFailed() when imageFailed != null:
return imageFailed(_that);case SavePreviewMockupDeleted() when deleted != null:
return deleted(_that);case SavePreviewMockupFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SavePreviewMockupInitial value)  initial,required TResult Function( SavePreviewMockupSubmitting value)  submitting,required TResult Function( SavePreviewMockupSuccess value)  success,required TResult Function( SavePreviewMockupImageFailed value)  imageFailed,required TResult Function( SavePreviewMockupDeleted value)  deleted,required TResult Function( SavePreviewMockupFailure value)  failure,}){
final _that = this;
switch (_that) {
case SavePreviewMockupInitial():
return initial(_that);case SavePreviewMockupSubmitting():
return submitting(_that);case SavePreviewMockupSuccess():
return success(_that);case SavePreviewMockupImageFailed():
return imageFailed(_that);case SavePreviewMockupDeleted():
return deleted(_that);case SavePreviewMockupFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SavePreviewMockupInitial value)?  initial,TResult? Function( SavePreviewMockupSubmitting value)?  submitting,TResult? Function( SavePreviewMockupSuccess value)?  success,TResult? Function( SavePreviewMockupImageFailed value)?  imageFailed,TResult? Function( SavePreviewMockupDeleted value)?  deleted,TResult? Function( SavePreviewMockupFailure value)?  failure,}){
final _that = this;
switch (_that) {
case SavePreviewMockupInitial() when initial != null:
return initial(_that);case SavePreviewMockupSubmitting() when submitting != null:
return submitting(_that);case SavePreviewMockupSuccess() when success != null:
return success(_that);case SavePreviewMockupImageFailed() when imageFailed != null:
return imageFailed(_that);case SavePreviewMockupDeleted() when deleted != null:
return deleted(_that);case SavePreviewMockupFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  submitting,TResult Function( PreviewMockup mockup)?  success,TResult Function( PreviewMockup mockup,  Failure failure)?  imageFailed,TResult Function()?  deleted,TResult Function( Failure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SavePreviewMockupInitial() when initial != null:
return initial();case SavePreviewMockupSubmitting() when submitting != null:
return submitting();case SavePreviewMockupSuccess() when success != null:
return success(_that.mockup);case SavePreviewMockupImageFailed() when imageFailed != null:
return imageFailed(_that.mockup,_that.failure);case SavePreviewMockupDeleted() when deleted != null:
return deleted();case SavePreviewMockupFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  submitting,required TResult Function( PreviewMockup mockup)  success,required TResult Function( PreviewMockup mockup,  Failure failure)  imageFailed,required TResult Function()  deleted,required TResult Function( Failure failure)  failure,}) {final _that = this;
switch (_that) {
case SavePreviewMockupInitial():
return initial();case SavePreviewMockupSubmitting():
return submitting();case SavePreviewMockupSuccess():
return success(_that.mockup);case SavePreviewMockupImageFailed():
return imageFailed(_that.mockup,_that.failure);case SavePreviewMockupDeleted():
return deleted();case SavePreviewMockupFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  submitting,TResult? Function( PreviewMockup mockup)?  success,TResult? Function( PreviewMockup mockup,  Failure failure)?  imageFailed,TResult? Function()?  deleted,TResult? Function( Failure failure)?  failure,}) {final _that = this;
switch (_that) {
case SavePreviewMockupInitial() when initial != null:
return initial();case SavePreviewMockupSubmitting() when submitting != null:
return submitting();case SavePreviewMockupSuccess() when success != null:
return success(_that.mockup);case SavePreviewMockupImageFailed() when imageFailed != null:
return imageFailed(_that.mockup,_that.failure);case SavePreviewMockupDeleted() when deleted != null:
return deleted();case SavePreviewMockupFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class SavePreviewMockupInitial implements SavePreviewMockupState {
  const SavePreviewMockupInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavePreviewMockupInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SavePreviewMockupState.initial()';
}


}




/// @nodoc


class SavePreviewMockupSubmitting implements SavePreviewMockupState {
  const SavePreviewMockupSubmitting();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavePreviewMockupSubmitting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SavePreviewMockupState.submitting()';
}


}




/// @nodoc


class SavePreviewMockupSuccess implements SavePreviewMockupState {
  const SavePreviewMockupSuccess(this.mockup);
  

 final  PreviewMockup mockup;

/// Create a copy of SavePreviewMockupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavePreviewMockupSuccessCopyWith<SavePreviewMockupSuccess> get copyWith => _$SavePreviewMockupSuccessCopyWithImpl<SavePreviewMockupSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavePreviewMockupSuccess&&(identical(other.mockup, mockup) || other.mockup == mockup));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mockup);
}

@override
String toString() {
    return 'SavePreviewMockupState.success(mockup: $mockup)';
}


}

/// @nodoc
abstract mixin class $SavePreviewMockupSuccessCopyWith<$Res> implements $SavePreviewMockupStateCopyWith<$Res> {
  factory $SavePreviewMockupSuccessCopyWith(SavePreviewMockupSuccess value, $Res Function(SavePreviewMockupSuccess) _then) = _$SavePreviewMockupSuccessCopyWithImpl;
@useResult
$Res call({
 PreviewMockup mockup
});


$PreviewMockupCopyWith<$Res> get mockup;

}
/// @nodoc
class _$SavePreviewMockupSuccessCopyWithImpl<$Res>
    implements $SavePreviewMockupSuccessCopyWith<$Res> {
  _$SavePreviewMockupSuccessCopyWithImpl(this._self, this._then);

  final SavePreviewMockupSuccess _self;
  final $Res Function(SavePreviewMockupSuccess) _then;

/// Create a copy of SavePreviewMockupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mockup = null,}) {
  return _then(SavePreviewMockupSuccess(
null == mockup ? _self.mockup : mockup // ignore: cast_nullable_to_non_nullable
as PreviewMockup,
  ));
}

/// Create a copy of SavePreviewMockupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PreviewMockupCopyWith<$Res> get mockup {
  
  return $PreviewMockupCopyWith<$Res>(_self.mockup, (value) {
    return _then(_self.copyWith(mockup: value));
  });
}
}

/// @nodoc


class SavePreviewMockupImageFailed implements SavePreviewMockupState {
  const SavePreviewMockupImageFailed(this.mockup, this.failure);
  

 final  PreviewMockup mockup;
 final  Failure failure;

/// Create a copy of SavePreviewMockupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavePreviewMockupImageFailedCopyWith<SavePreviewMockupImageFailed> get copyWith => _$SavePreviewMockupImageFailedCopyWithImpl<SavePreviewMockupImageFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavePreviewMockupImageFailed&&(identical(other.mockup, mockup) || other.mockup == mockup)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,mockup,failure);
}

@override
String toString() {
    return 'SavePreviewMockupState.imageFailed(mockup: $mockup, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SavePreviewMockupImageFailedCopyWith<$Res> implements $SavePreviewMockupStateCopyWith<$Res> {
  factory $SavePreviewMockupImageFailedCopyWith(SavePreviewMockupImageFailed value, $Res Function(SavePreviewMockupImageFailed) _then) = _$SavePreviewMockupImageFailedCopyWithImpl;
@useResult
$Res call({
 PreviewMockup mockup, Failure failure
});


$PreviewMockupCopyWith<$Res> get mockup;$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$SavePreviewMockupImageFailedCopyWithImpl<$Res>
    implements $SavePreviewMockupImageFailedCopyWith<$Res> {
  _$SavePreviewMockupImageFailedCopyWithImpl(this._self, this._then);

  final SavePreviewMockupImageFailed _self;
  final $Res Function(SavePreviewMockupImageFailed) _then;

/// Create a copy of SavePreviewMockupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? mockup = null,Object? failure = null,}) {
  return _then(SavePreviewMockupImageFailed(
null == mockup ? _self.mockup : mockup // ignore: cast_nullable_to_non_nullable
as PreviewMockup,null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of SavePreviewMockupState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PreviewMockupCopyWith<$Res> get mockup {
  
  return $PreviewMockupCopyWith<$Res>(_self.mockup, (value) {
    return _then(_self.copyWith(mockup: value));
  });
}/// Create a copy of SavePreviewMockupState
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


class SavePreviewMockupDeleted implements SavePreviewMockupState {
  const SavePreviewMockupDeleted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavePreviewMockupDeleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SavePreviewMockupState.deleted()';
}


}




/// @nodoc


class SavePreviewMockupFailure implements SavePreviewMockupState {
  const SavePreviewMockupFailure(this.failure);
  

 final  Failure failure;

/// Create a copy of SavePreviewMockupState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavePreviewMockupFailureCopyWith<SavePreviewMockupFailure> get copyWith => _$SavePreviewMockupFailureCopyWithImpl<SavePreviewMockupFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavePreviewMockupFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'SavePreviewMockupState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $SavePreviewMockupFailureCopyWith<$Res> implements $SavePreviewMockupStateCopyWith<$Res> {
  factory $SavePreviewMockupFailureCopyWith(SavePreviewMockupFailure value, $Res Function(SavePreviewMockupFailure) _then) = _$SavePreviewMockupFailureCopyWithImpl;
@useResult
$Res call({
 Failure failure
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$SavePreviewMockupFailureCopyWithImpl<$Res>
    implements $SavePreviewMockupFailureCopyWith<$Res> {
  _$SavePreviewMockupFailureCopyWithImpl(this._self, this._then);

  final SavePreviewMockupFailure _self;
  final $Res Function(SavePreviewMockupFailure) _then;

/// Create a copy of SavePreviewMockupState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(SavePreviewMockupFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of SavePreviewMockupState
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
