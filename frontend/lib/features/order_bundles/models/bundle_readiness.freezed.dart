// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bundle_readiness.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BundleReadiness {

@JsonKey(unknownEnumValue: BundleState.unknown) BundleState get state;@JsonKey(name: 'ready_count') int get readyCount;/// The orders that count, cancelled ones left out: the number after the slash.
@JsonKey(name: 'active_count') int get activeCount;@JsonKey(name: 'delivered_count') int get deliveredCount;
/// Create a copy of BundleReadiness
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BundleReadinessCopyWith<BundleReadiness> get copyWith => _$BundleReadinessCopyWithImpl<BundleReadiness>(this as BundleReadiness, _$identity);

  /// Serializes this BundleReadiness to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BundleReadiness;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BundleReadiness&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.readyCount, _this.readyCount) || other.readyCount == _this.readyCount)&&(identical(other.activeCount, _this.activeCount) || other.activeCount == _this.activeCount)&&(identical(other.deliveredCount, _this.deliveredCount) || other.deliveredCount == _this.deliveredCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BundleReadiness;
  return Object.hash(runtimeType,_this.state,_this.readyCount,_this.activeCount,_this.deliveredCount);
}

@override
String toString() {
  final _this = this as BundleReadiness;
  return 'BundleReadiness(state: ${_this.state}, readyCount: ${_this.readyCount}, activeCount: ${_this.activeCount}, deliveredCount: ${_this.deliveredCount})';
}


}

/// @nodoc
abstract mixin class $BundleReadinessCopyWith<$Res>  {
  factory $BundleReadinessCopyWith(BundleReadiness value, $Res Function(BundleReadiness) _then) = _$BundleReadinessCopyWithImpl;
@useResult
$Res call({
@JsonKey(unknownEnumValue: BundleState.unknown) BundleState state,@JsonKey(name: 'ready_count') int readyCount,@JsonKey(name: 'active_count') int activeCount,@JsonKey(name: 'delivered_count') int deliveredCount
});




}
/// @nodoc
class _$BundleReadinessCopyWithImpl<$Res>
    implements $BundleReadinessCopyWith<$Res> {
  _$BundleReadinessCopyWithImpl(this._self, this._then);

  final BundleReadiness _self;
  final $Res Function(BundleReadiness) _then;

/// Create a copy of BundleReadiness
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = null,Object? readyCount = null,Object? activeCount = null,Object? deliveredCount = null,}) {
  return _then(BundleReadiness(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as BundleState,readyCount: null == readyCount ? _self.readyCount : readyCount // ignore: cast_nullable_to_non_nullable
as int,activeCount: null == activeCount ? _self.activeCount : activeCount // ignore: cast_nullable_to_non_nullable
as int,deliveredCount: null == deliveredCount ? _self.deliveredCount : deliveredCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BundleReadiness].
extension BundleReadinessPatterns on BundleReadiness {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BundleReadiness value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BundleReadiness() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BundleReadiness value)  $default,){
final _that = this;
switch (_that) {
case _BundleReadiness():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BundleReadiness value)?  $default,){
final _that = this;
switch (_that) {
case _BundleReadiness() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: BundleState.unknown)  BundleState state, @JsonKey(name: 'ready_count')  int readyCount, @JsonKey(name: 'active_count')  int activeCount, @JsonKey(name: 'delivered_count')  int deliveredCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BundleReadiness() when $default != null:
return $default(_that.state,_that.readyCount,_that.activeCount,_that.deliveredCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(unknownEnumValue: BundleState.unknown)  BundleState state, @JsonKey(name: 'ready_count')  int readyCount, @JsonKey(name: 'active_count')  int activeCount, @JsonKey(name: 'delivered_count')  int deliveredCount)  $default,) {final _that = this;
switch (_that) {
case _BundleReadiness():
return $default(_that.state,_that.readyCount,_that.activeCount,_that.deliveredCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(unknownEnumValue: BundleState.unknown)  BundleState state, @JsonKey(name: 'ready_count')  int readyCount, @JsonKey(name: 'active_count')  int activeCount, @JsonKey(name: 'delivered_count')  int deliveredCount)?  $default,) {final _that = this;
switch (_that) {
case _BundleReadiness() when $default != null:
return $default(_that.state,_that.readyCount,_that.activeCount,_that.deliveredCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BundleReadiness extends BundleReadiness {
  const _BundleReadiness({@JsonKey(unknownEnumValue: BundleState.unknown) required this.state, @JsonKey(name: 'ready_count') required this.readyCount, @JsonKey(name: 'active_count') required this.activeCount, @JsonKey(name: 'delivered_count') required this.deliveredCount}): super._();
  factory _BundleReadiness.fromJson(Map<String, dynamic> json) => _$BundleReadinessFromJson(json);

@override@JsonKey(unknownEnumValue: BundleState.unknown) final  BundleState state;
@override@JsonKey(name: 'ready_count') final  int readyCount;
/// The orders that count, cancelled ones left out: the number after the slash.
@override@JsonKey(name: 'active_count') final  int activeCount;
@override@JsonKey(name: 'delivered_count') final  int deliveredCount;

/// Create a copy of BundleReadiness
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BundleReadinessCopyWith<_BundleReadiness> get copyWith => __$BundleReadinessCopyWithImpl<_BundleReadiness>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BundleReadinessToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BundleReadiness&&(identical(other.state, state) || other.state == state)&&(identical(other.readyCount, readyCount) || other.readyCount == readyCount)&&(identical(other.activeCount, activeCount) || other.activeCount == activeCount)&&(identical(other.deliveredCount, deliveredCount) || other.deliveredCount == deliveredCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,state,readyCount,activeCount,deliveredCount);
}

@override
String toString() {
    return 'BundleReadiness(state: $state, readyCount: $readyCount, activeCount: $activeCount, deliveredCount: $deliveredCount)';
}


}

/// @nodoc
abstract mixin class _$BundleReadinessCopyWith<$Res> implements $BundleReadinessCopyWith<$Res> {
  factory _$BundleReadinessCopyWith(_BundleReadiness value, $Res Function(_BundleReadiness) _then) = __$BundleReadinessCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(unknownEnumValue: BundleState.unknown) BundleState state,@JsonKey(name: 'ready_count') int readyCount,@JsonKey(name: 'active_count') int activeCount,@JsonKey(name: 'delivered_count') int deliveredCount
});




}
/// @nodoc
class __$BundleReadinessCopyWithImpl<$Res>
    implements _$BundleReadinessCopyWith<$Res> {
  __$BundleReadinessCopyWithImpl(this._self, this._then);

  final _BundleReadiness _self;
  final $Res Function(_BundleReadiness) _then;

/// Create a copy of BundleReadiness
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = null,Object? readyCount = null,Object? activeCount = null,Object? deliveredCount = null,}) {
  return _then(_BundleReadiness(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as BundleState,readyCount: null == readyCount ? _self.readyCount : readyCount // ignore: cast_nullable_to_non_nullable
as int,activeCount: null == activeCount ? _self.activeCount : activeCount // ignore: cast_nullable_to_non_nullable
as int,deliveredCount: null == deliveredCount ? _self.deliveredCount : deliveredCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
