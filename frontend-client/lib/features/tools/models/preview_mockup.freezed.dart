// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'preview_mockup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PreviewMockup {

 int get id; String get name;@JsonKey(name: 'image_url') String get imageUrl;/// Whole product width and height in centimetres.
@JsonKey(name: 'width_cm') double get width;@JsonKey(name: 'height_cm') double get height;/// What is not printed, in centimetres, per side.
///
/// `start`/`end` and not `left`/`right`: the app reads right to left, and the spec sheet's
/// "right" is the start of the product, not its left on screen.
@JsonKey(name: 'margin_top_cm') double get marginTop;@JsonKey(name: 'margin_bottom_cm') double get marginBottom;@JsonKey(name: 'margin_start_cm') double get marginStart;@JsonKey(name: 'margin_end_cm') double get marginEnd;/// The product's face inside the image, as fractions of the image width and height. The API
/// nests the four numbers under `face`.
@JsonKey(name: 'face_left', readValue: _faceLeft) double get faceLeft;@JsonKey(name: 'face_top', readValue: _faceTop) double get faceTop;@JsonKey(name: 'face_right', readValue: _faceRight) double get faceRight;@JsonKey(name: 'face_bottom', readValue: _faceBottom) double get faceBottom;@JsonKey(name: 'image_width') int? get imageWidth;@JsonKey(name: 'image_height') int? get imageHeight;@JsonKey(name: 'sort_order') int get sortOrder;@JsonKey(name: 'is_active') bool get isActive;
/// Create a copy of PreviewMockup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreviewMockupCopyWith<PreviewMockup> get copyWith => _$PreviewMockupCopyWithImpl<PreviewMockup>(this as PreviewMockup, _$identity);

  /// Serializes this PreviewMockup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PreviewMockup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PreviewMockup&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.marginTop, _this.marginTop) || other.marginTop == _this.marginTop)&&(identical(other.marginBottom, _this.marginBottom) || other.marginBottom == _this.marginBottom)&&(identical(other.marginStart, _this.marginStart) || other.marginStart == _this.marginStart)&&(identical(other.marginEnd, _this.marginEnd) || other.marginEnd == _this.marginEnd)&&(identical(other.faceLeft, _this.faceLeft) || other.faceLeft == _this.faceLeft)&&(identical(other.faceTop, _this.faceTop) || other.faceTop == _this.faceTop)&&(identical(other.faceRight, _this.faceRight) || other.faceRight == _this.faceRight)&&(identical(other.faceBottom, _this.faceBottom) || other.faceBottom == _this.faceBottom)&&(identical(other.imageWidth, _this.imageWidth) || other.imageWidth == _this.imageWidth)&&(identical(other.imageHeight, _this.imageHeight) || other.imageHeight == _this.imageHeight)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PreviewMockup;
  return Object.hash(runtimeType,_this.id,_this.name,_this.imageUrl,_this.width,_this.height,_this.marginTop,_this.marginBottom,_this.marginStart,_this.marginEnd,_this.faceLeft,_this.faceTop,_this.faceRight,_this.faceBottom,_this.imageWidth,_this.imageHeight,_this.sortOrder,_this.isActive);
}

