// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'new_preview_mockup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NewPreviewMockup {

 String? get name; double? get width; double? get height; double? get marginTop; double? get marginBottom; double? get marginStart; double? get marginEnd; double? get faceLeft; double? get faceTop; double? get faceRight; double? get faceBottom; bool? get isActive;
/// Create a copy of NewPreviewMockup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewPreviewMockupCopyWith<NewPreviewMockup> get copyWith => _$NewPreviewMockupCopyWithImpl<NewPreviewMockup>(this as NewPreviewMockup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NewPreviewMockup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewPreviewMockup&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.marginTop, _this.marginTop) || other.marginTop == _this.marginTop)&&(identical(other.marginBottom, _this.marginBottom) || other.marginBottom == _this.marginBottom)&&(identical(other.marginStart, _this.marginStart) || other.marginStart == _this.marginStart)&&(identical(other.marginEnd, _this.marginEnd) || other.marginEnd == _this.marginEnd)&&(identical(other.faceLeft, _this.faceLeft) || other.faceLeft == _this.faceLeft)&&(identical(other.faceTop, _this.faceTop) || other.faceTop == _this.faceTop)&&(identical(other.faceRight, _this.faceRight) || other.faceRight == _this.faceRight)&&(identical(other.faceBottom, _this.faceBottom) || other.faceBottom == _this.faceBottom)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}


@override
int get hashCode {
  final _this = this as NewPreviewMockup;
  return Object.hash(runtimeType,_this.name,_this.width,_this.height,_this.marginTop,_this.marginBottom,_this.marginStart,_this.marginEnd,_this.faceLeft,_this.faceTop,_this.faceRight,_this.faceBottom,_this.isActive);
}

