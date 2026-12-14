// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'status_undo_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UndoQuestionOption {

 String get value; String get label;
/// Create a copy of UndoQuestionOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UndoQuestionOptionCopyWith<UndoQuestionOption> get copyWith => _$UndoQuestionOptionCopyWithImpl<UndoQuestionOption>(this as UndoQuestionOption, _$identity);

  /// Serializes this UndoQuestionOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UndoQuestionOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UndoQuestionOption&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.label, _this.label) || other.label == _this.label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UndoQuestionOption;
  return Object.hash(runtimeType,_this.value,_this.label);
}

@override
String toString() {
  final _this = this as UndoQuestionOption;
  return 'UndoQuestionOption(value: ${_this.value}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $UndoQuestionOptionCopyWith<$Res>  {
  factory $UndoQuestionOptionCopyWith(UndoQuestionOption value, $Res Function(UndoQuestionOption) _then) = _$UndoQuestionOptionCopyWithImpl;
@useResult
$Res call({
 String value, String label
});




}
/// @nodoc
class _$UndoQuestionOptionCopyWithImpl<$Res>
    implements $UndoQuestionOptionCopyWith<$Res> {
  _$UndoQuestionOptionCopyWithImpl(this._self, this._then);

  final UndoQuestionOption _self;
  final $Res Function(UndoQuestionOption) _then;

/// Create a copy of UndoQuestionOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? label = null,}) {
  return _then(UndoQuestionOption(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [UndoQuestionOption].
extension UndoQuestionOptionPatterns on UndoQuestionOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UndoQuestionOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UndoQuestionOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UndoQuestionOption value)  $default,){
final _that = this;
switch (_that) {
case _UndoQuestionOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UndoQuestionOption value)?  $default,){
final _that = this;
switch (_that) {
case _UndoQuestionOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String value,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UndoQuestionOption() when $default != null:
return $default(_that.value,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String value,  String label)  $default,) {final _that = this;
switch (_that) {
case _UndoQuestionOption():
return $default(_that.value,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String value,  String label)?  $default,) {final _that = this;
switch (_that) {
case _UndoQuestionOption() when $default != null:
return $default(_that.value,_that.label);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UndoQuestionOption implements UndoQuestionOption {
  const _UndoQuestionOption({required this.value, required this.label});
  factory _UndoQuestionOption.fromJson(Map<String, dynamic> json) => _$UndoQuestionOptionFromJson(json);

@override final  String value;
@override final  String label;

/// Create a copy of UndoQuestionOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UndoQuestionOptionCopyWith<_UndoQuestionOption> get copyWith => __$UndoQuestionOptionCopyWithImpl<_UndoQuestionOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UndoQuestionOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UndoQuestionOption&&(identical(other.value, value) || other.value == value)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,label);
}

@override
String toString() {
    return 'UndoQuestionOption(value: $value, label: $label)';
}


}

/// @nodoc
abstract mixin class _$UndoQuestionOptionCopyWith<$Res> implements $UndoQuestionOptionCopyWith<$Res> {
  factory _$UndoQuestionOptionCopyWith(_UndoQuestionOption value, $Res Function(_UndoQuestionOption) _then) = __$UndoQuestionOptionCopyWithImpl;
@override @useResult
$Res call({
 String value, String label
});




}
/// @nodoc
class __$UndoQuestionOptionCopyWithImpl<$Res>
    implements _$UndoQuestionOptionCopyWith<$Res> {
  __$UndoQuestionOptionCopyWithImpl(this._self, this._then);

  final _UndoQuestionOption _self;
  final $Res Function(_UndoQuestionOption) _then;

/// Create a copy of UndoQuestionOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? label = null,}) {
  return _then(_UndoQuestionOption(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$UndoQuestion {

 String get key;@JsonKey(unknownEnumValue: UndoQuestionKind.unknown) UndoQuestionKind get kind; String get label; String? get hint; List<UndoQuestionOption> get options;/// The stock unit of a [UndoQuestionKind.number] question, already in Arabic.
 String? get unit;/// The largest accepted number, as text — the server's decimal, not a parsed double.
 String? get max;
/// Create a copy of UndoQuestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UndoQuestionCopyWith<UndoQuestion> get copyWith => _$UndoQuestionCopyWithImpl<UndoQuestion>(this as UndoQuestion, _$identity);

  /// Serializes this UndoQuestion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UndoQuestion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UndoQuestion&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.hint, _this.hint) || other.hint == _this.hint)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.max, _this.max) || other.max == _this.max));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UndoQuestion;
  return Object.hash(runtimeType,_this.key,_this.kind,_this.label,_this.hint,const DeepCollectionEquality().hash(_this.options),_this.unit,_this.max);
}

@override
String toString() {
  final _this = this as UndoQuestion;
  return 'UndoQuestion(key: ${_this.key}, kind: ${_this.kind}, label: ${_this.label}, hint: ${_this.hint}, options: ${_this.options}, unit: ${_this.unit}, max: ${_this.max})';
}


}

/// @nodoc
abstract mixin class $UndoQuestionCopyWith<$Res>  {
  factory $UndoQuestionCopyWith(UndoQuestion value, $Res Function(UndoQuestion) _then) = _$UndoQuestionCopyWithImpl;
@useResult
$Res call({
 String key,@JsonKey(unknownEnumValue: UndoQuestionKind.unknown) UndoQuestionKind kind, String label, String? hint, List<UndoQuestionOption> options, String? unit, String? max
});




}
/// @nodoc
class _$UndoQuestionCopyWithImpl<$Res>
    implements $UndoQuestionCopyWith<$Res> {
  _$UndoQuestionCopyWithImpl(this._self, this._then);

  final UndoQuestion _self;
  final $Res Function(UndoQuestion) _then;

/// Create a copy of UndoQuestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? kind = null,Object? label = null,Object? hint = freezed,Object? options = null,Object? unit = freezed,Object? max = freezed,}) {
  return _then(UndoQuestion(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as UndoQuestionKind,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<UndoQuestionOption>,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [UndoQuestion].
extension UndoQuestionPatterns on UndoQuestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UndoQuestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UndoQuestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UndoQuestion value)  $default,){
final _that = this;
switch (_that) {
case _UndoQuestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UndoQuestion value)?  $default,){
final _that = this;
switch (_that) {
case _UndoQuestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key, @JsonKey(unknownEnumValue: UndoQuestionKind.unknown)  UndoQuestionKind kind,  String label,  String? hint,  List<UndoQuestionOption> options,  String? unit,  String? max)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UndoQuestion() when $default != null:
return $default(_that.key,_that.kind,_that.label,_that.hint,_that.options,_that.unit,_that.max);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key, @JsonKey(unknownEnumValue: UndoQuestionKind.unknown)  UndoQuestionKind kind,  String label,  String? hint,  List<UndoQuestionOption> options,  String? unit,  String? max)  $default,) {final _that = this;
switch (_that) {
case _UndoQuestion():
return $default(_that.key,_that.kind,_that.label,_that.hint,_that.options,_that.unit,_that.max);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key, @JsonKey(unknownEnumValue: UndoQuestionKind.unknown)  UndoQuestionKind kind,  String label,  String? hint,  List<UndoQuestionOption> options,  String? unit,  String? max)?  $default,) {final _that = this;
switch (_that) {
case _UndoQuestion() when $default != null:
return $default(_that.key,_that.kind,_that.label,_that.hint,_that.options,_that.unit,_that.max);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UndoQuestion implements UndoQuestion {
  const _UndoQuestion({required this.key, @JsonKey(unknownEnumValue: UndoQuestionKind.unknown) required this.kind, required this.label, this.hint,  List<UndoQuestionOption> options = const <UndoQuestionOption>[], this.unit, this.max}): _options = options;
  factory _UndoQuestion.fromJson(Map<String, dynamic> json) => _$UndoQuestionFromJson(json);

@override final  String key;
@override@JsonKey(unknownEnumValue: UndoQuestionKind.unknown) final  UndoQuestionKind kind;
@override final  String label;
@override final  String? hint;
 final  List<UndoQuestionOption> _options;
@override@JsonKey() List<UndoQuestionOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

/// The stock unit of a [UndoQuestionKind.number] question, already in Arabic.
@override final  String? unit;
/// The largest accepted number, as text — the server's decimal, not a parsed double.
@override final  String? max;

/// Create a copy of UndoQuestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UndoQuestionCopyWith<_UndoQuestion> get copyWith => __$UndoQuestionCopyWithImpl<_UndoQuestion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UndoQuestionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UndoQuestion&&(identical(other.key, key) || other.key == key)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.label, label) || other.label == label)&&(identical(other.hint, hint) || other.hint == hint)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.max, max) || other.max == max));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,kind,label,hint,const DeepCollectionEquality().hash(_options),unit,max);
}

@override
String toString() {
    return 'UndoQuestion(key: $key, kind: $kind, label: $label, hint: $hint, options: $options, unit: $unit, max: $max)';
}


}

/// @nodoc
abstract mixin class _$UndoQuestionCopyWith<$Res> implements $UndoQuestionCopyWith<$Res> {
  factory _$UndoQuestionCopyWith(_UndoQuestion value, $Res Function(_UndoQuestion) _then) = __$UndoQuestionCopyWithImpl;
@override @useResult
$Res call({
 String key,@JsonKey(unknownEnumValue: UndoQuestionKind.unknown) UndoQuestionKind kind, String label, String? hint, List<UndoQuestionOption> options, String? unit, String? max
});




}
/// @nodoc
class __$UndoQuestionCopyWithImpl<$Res>
    implements _$UndoQuestionCopyWith<$Res> {
  __$UndoQuestionCopyWithImpl(this._self, this._then);

  final _UndoQuestion _self;
  final $Res Function(_UndoQuestion) _then;

/// Create a copy of UndoQuestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? kind = null,Object? label = null,Object? hint = freezed,Object? options = null,Object? unit = freezed,Object? max = freezed,}) {
  return _then(_UndoQuestion(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as UndoQuestionKind,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<UndoQuestionOption>,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$StatusUndoPlan {

/// The status the order is in now. Sent back as `from_status`, so an order that moved in the
/// meantime is refused rather than undone one step further than anybody looked at.
 String get from;@JsonKey(name: 'from_label') String get fromLabel;/// Where the order would land, or null when the undo is refused.
 String? get to;@JsonKey(name: 'to_label') String? get toLabel;/// What will be reversed.
 List<String> get effects;/// What to know before confirming.
 List<String> get warnings; List<UndoQuestion> get questions;/// Why the undo is not possible, or null when it is.
 String? get refusal;
/// Create a copy of StatusUndoPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatusUndoPlanCopyWith<StatusUndoPlan> get copyWith => _$StatusUndoPlanCopyWithImpl<StatusUndoPlan>(this as StatusUndoPlan, _$identity);

  /// Serializes this StatusUndoPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StatusUndoPlan;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatusUndoPlan&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.fromLabel, _this.fromLabel) || other.fromLabel == _this.fromLabel)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.toLabel, _this.toLabel) || other.toLabel == _this.toLabel)&&const DeepCollectionEquality().equals(other.effects, _this.effects)&&const DeepCollectionEquality().equals(other.warnings, _this.warnings)&&const DeepCollectionEquality().equals(other.questions, _this.questions)&&(identical(other.refusal, _this.refusal) || other.refusal == _this.refusal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StatusUndoPlan;
  return Object.hash(runtimeType,_this.from,_this.fromLabel,_this.to,_this.toLabel,const DeepCollectionEquality().hash(_this.effects),const DeepCollectionEquality().hash(_this.warnings),const DeepCollectionEquality().hash(_this.questions),_this.refusal);
}

@override
String toString() {
  final _this = this as StatusUndoPlan;
  return 'StatusUndoPlan(from: ${_this.from}, fromLabel: ${_this.fromLabel}, to: ${_this.to}, toLabel: ${_this.toLabel}, effects: ${_this.effects}, warnings: ${_this.warnings}, questions: ${_this.questions}, refusal: ${_this.refusal})';
}


}

/// @nodoc
abstract mixin class $StatusUndoPlanCopyWith<$Res>  {
  factory $StatusUndoPlanCopyWith(StatusUndoPlan value, $Res Function(StatusUndoPlan) _then) = _$StatusUndoPlanCopyWithImpl;
@useResult
$Res call({
 String from,@JsonKey(name: 'from_label') String fromLabel, String? to,@JsonKey(name: 'to_label') String? toLabel, List<String> effects, List<String> warnings, List<UndoQuestion> questions, String? refusal
});




}
/// @nodoc
class _$StatusUndoPlanCopyWithImpl<$Res>
    implements $StatusUndoPlanCopyWith<$Res> {
  _$StatusUndoPlanCopyWithImpl(this._self, this._then);

  final StatusUndoPlan _self;
  final $Res Function(StatusUndoPlan) _then;

/// Create a copy of StatusUndoPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = null,Object? fromLabel = null,Object? to = freezed,Object? toLabel = freezed,Object? effects = null,Object? warnings = null,Object? questions = null,Object? refusal = freezed,}) {
  return _then(StatusUndoPlan(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,fromLabel: null == fromLabel ? _self.fromLabel : fromLabel // ignore: cast_nullable_to_non_nullable
as String,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String?,toLabel: freezed == toLabel ? _self.toLabel : toLabel // ignore: cast_nullable_to_non_nullable
as String?,effects: null == effects ? _self.effects : effects // ignore: cast_nullable_to_non_nullable
as List<String>,warnings: null == warnings ? _self.warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,questions: null == questions ? _self.questions : questions // ignore: cast_nullable_to_non_nullable
as List<UndoQuestion>,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StatusUndoPlan].
extension StatusUndoPlanPatterns on StatusUndoPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StatusUndoPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StatusUndoPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StatusUndoPlan value)  $default,){
final _that = this;
switch (_that) {
case _StatusUndoPlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StatusUndoPlan value)?  $default,){
final _that = this;
switch (_that) {
case _StatusUndoPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String from, @JsonKey(name: 'from_label')  String fromLabel,  String? to, @JsonKey(name: 'to_label')  String? toLabel,  List<String> effects,  List<String> warnings,  List<UndoQuestion> questions,  String? refusal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StatusUndoPlan() when $default != null:
return $default(_that.from,_that.fromLabel,_that.to,_that.toLabel,_that.effects,_that.warnings,_that.questions,_that.refusal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String from, @JsonKey(name: 'from_label')  String fromLabel,  String? to, @JsonKey(name: 'to_label')  String? toLabel,  List<String> effects,  List<String> warnings,  List<UndoQuestion> questions,  String? refusal)  $default,) {final _that = this;
switch (_that) {
case _StatusUndoPlan():
return $default(_that.from,_that.fromLabel,_that.to,_that.toLabel,_that.effects,_that.warnings,_that.questions,_that.refusal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String from, @JsonKey(name: 'from_label')  String fromLabel,  String? to, @JsonKey(name: 'to_label')  String? toLabel,  List<String> effects,  List<String> warnings,  List<UndoQuestion> questions,  String? refusal)?  $default,) {final _that = this;
switch (_that) {
case _StatusUndoPlan() when $default != null:
return $default(_that.from,_that.fromLabel,_that.to,_that.toLabel,_that.effects,_that.warnings,_that.questions,_that.refusal);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StatusUndoPlan extends StatusUndoPlan {
  const _StatusUndoPlan({required this.from, @JsonKey(name: 'from_label') required this.fromLabel, this.to, @JsonKey(name: 'to_label') this.toLabel,  List<String> effects = const <String>[],  List<String> warnings = const <String>[],  List<UndoQuestion> questions = const <UndoQuestion>[], this.refusal}): _effects = effects,_warnings = warnings,_questions = questions,super._();
  factory _StatusUndoPlan.fromJson(Map<String, dynamic> json) => _$StatusUndoPlanFromJson(json);

/// The status the order is in now. Sent back as `from_status`, so an order that moved in the
/// meantime is refused rather than undone one step further than anybody looked at.
@override final  String from;
@override@JsonKey(name: 'from_label') final  String fromLabel;
/// Where the order would land, or null when the undo is refused.
@override final  String? to;
@override@JsonKey(name: 'to_label') final  String? toLabel;
/// What will be reversed.
 final  List<String> _effects;
/// What will be reversed.
@override@JsonKey() List<String> get effects {
  if (_effects is EqualUnmodifiableListView) return _effects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_effects);
}

/// What to know before confirming.
 final  List<String> _warnings;
/// What to know before confirming.
@override@JsonKey() List<String> get warnings {
  if (_warnings is EqualUnmodifiableListView) return _warnings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warnings);
}

 final  List<UndoQuestion> _questions;
@override@JsonKey() List<UndoQuestion> get questions {
  if (_questions is EqualUnmodifiableListView) return _questions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_questions);
}

/// Why the undo is not possible, or null when it is.
@override final  String? refusal;

/// Create a copy of StatusUndoPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StatusUndoPlanCopyWith<_StatusUndoPlan> get copyWith => __$StatusUndoPlanCopyWithImpl<_StatusUndoPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StatusUndoPlanToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StatusUndoPlan&&(identical(other.from, from) || other.from == from)&&(identical(other.fromLabel, fromLabel) || other.fromLabel == fromLabel)&&(identical(other.to, to) || other.to == to)&&(identical(other.toLabel, toLabel) || other.toLabel == toLabel)&&const DeepCollectionEquality().equals(other.effects, _effects)&&const DeepCollectionEquality().equals(other.warnings, _warnings)&&const DeepCollectionEquality().equals(other.questions, _questions)&&(identical(other.refusal, refusal) || other.refusal == refusal));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,from,fromLabel,to,toLabel,const DeepCollectionEquality().hash(_effects),const DeepCollectionEquality().hash(_warnings),const DeepCollectionEquality().hash(_questions),refusal);
}

@override
String toString() {
    return 'StatusUndoPlan(from: $from, fromLabel: $fromLabel, to: $to, toLabel: $toLabel, effects: $effects, warnings: $warnings, questions: $questions, refusal: $refusal)';
}


}

/// @nodoc
abstract mixin class _$StatusUndoPlanCopyWith<$Res> implements $StatusUndoPlanCopyWith<$Res> {
  factory _$StatusUndoPlanCopyWith(_StatusUndoPlan value, $Res Function(_StatusUndoPlan) _then) = __$StatusUndoPlanCopyWithImpl;
@override @useResult
$Res call({
 String from,@JsonKey(name: 'from_label') String fromLabel, String? to,@JsonKey(name: 'to_label') String? toLabel, List<String> effects, List<String> warnings, List<UndoQuestion> questions, String? refusal
});




}
/// @nodoc
class __$StatusUndoPlanCopyWithImpl<$Res>
    implements _$StatusUndoPlanCopyWith<$Res> {
  __$StatusUndoPlanCopyWithImpl(this._self, this._then);

  final _StatusUndoPlan _self;
  final $Res Function(_StatusUndoPlan) _then;

/// Create a copy of StatusUndoPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = null,Object? fromLabel = null,Object? to = freezed,Object? toLabel = freezed,Object? effects = null,Object? warnings = null,Object? questions = null,Object? refusal = freezed,}) {
  return _then(_StatusUndoPlan(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,fromLabel: null == fromLabel ? _self.fromLabel : fromLabel // ignore: cast_nullable_to_non_nullable
as String,to: freezed == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String?,toLabel: freezed == toLabel ? _self.toLabel : toLabel // ignore: cast_nullable_to_non_nullable
as String?,effects: null == effects ? _self._effects : effects // ignore: cast_nullable_to_non_nullable
as List<String>,warnings: null == warnings ? _self._warnings : warnings // ignore: cast_nullable_to_non_nullable
as List<String>,questions: null == questions ? _self._questions : questions // ignore: cast_nullable_to_non_nullable
as List<UndoQuestion>,refusal: freezed == refusal ? _self.refusal : refusal // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