@override
String toString() {
  final _this = this as PreviewMockup;
  return 'PreviewMockup(id: ${_this.id}, name: ${_this.name}, imageUrl: ${_this.imageUrl}, width: ${_this.width}, height: ${_this.height}, marginTop: ${_this.marginTop}, marginBottom: ${_this.marginBottom}, marginStart: ${_this.marginStart}, marginEnd: ${_this.marginEnd}, faceLeft: ${_this.faceLeft}, faceTop: ${_this.faceTop}, faceRight: ${_this.faceRight}, faceBottom: ${_this.faceBottom}, imageWidth: ${_this.imageWidth}, imageHeight: ${_this.imageHeight}, sortOrder: ${_this.sortOrder}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $PreviewMockupCopyWith<$Res>  {
  factory $PreviewMockupCopyWith(PreviewMockup value, $Res Function(PreviewMockup) _then) = _$PreviewMockupCopyWithImpl;
@useResult
$Res call({
 int id, String name,@JsonKey(name: 'image_url') String imageUrl,@JsonKey(name: 'width_cm') double width,@JsonKey(name: 'height_cm') double height,@JsonKey(name: 'margin_top_cm') double marginTop,@JsonKey(name: 'margin_bottom_cm') double marginBottom,@JsonKey(name: 'margin_start_cm') double marginStart,@JsonKey(name: 'margin_end_cm') double marginEnd,@JsonKey(name: 'face_left', readValue: _faceLeft) double faceLeft,@JsonKey(name: 'face_top', readValue: _faceTop) double faceTop,@JsonKey(name: 'face_right', readValue: _faceRight) double faceRight,@JsonKey(name: 'face_bottom', readValue: _faceBottom) double faceBottom,@JsonKey(name: 'image_width') int? imageWidth,@JsonKey(name: 'image_height') int? imageHeight,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'is_active') bool isActive
});




}
/// @nodoc
class _$PreviewMockupCopyWithImpl<$Res>
    implements $PreviewMockupCopyWith<$Res> {
  _$PreviewMockupCopyWithImpl(this._self, this._then);

  final PreviewMockup _self;
  final $Res Function(PreviewMockup) _then;

/// Create a copy of PreviewMockup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? imageUrl = null,Object? width = null,Object? height = null,Object? marginTop = null,Object? marginBottom = null,Object? marginStart = null,Object? marginEnd = null,Object? faceLeft = null,Object? faceTop = null,Object? faceRight = null,Object? faceBottom = null,Object? imageWidth = freezed,Object? imageHeight = freezed,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(PreviewMockup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,marginTop: null == marginTop ? _self.marginTop : marginTop // ignore: cast_nullable_to_non_nullable
as double,marginBottom: null == marginBottom ? _self.marginBottom : marginBottom // ignore: cast_nullable_to_non_nullable
as double,marginStart: null == marginStart ? _self.marginStart : marginStart // ignore: cast_nullable_to_non_nullable
as double,marginEnd: null == marginEnd ? _self.marginEnd : marginEnd // ignore: cast_nullable_to_non_nullable
as double,faceLeft: null == faceLeft ? _self.faceLeft : faceLeft // ignore: cast_nullable_to_non_nullable
as double,faceTop: null == faceTop ? _self.faceTop : faceTop // ignore: cast_nullable_to_non_nullable
as double,faceRight: null == faceRight ? _self.faceRight : faceRight // ignore: cast_nullable_to_non_nullable
as double,faceBottom: null == faceBottom ? _self.faceBottom : faceBottom // ignore: cast_nullable_to_non_nullable
as double,imageWidth: freezed == imageWidth ? _self.imageWidth : imageWidth // ignore: cast_nullable_to_non_nullable
as int?,imageHeight: freezed == imageHeight ? _self.imageHeight : imageHeight // ignore: cast_nullable_to_non_nullable
as int?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PreviewMockup].
extension PreviewMockupPatterns on PreviewMockup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PreviewMockup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PreviewMockup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PreviewMockup value)  $default,){
final _that = this;
switch (_that) {
case _PreviewMockup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PreviewMockup value)?  $default,){
final _that = this;
switch (_that) {
case _PreviewMockup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name, @JsonKey(name: 'image_url')  String imageUrl, @JsonKey(name: 'width_cm')  double width, @JsonKey(name: 'height_cm')  double height, @JsonKey(name: 'margin_top_cm')  double marginTop, @JsonKey(name: 'margin_bottom_cm')  double marginBottom, @JsonKey(name: 'margin_start_cm')  double marginStart, @JsonKey(name: 'margin_end_cm')  double marginEnd, @JsonKey(name: 'face_left', readValue: _faceLeft)  double faceLeft, @JsonKey(name: 'face_top', readValue: _faceTop)  double faceTop, @JsonKey(name: 'face_right', readValue: _faceRight)  double faceRight, @JsonKey(name: 'face_bottom', readValue: _faceBottom)  double faceBottom, @JsonKey(name: 'image_width')  int? imageWidth, @JsonKey(name: 'image_height')  int? imageHeight, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_active')  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PreviewMockup() when $default != null:
return $default(_that.id,_that.name,_that.imageUrl,_that.width,_that.height,_that.marginTop,_that.marginBottom,_that.marginStart,_that.marginEnd,_that.faceLeft,_that.faceTop,_that.faceRight,_that.faceBottom,_that.imageWidth,_that.imageHeight,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name, @JsonKey(name: 'image_url')  String imageUrl, @JsonKey(name: 'width_cm')  double width, @JsonKey(name: 'height_cm')  double height, @JsonKey(name: 'margin_top_cm')  double marginTop, @JsonKey(name: 'margin_bottom_cm')  double marginBottom, @JsonKey(name: 'margin_start_cm')  double marginStart, @JsonKey(name: 'margin_end_cm')  double marginEnd, @JsonKey(name: 'face_left', readValue: _faceLeft)  double faceLeft, @JsonKey(name: 'face_top', readValue: _faceTop)  double faceTop, @JsonKey(name: 'face_right', readValue: _faceRight)  double faceRight, @JsonKey(name: 'face_bottom', readValue: _faceBottom)  double faceBottom, @JsonKey(name: 'image_width')  int? imageWidth, @JsonKey(name: 'image_height')  int? imageHeight, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_active')  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _PreviewMockup():
return $default(_that.id,_that.name,_that.imageUrl,_that.width,_that.height,_that.marginTop,_that.marginBottom,_that.marginStart,_that.marginEnd,_that.faceLeft,_that.faceTop,_that.faceRight,_that.faceBottom,_that.imageWidth,_that.imageHeight,_that.sortOrder,_that.isActive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name, @JsonKey(name: 'image_url')  String imageUrl, @JsonKey(name: 'width_cm')  double width, @JsonKey(name: 'height_cm')  double height, @JsonKey(name: 'margin_top_cm')  double marginTop, @JsonKey(name: 'margin_bottom_cm')  double marginBottom, @JsonKey(name: 'margin_start_cm')  double marginStart, @JsonKey(name: 'margin_end_cm')  double marginEnd, @JsonKey(name: 'face_left', readValue: _faceLeft)  double faceLeft, @JsonKey(name: 'face_top', readValue: _faceTop)  double faceTop, @JsonKey(name: 'face_right', readValue: _faceRight)  double faceRight, @JsonKey(name: 'face_bottom', readValue: _faceBottom)  double faceBottom, @JsonKey(name: 'image_width')  int? imageWidth, @JsonKey(name: 'image_height')  int? imageHeight, @JsonKey(name: 'sort_order')  int sortOrder, @JsonKey(name: 'is_active')  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _PreviewMockup() when $default != null:
return $default(_that.id,_that.name,_that.imageUrl,_that.width,_that.height,_that.marginTop,_that.marginBottom,_that.marginStart,_that.marginEnd,_that.faceLeft,_that.faceTop,_that.faceRight,_that.faceBottom,_that.imageWidth,_that.imageHeight,_that.sortOrder,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PreviewMockup extends PreviewMockup {
  const _PreviewMockup({required this.id, required this.name, @JsonKey(name: 'image_url') required this.imageUrl, @JsonKey(name: 'width_cm') required this.width, @JsonKey(name: 'height_cm') required this.height, @JsonKey(name: 'margin_top_cm') required this.marginTop, @JsonKey(name: 'margin_bottom_cm') required this.marginBottom, @JsonKey(name: 'margin_start_cm') required this.marginStart, @JsonKey(name: 'margin_end_cm') required this.marginEnd, @JsonKey(name: 'face_left', readValue: _faceLeft) required this.faceLeft, @JsonKey(name: 'face_top', readValue: _faceTop) required this.faceTop, @JsonKey(name: 'face_right', readValue: _faceRight) required this.faceRight, @JsonKey(name: 'face_bottom', readValue: _faceBottom) required this.faceBottom, @JsonKey(name: 'image_width') this.imageWidth, @JsonKey(name: 'image_height') this.imageHeight, @JsonKey(name: 'sort_order') this.sortOrder = 0, @JsonKey(name: 'is_active') this.isActive = true}): super._();
  factory _PreviewMockup.fromJson(Map<String, dynamic> json) => _$PreviewMockupFromJson(json);

@override final  int id;
@override final  String name;
@override@JsonKey(name: 'image_url') final  String imageUrl;
/// Whole product width and height in centimetres.
@override@JsonKey(name: 'width_cm') final  double width;
@override@JsonKey(name: 'height_cm') final  double height;
/// What is not printed, in centimetres, per side.
///
/// `start`/`end` and not `left`/`right`: the app reads right to left, and the spec sheet's
/// "right" is the start of the product, not its left on screen.
@override@JsonKey(name: 'margin_top_cm') final  double marginTop;
@override@JsonKey(name: 'margin_bottom_cm') final  double marginBottom;
@override@JsonKey(name: 'margin_start_cm') final  double marginStart;
@override@JsonKey(name: 'margin_end_cm') final  double marginEnd;
/// The product's face inside the image, as fractions of the image width and height. The API
/// nests the four numbers under `face`.
@override@JsonKey(name: 'face_left', readValue: _faceLeft) final  double faceLeft;
@override@JsonKey(name: 'face_top', readValue: _faceTop) final  double faceTop;
@override@JsonKey(name: 'face_right', readValue: _faceRight) final  double faceRight;
@override@JsonKey(name: 'face_bottom', readValue: _faceBottom) final  double faceBottom;
@override@JsonKey(name: 'image_width') final  int? imageWidth;
@override@JsonKey(name: 'image_height') final  int? imageHeight;
@override@JsonKey(name: 'sort_order') final  int sortOrder;
@override@JsonKey(name: 'is_active') final  bool isActive;

/// Create a copy of PreviewMockup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PreviewMockupCopyWith<_PreviewMockup> get copyWith => __$PreviewMockupCopyWithImpl<_PreviewMockup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PreviewMockupToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PreviewMockup&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.marginTop, marginTop) || other.marginTop == marginTop)&&(identical(other.marginBottom, marginBottom) || other.marginBottom == marginBottom)&&(identical(other.marginStart, marginStart) || other.marginStart == marginStart)&&(identical(other.marginEnd, marginEnd) || other.marginEnd == marginEnd)&&(identical(other.faceLeft, faceLeft) || other.faceLeft == faceLeft)&&(identical(other.faceTop, faceTop) || other.faceTop == faceTop)&&(identical(other.faceRight, faceRight) || other.faceRight == faceRight)&&(identical(other.faceBottom, faceBottom) || other.faceBottom == faceBottom)&&(identical(other.imageWidth, imageWidth) || other.imageWidth == imageWidth)&&(identical(other.imageHeight, imageHeight) || other.imageHeight == imageHeight)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,imageUrl,width,height,marginTop,marginBottom,marginStart,marginEnd,faceLeft,faceTop,faceRight,faceBottom,imageWidth,imageHeight,sortOrder,isActive);
}

@override
String toString() {
    return 'PreviewMockup(id: $id, name: $name, imageUrl: $imageUrl, width: $width, height: $height, marginTop: $marginTop, marginBottom: $marginBottom, marginStart: $marginStart, marginEnd: $marginEnd, faceLeft: $faceLeft, faceTop: $faceTop, faceRight: $faceRight, faceBottom: $faceBottom, imageWidth: $imageWidth, imageHeight: $imageHeight, sortOrder: $sortOrder, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$PreviewMockupCopyWith<$Res> implements $PreviewMockupCopyWith<$Res> {
  factory _$PreviewMockupCopyWith(_PreviewMockup value, $Res Function(_PreviewMockup) _then) = __$PreviewMockupCopyWithImpl;
@override @useResult
$Res call({
 int id, String name,@JsonKey(name: 'image_url') String imageUrl,@JsonKey(name: 'width_cm') double width,@JsonKey(name: 'height_cm') double height,@JsonKey(name: 'margin_top_cm') double marginTop,@JsonKey(name: 'margin_bottom_cm') double marginBottom,@JsonKey(name: 'margin_start_cm') double marginStart,@JsonKey(name: 'margin_end_cm') double marginEnd,@JsonKey(name: 'face_left', readValue: _faceLeft) double faceLeft,@JsonKey(name: 'face_top', readValue: _faceTop) double faceTop,@JsonKey(name: 'face_right', readValue: _faceRight) double faceRight,@JsonKey(name: 'face_bottom', readValue: _faceBottom) double faceBottom,@JsonKey(name: 'image_width') int? imageWidth,@JsonKey(name: 'image_height') int? imageHeight,@JsonKey(name: 'sort_order') int sortOrder,@JsonKey(name: 'is_active') bool isActive
});




}
/// @nodoc
class __$PreviewMockupCopyWithImpl<$Res>
    implements _$PreviewMockupCopyWith<$Res> {
  __$PreviewMockupCopyWithImpl(this._self, this._then);

  final _PreviewMockup _self;
  final $Res Function(_PreviewMockup) _then;

/// Create a copy of PreviewMockup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? imageUrl = null,Object? width = null,Object? height = null,Object? marginTop = null,Object? marginBottom = null,Object? marginStart = null,Object? marginEnd = null,Object? faceLeft = null,Object? faceTop = null,Object? faceRight = null,Object? faceBottom = null,Object? imageWidth = freezed,Object? imageHeight = freezed,Object? sortOrder = null,Object? isActive = null,}) {
  return _then(_PreviewMockup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,marginTop: null == marginTop ? _self.marginTop : marginTop // ignore: cast_nullable_to_non_nullable
as double,marginBottom: null == marginBottom ? _self.marginBottom : marginBottom // ignore: cast_nullable_to_non_nullable
as double,marginStart: null == marginStart ? _self.marginStart : marginStart // ignore: cast_nullable_to_non_nullable
as double,marginEnd: null == marginEnd ? _self.marginEnd : marginEnd // ignore: cast_nullable_to_non_nullable
as double,faceLeft: null == faceLeft ? _self.faceLeft : faceLeft // ignore: cast_nullable_to_non_nullable
as double,faceTop: null == faceTop ? _self.faceTop : faceTop // ignore: cast_nullable_to_non_nullable
as double,faceRight: null == faceRight ? _self.faceRight : faceRight // ignore: cast_nullable_to_non_nullable
as double,faceBottom: null == faceBottom ? _self.faceBottom : faceBottom // ignore: cast_nullable_to_non_nullable
as double,imageWidth: freezed == imageWidth ? _self.imageWidth : imageWidth // ignore: cast_nullable_to_non_nullable
as int?,imageHeight: freezed == imageHeight ? _self.imageHeight : imageHeight // ignore: cast_nullable_to_non_nullable
as int?,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