@override
String toString() {
  final _this = this as NewPreviewMockup;
  return 'NewPreviewMockup(name: ${_this.name}, width: ${_this.width}, height: ${_this.height}, marginTop: ${_this.marginTop}, marginBottom: ${_this.marginBottom}, marginStart: ${_this.marginStart}, marginEnd: ${_this.marginEnd}, faceLeft: ${_this.faceLeft}, faceTop: ${_this.faceTop}, faceRight: ${_this.faceRight}, faceBottom: ${_this.faceBottom}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $NewPreviewMockupCopyWith<$Res>  {
  factory $NewPreviewMockupCopyWith(NewPreviewMockup value, $Res Function(NewPreviewMockup) _then) = _$NewPreviewMockupCopyWithImpl;
@useResult
$Res call({
 String? name, double? width, double? height, double? marginTop, double? marginBottom, double? marginStart, double? marginEnd, double? faceLeft, double? faceTop, double? faceRight, double? faceBottom, bool? isActive
});




}
/// @nodoc
class _$NewPreviewMockupCopyWithImpl<$Res>
    implements $NewPreviewMockupCopyWith<$Res> {
  _$NewPreviewMockupCopyWithImpl(this._self, this._then);

  final NewPreviewMockup _self;
  final $Res Function(NewPreviewMockup) _then;

/// Create a copy of NewPreviewMockup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,Object? width = freezed,Object? height = freezed,Object? marginTop = freezed,Object? marginBottom = freezed,Object? marginStart = freezed,Object? marginEnd = freezed,Object? faceLeft = freezed,Object? faceTop = freezed,Object? faceRight = freezed,Object? faceBottom = freezed,Object? isActive = freezed,}) {
  return _then(NewPreviewMockup(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,marginTop: freezed == marginTop ? _self.marginTop : marginTop // ignore: cast_nullable_to_non_nullable
as double?,marginBottom: freezed == marginBottom ? _self.marginBottom : marginBottom // ignore: cast_nullable_to_non_nullable
as double?,marginStart: freezed == marginStart ? _self.marginStart : marginStart // ignore: cast_nullable_to_non_nullable
as double?,marginEnd: freezed == marginEnd ? _self.marginEnd : marginEnd // ignore: cast_nullable_to_non_nullable
as double?,faceLeft: freezed == faceLeft ? _self.faceLeft : faceLeft // ignore: cast_nullable_to_non_nullable
as double?,faceTop: freezed == faceTop ? _self.faceTop : faceTop // ignore: cast_nullable_to_non_nullable
as double?,faceRight: freezed == faceRight ? _self.faceRight : faceRight // ignore: cast_nullable_to_non_nullable
as double?,faceBottom: freezed == faceBottom ? _self.faceBottom : faceBottom // ignore: cast_nullable_to_non_nullable
as double?,isActive: freezed == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [NewPreviewMockup].
extension NewPreviewMockupPatterns on NewPreviewMockup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewPreviewMockup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewPreviewMockup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewPreviewMockup value)  $default,){
final _that = this;
switch (_that) {
case _NewPreviewMockup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewPreviewMockup value)?  $default,){
final _that = this;
switch (_that) {
case _NewPreviewMockup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name,  double? width,  double? height,  double? marginTop,  double? marginBottom,  double? marginStart,  double? marginEnd,  double? faceLeft,  double? faceTop,  double? faceRight,  double? faceBottom,  bool? isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewPreviewMockup() when $default != null:
return $default(_that.name,_that.width,_that.height,_that.marginTop,_that.marginBottom,_that.marginStart,_that.marginEnd,_that.faceLeft,_that.faceTop,_that.faceRight,_that.faceBottom,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name,  double? width,  double? height,  double? marginTop,  double? marginBottom,  double? marginStart,  double? marginEnd,  double? faceLeft,  double? faceTop,  double? faceRight,  double? faceBottom,  bool? isActive)  $default,) {final _that = this;
switch (_that) {
case _NewPreviewMockup():
return $default(_that.name,_that.width,_that.height,_that.marginTop,_that.marginBottom,_that.marginStart,_that.marginEnd,_that.faceLeft,_that.faceTop,_that.faceRight,_that.faceBottom,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name,  double? width,  double? height,  double? marginTop,  double? marginBottom,  double? marginStart,  double? marginEnd,  double? faceLeft,  double? faceTop,  double? faceRight,  double? faceBottom,  bool? isActive)?  $default,) {final _that = this;
switch (_that) {
case _NewPreviewMockup() when $default != null:
return $default(_that.name,_that.width,_that.height,_that.marginTop,_that.marginBottom,_that.marginStart,_that.marginEnd,_that.faceLeft,_that.faceTop,_that.faceRight,_that.faceBottom,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc


class _NewPreviewMockup extends NewPreviewMockup {
  const _NewPreviewMockup({this.name, this.width, this.height, this.marginTop, this.marginBottom, this.marginStart, this.marginEnd, this.faceLeft, this.faceTop, this.faceRight, this.faceBottom, this.isActive}): super._();
  

@override final  String? name;
@override final  double? width;
@override final  double? height;
@override final  double? marginTop;
@override final  double? marginBottom;
@override final  double? marginStart;
@override final  double? marginEnd;
@override final  double? faceLeft;
@override final  double? faceTop;
@override final  double? faceRight;
@override final  double? faceBottom;
@override final  bool? isActive;

/// Create a copy of NewPreviewMockup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewPreviewMockupCopyWith<_NewPreviewMockup> get copyWith => __$NewPreviewMockupCopyWithImpl<_NewPreviewMockup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewPreviewMockup&&(identical(other.name, name) || other.name == name)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.marginTop, marginTop) || other.marginTop == marginTop)&&(identical(other.marginBottom, marginBottom) || other.marginBottom == marginBottom)&&(identical(other.marginStart, marginStart) || other.marginStart == marginStart)&&(identical(other.marginEnd, marginEnd) || other.marginEnd == marginEnd)&&(identical(other.faceLeft, faceLeft) || other.faceLeft == faceLeft)&&(identical(other.faceTop, faceTop) || other.faceTop == faceTop)&&(identical(other.faceRight, faceRight) || other.faceRight == faceRight)&&(identical(other.faceBottom, faceBottom) || other.faceBottom == faceBottom)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,width,height,marginTop,marginBottom,marginStart,marginEnd,faceLeft,faceTop,faceRight,faceBottom,isActive);
}

@override
String toString() {
    return 'NewPreviewMockup(name: $name, width: $width, height: $height, marginTop: $marginTop, marginBottom: $marginBottom, marginStart: $marginStart, marginEnd: $marginEnd, faceLeft: $faceLeft, faceTop: $faceTop, faceRight: $faceRight, faceBottom: $faceBottom, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$NewPreviewMockupCopyWith<$Res> implements $NewPreviewMockupCopyWith<$Res> {
  factory _$NewPreviewMockupCopyWith(_NewPreviewMockup value, $Res Function(_NewPreviewMockup) _then) = __$NewPreviewMockupCopyWithImpl;
@override @useResult
$Res call({
 String? name, double? width, double? height, double? marginTop, double? marginBottom, double? marginStart, double? marginEnd, double? faceLeft, double? faceTop, double? faceRight, double? faceBottom, bool? isActive
});




}
/// @nodoc
class __$NewPreviewMockupCopyWithImpl<$Res>
    implements _$NewPreviewMockupCopyWith<$Res> {
  __$NewPreviewMockupCopyWithImpl(this._self, this._then);

  final _NewPreviewMockup _self;
  final $Res Function(_NewPreviewMockup) _then;

/// Create a copy of NewPreviewMockup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,Object? width = freezed,Object? height = freezed,Object? marginTop = freezed,Object? marginBottom = freezed,Object? marginStart = freezed,Object? marginEnd = freezed,Object? faceLeft = freezed,Object? faceTop = freezed,Object? faceRight = freezed,Object? faceBottom = freezed,Object? isActive = freezed,}) {
  return _then(_NewPreviewMockup(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,width: freezed == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double?,marginTop: freezed == marginTop ? _self.marginTop : marginTop // ignore: cast_nullable_to_non_nullable
as double?,marginBottom: freezed == marginBottom ? _self.marginBottom : marginBottom // ignore: cast_nullable_to_non_nullable
as double?,marginStart: freezed == marginStart ? _self.marginStart : marginStart // ignore: cast_nullable_to_non_nullable
as double?,marginEnd: freezed == marginEnd ? _self.marginEnd : marginEnd // ignore: cast_nullable_to_non_nullable
as double?,faceLeft: freezed == faceLeft ? _self.faceLeft : faceLeft // ignore: cast_nullable_to_non_nullable
as double?,faceTop: freezed == faceTop ? _self.faceTop : faceTop // ignore: cast_nullable_to_non_nullable
as double?,faceRight: freezed == faceRight ? _self.faceRight : faceRight // ignore: cast_nullable_to_non_nullable
as double?,faceBottom: freezed == faceBottom ? _self.faceBottom : faceBottom // ignore: cast_nullable_to_non_nullable
as double?,isActive: freezed == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
