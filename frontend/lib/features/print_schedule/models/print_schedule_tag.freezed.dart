// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'print_schedule_tag.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PrintScheduleTag {

 int get id; int get number; int get position;
/// Create a copy of PrintScheduleTag
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrintScheduleTagCopyWith<PrintScheduleTag> get copyWith => _$PrintScheduleTagCopyWithImpl<PrintScheduleTag>(this as PrintScheduleTag, _$identity);

  /// Serializes this PrintScheduleTag to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PrintScheduleTag;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrintScheduleTag&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.position, _this.position) || other.position == _this.position));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PrintScheduleTag;
  return Object.hash(runtimeType,_this.id,_this.number,_this.position);
}

@override
String toString() {
  final _this = this as PrintScheduleTag;
  return 'PrintScheduleTag(id: ${_this.id}, number: ${_this.number}, position: ${_this.position})';
}


}

/// @nodoc
abstract mixin class $PrintScheduleTagCopyWith<$Res>  {
  factory $PrintScheduleTagCopyWith(PrintScheduleTag value, $Res Function(PrintScheduleTag) _then) = _$PrintScheduleTagCopyWithImpl;
@useResult
$Res call({
 int id, int number, int position
});




}
/// @nodoc
class _$PrintScheduleTagCopyWithImpl<$Res>
    implements $PrintScheduleTagCopyWith<$Res> {
  _$PrintScheduleTagCopyWithImpl(this._self, this._then);

  final PrintScheduleTag _self;
  final $Res Function(PrintScheduleTag) _then;

/// Create a copy of PrintScheduleTag
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? position = null,}) {
  return _then(PrintScheduleTag(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PrintScheduleTag].
extension PrintScheduleTagPatterns on PrintScheduleTag {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrintScheduleTag value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrintScheduleTag() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrintScheduleTag value)  $default,){
final _that = this;
switch (_that) {
case _PrintScheduleTag():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrintScheduleTag value)?  $default,){
final _that = this;
switch (_that) {
case _PrintScheduleTag() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int number,  int position)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrintScheduleTag() when $default != null:
return $default(_that.id,_that.number,_that.position);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int number,  int position)  $default,) {final _that = this;
switch (_that) {
case _PrintScheduleTag():
return $default(_that.id,_that.number,_that.position);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int number,  int position)?  $default,) {final _that = this;
switch (_that) {
case _PrintScheduleTag() when $default != null:
return $default(_that.id,_that.number,_that.position);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PrintScheduleTag extends PrintScheduleTag {
  const _PrintScheduleTag({required this.id, required this.number, required this.position}): super._();
  factory _PrintScheduleTag.fromJson(Map<String, dynamic> json) => _$PrintScheduleTagFromJson(json);

@override final  int id;
@override final  int number;
@override final  int position;

/// Create a copy of PrintScheduleTag
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrintScheduleTagCopyWith<_PrintScheduleTag> get copyWith => __$PrintScheduleTagCopyWithImpl<_PrintScheduleTag>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PrintScheduleTagToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrintScheduleTag&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.position, position) || other.position == position));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,number,position);
}

@override
String toString() {
    return 'PrintScheduleTag(id: $id, number: $number, position: $position)';
}


}

/// @nodoc
abstract mixin class _$PrintScheduleTagCopyWith<$Res> implements $PrintScheduleTagCopyWith<$Res> {
  factory _$PrintScheduleTagCopyWith(_PrintScheduleTag value, $Res Function(_PrintScheduleTag) _then) = __$PrintScheduleTagCopyWithImpl;
@override @useResult
$Res call({
 int id, int number, int position
});




}
/// @nodoc
class __$PrintScheduleTagCopyWithImpl<$Res>
    implements _$PrintScheduleTagCopyWith<$Res> {
  __$PrintScheduleTagCopyWithImpl(this._self, this._then);

  final _PrintScheduleTag _self;
  final $Res Function(_PrintScheduleTag) _then;

/// Create a copy of PrintScheduleTag
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? position = null,}) {
  return _then(_PrintScheduleTag(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
