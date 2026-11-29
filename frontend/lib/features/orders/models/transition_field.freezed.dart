// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transition_field.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TransitionField {

/// What the value is sent back as, inside `fields`.
 String get key;@JsonKey(unknownEnumValue: TransitionFieldType.unknown) TransitionFieldType get type;/// The Arabic the server chose. Rendered as-is, like every other label in this app.
 String get label;@JsonKey(name: 'required') bool get isRequired;/// The field takes several values. Only meaningful for kinds that can hold more than one.
 bool get multiple;/// A text field of several lines rather than one.
 bool get multiline;/// A sentence under the field, when the server has something to say about it.
 String? get hint;/// Bounds for [TransitionFieldType.number]. [max] is typically what was ordered of one
/// line — «الناقص من 30*30» can never exceed it — so it travels with the field.
 num? get min; num? get max;/// A [TransitionFieldType.number] that takes whole dinars only — the عربون boxes. The box
/// offers no decimal point, and the server refuses one all the same.
 bool get whole;/// The choices, for the one kind that carries its own — see
/// [TransitionFieldType.paymentMethod]. Empty for every other kind.
 List<TransitionFieldOption> get options;/// The field-and-answer that makes this one mandatory — the sibling of [requiredWith], for
/// a rule that turns on a *particular* answer rather than on any answer at all.
///
/// «الواصل» is optional beside a card and obligatory beside a transfer, and which of the two
/// is decided by a chip on the same screen. Sent down so the day a fourth method starts
/// obliging one, this app follows with no release.
@JsonKey(name: 'required_if') TransitionFieldCondition? get requiredIf;/// What a [TransitionFieldType.file] will accept — the endpoint's own limits, so nothing
/// here restates `config/media.php`.
 List<String> get extensions;@JsonKey(name: 'max_kilobytes') int? get maxKilobytes;/// The key of the field that makes this one mandatory: empty is fine on its own, and
/// refused the moment that other field is answered.
///
/// «طريقة الدفع» is meaningless without an amount and obligatory with one, and neither
/// [isRequired] nor its absence can say that. Sent down so [canSubmit] can hold the same
/// rule the endpoint enforces rather than this app keeping a second copy of it.
@JsonKey(name: 'required_with') String? get requiredWith;/// What the box opens holding — **an answer, not a placeholder.**
///
/// Leaving «نواقص» asks how much of the shortage arrived, and nearly always the answer is
/// all of it: the server fills that in, and agreeing costs a tap. Null on almost every
/// field, because a box that suggests a wrong number is worse than an empty one.
 String? get value;/// What to write on the box when [value] is an id rather than something a person reads.
///
/// «شركة التوصيل» travels as an id, so a form opening on the usual carrier would open on a
/// number nobody recognises. The name comes down beside it and the button says «النورس»
/// without this app fetching the list to learn one word. Both halves or neither: an answer
/// nobody can read is an answer nobody agreed to.
@JsonKey(name: 'value_label') String? get valueLabel;/// When a [TransitionFieldType.confirmation] is asked: the answer to `key` went past
/// `above`. Null on every other kind.
@JsonKey(name: 'confirm_when') TransitionFieldThreshold? get confirmWhen;/// The inks a [TransitionFieldType.printColors] reminder shows. Absent — and so empty — on
/// every other kind.
@JsonKey(fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson) List<PrintColor> get colors;/// The unit the figure is counted in ("kg", "piece"), as the server named it. Null on every
/// status-change field; set on the line management screen.
 String? get unit;/// **Shown, never answered.** The box draws [value] read-only and nothing is sent for it —
/// the server refuses it outright. [lockReason] says why when the lock is a refusal; null
/// when the box simply follows another one.
 bool get locked;@JsonKey(name: 'lock_reason') String? get lockReason;/// The key of the field whose answer this read-only box shows as it changes — the stock
/// quantity of a line stocked in the unit it is sold in is the quantity itself.
 String? get follows;/// The key whose change empties this box: its answer belonged to the old value of that one,
/// so it has to be typed again. The server refuses the old figure beside a moved partner.
@JsonKey(name: 'reset_with') String? get resetWith;
/// Create a copy of TransitionField
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitionFieldCopyWith<TransitionField> get copyWith => _$TransitionFieldCopyWithImpl<TransitionField>(this as TransitionField, _$identity);

  /// Serializes this TransitionField to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransitionField;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitionField&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.isRequired, _this.isRequired) || other.isRequired == _this.isRequired)&&(identical(other.multiple, _this.multiple) || other.multiple == _this.multiple)&&(identical(other.multiline, _this.multiline) || other.multiline == _this.multiline)&&(identical(other.hint, _this.hint) || other.hint == _this.hint)&&(identical(other.min, _this.min) || other.min == _this.min)&&(identical(other.max, _this.max) || other.max == _this.max)&&(identical(other.whole, _this.whole) || other.whole == _this.whole)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.requiredIf, _this.requiredIf) || other.requiredIf == _this.requiredIf)&&const DeepCollectionEquality().equals(other.extensions, _this.extensions)&&(identical(other.maxKilobytes, _this.maxKilobytes) || other.maxKilobytes == _this.maxKilobytes)&&(identical(other.requiredWith, _this.requiredWith) || other.requiredWith == _this.requiredWith)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.valueLabel, _this.valueLabel) || other.valueLabel == _this.valueLabel)&&(identical(other.confirmWhen, _this.confirmWhen) || other.confirmWhen == _this.confirmWhen)&&const DeepCollectionEquality().equals(other.colors, _this.colors)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.locked, _this.locked) || other.locked == _this.locked)&&(identical(other.lockReason, _this.lockReason) || other.lockReason == _this.lockReason)&&(identical(other.follows, _this.follows) || other.follows == _this.follows)&&(identical(other.resetWith, _this.resetWith) || other.resetWith == _this.resetWith));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransitionField;
  return Object.hashAll([runtimeType,_this.key,_this.type,_this.label,_this.isRequired,_this.multiple,_this.multiline,_this.hint,_this.min,_this.max,_this.whole,const DeepCollectionEquality().hash(_this.options),_this.requiredIf,const DeepCollectionEquality().hash(_this.extensions),_this.maxKilobytes,_this.requiredWith,_this.value,_this.valueLabel,_this.confirmWhen,const DeepCollectionEquality().hash(_this.colors),_this.unit,_this.locked,_this.lockReason,_this.follows,_this.resetWith]);
}

@override
String toString() {
  final _this = this as TransitionField;
  return 'TransitionField(key: ${_this.key}, type: ${_this.type}, label: ${_this.label}, isRequired: ${_this.isRequired}, multiple: ${_this.multiple}, multiline: ${_this.multiline}, hint: ${_this.hint}, min: ${_this.min}, max: ${_this.max}, whole: ${_this.whole}, options: ${_this.options}, requiredIf: ${_this.requiredIf}, extensions: ${_this.extensions}, maxKilobytes: ${_this.maxKilobytes}, requiredWith: ${_this.requiredWith}, value: ${_this.value}, valueLabel: ${_this.valueLabel}, confirmWhen: ${_this.confirmWhen}, colors: ${_this.colors}, unit: ${_this.unit}, locked: ${_this.locked}, lockReason: ${_this.lockReason}, follows: ${_this.follows}, resetWith: ${_this.resetWith})';
}


}

/// @nodoc
abstract mixin class $TransitionFieldCopyWith<$Res>  {
  factory $TransitionFieldCopyWith(TransitionField value, $Res Function(TransitionField) _then) = _$TransitionFieldCopyWithImpl;
@useResult
$Res call({
 String key,@JsonKey(unknownEnumValue: TransitionFieldType.unknown) TransitionFieldType type, String label,@JsonKey(name: 'required') bool isRequired, bool multiple, bool multiline, String? hint, num? min, num? max, bool whole, List<TransitionFieldOption> options,@JsonKey(name: 'required_if') TransitionFieldCondition? requiredIf, List<String> extensions,@JsonKey(name: 'max_kilobytes') int? maxKilobytes,@JsonKey(name: 'required_with') String? requiredWith, String? value,@JsonKey(name: 'value_label') String? valueLabel,@JsonKey(name: 'confirm_when') TransitionFieldThreshold? confirmWhen,@JsonKey(fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson) List<PrintColor> colors, String? unit, bool locked,@JsonKey(name: 'lock_reason') String? lockReason, String? follows,@JsonKey(name: 'reset_with') String? resetWith
});


$TransitionFieldConditionCopyWith<$Res>? get requiredIf;$TransitionFieldThresholdCopyWith<$Res>? get confirmWhen;

}
/// @nodoc
class _$TransitionFieldCopyWithImpl<$Res>
    implements $TransitionFieldCopyWith<$Res> {
  _$TransitionFieldCopyWithImpl(this._self, this._then);

  final TransitionField _self;
  final $Res Function(TransitionField) _then;

/// Create a copy of TransitionField
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? type = null,Object? label = null,Object? isRequired = null,Object? multiple = null,Object? multiline = null,Object? hint = freezed,Object? min = freezed,Object? max = freezed,Object? whole = null,Object? options = null,Object? requiredIf = freezed,Object? extensions = null,Object? maxKilobytes = freezed,Object? requiredWith = freezed,Object? value = freezed,Object? valueLabel = freezed,Object? confirmWhen = freezed,Object? colors = null,Object? unit = freezed,Object? locked = null,Object? lockReason = freezed,Object? follows = freezed,Object? resetWith = freezed,}) {
  return _then(TransitionField(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransitionFieldType,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,isRequired: null == isRequired ? _self.isRequired : isRequired // ignore: cast_nullable_to_non_nullable
as bool,multiple: null == multiple ? _self.multiple : multiple // ignore: cast_nullable_to_non_nullable
as bool,multiline: null == multiline ? _self.multiline : multiline // ignore: cast_nullable_to_non_nullable
as bool,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as num?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as num?,whole: null == whole ? _self.whole : whole // ignore: cast_nullable_to_non_nullable
as bool,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<TransitionFieldOption>,requiredIf: freezed == requiredIf ? _self.requiredIf : requiredIf // ignore: cast_nullable_to_non_nullable
as TransitionFieldCondition?,extensions: null == extensions ? _self.extensions : extensions // ignore: cast_nullable_to_non_nullable
as List<String>,maxKilobytes: freezed == maxKilobytes ? _self.maxKilobytes : maxKilobytes // ignore: cast_nullable_to_non_nullable
as int?,requiredWith: freezed == requiredWith ? _self.requiredWith : requiredWith // ignore: cast_nullable_to_non_nullable
as String?,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,valueLabel: freezed == valueLabel ? _self.valueLabel : valueLabel // ignore: cast_nullable_to_non_nullable
as String?,confirmWhen: freezed == confirmWhen ? _self.confirmWhen : confirmWhen // ignore: cast_nullable_to_non_nullable
as TransitionFieldThreshold?,colors: null == colors ? _self.colors : colors // ignore: cast_nullable_to_non_nullable
as List<PrintColor>,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,lockReason: freezed == lockReason ? _self.lockReason : lockReason // ignore: cast_nullable_to_non_nullable
as String?,follows: freezed == follows ? _self.follows : follows // ignore: cast_nullable_to_non_nullable
as String?,resetWith: freezed == resetWith ? _self.resetWith : resetWith // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of TransitionField
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransitionFieldConditionCopyWith<$Res>? get requiredIf {
    if (_self.requiredIf == null) {
    return null;
  }

  return $TransitionFieldConditionCopyWith<$Res>(_self.requiredIf!, (value) {
    return _then(_self.copyWith(requiredIf: value));
  });
}/// Create a copy of TransitionField
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransitionFieldThresholdCopyWith<$Res>? get confirmWhen {
    if (_self.confirmWhen == null) {
    return null;
  }

  return $TransitionFieldThresholdCopyWith<$Res>(_self.confirmWhen!, (value) {
    return _then(_self.copyWith(confirmWhen: value));
  });
}
}


/// Adds pattern-matching-related methods to [TransitionField].
extension TransitionFieldPatterns on TransitionField {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitionField value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitionField() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitionField value)  $default,){
final _that = this;
switch (_that) {
case _TransitionField():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitionField value)?  $default,){
final _that = this;
switch (_that) {
case _TransitionField() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key, @JsonKey(unknownEnumValue: TransitionFieldType.unknown)  TransitionFieldType type,  String label, @JsonKey(name: 'required')  bool isRequired,  bool multiple,  bool multiline,  String? hint,  num? min,  num? max,  bool whole,  List<TransitionFieldOption> options, @JsonKey(name: 'required_if')  TransitionFieldCondition? requiredIf,  List<String> extensions, @JsonKey(name: 'max_kilobytes')  int? maxKilobytes, @JsonKey(name: 'required_with')  String? requiredWith,  String? value, @JsonKey(name: 'value_label')  String? valueLabel, @JsonKey(name: 'confirm_when')  TransitionFieldThreshold? confirmWhen, @JsonKey(fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson)  List<PrintColor> colors,  String? unit,  bool locked, @JsonKey(name: 'lock_reason')  String? lockReason,  String? follows, @JsonKey(name: 'reset_with')  String? resetWith)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitionField() when $default != null:
return $default(_that.key,_that.type,_that.label,_that.isRequired,_that.multiple,_that.multiline,_that.hint,_that.min,_that.max,_that.whole,_that.options,_that.requiredIf,_that.extensions,_that.maxKilobytes,_that.requiredWith,_that.value,_that.valueLabel,_that.confirmWhen,_that.colors,_that.unit,_that.locked,_that.lockReason,_that.follows,_that.resetWith);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key, @JsonKey(unknownEnumValue: TransitionFieldType.unknown)  TransitionFieldType type,  String label, @JsonKey(name: 'required')  bool isRequired,  bool multiple,  bool multiline,  String? hint,  num? min,  num? max,  bool whole,  List<TransitionFieldOption> options, @JsonKey(name: 'required_if')  TransitionFieldCondition? requiredIf,  List<String> extensions, @JsonKey(name: 'max_kilobytes')  int? maxKilobytes, @JsonKey(name: 'required_with')  String? requiredWith,  String? value, @JsonKey(name: 'value_label')  String? valueLabel, @JsonKey(name: 'confirm_when')  TransitionFieldThreshold? confirmWhen, @JsonKey(fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson)  List<PrintColor> colors,  String? unit,  bool locked, @JsonKey(name: 'lock_reason')  String? lockReason,  String? follows, @JsonKey(name: 'reset_with')  String? resetWith)  $default,) {final _that = this;
switch (_that) {
case _TransitionField():
return $default(_that.key,_that.type,_that.label,_that.isRequired,_that.multiple,_that.multiline,_that.hint,_that.min,_that.max,_that.whole,_that.options,_that.requiredIf,_that.extensions,_that.maxKilobytes,_that.requiredWith,_that.value,_that.valueLabel,_that.confirmWhen,_that.colors,_that.unit,_that.locked,_that.lockReason,_that.follows,_that.resetWith);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key, @JsonKey(unknownEnumValue: TransitionFieldType.unknown)  TransitionFieldType type,  String label, @JsonKey(name: 'required')  bool isRequired,  bool multiple,  bool multiline,  String? hint,  num? min,  num? max,  bool whole,  List<TransitionFieldOption> options, @JsonKey(name: 'required_if')  TransitionFieldCondition? requiredIf,  List<String> extensions, @JsonKey(name: 'max_kilobytes')  int? maxKilobytes, @JsonKey(name: 'required_with')  String? requiredWith,  String? value, @JsonKey(name: 'value_label')  String? valueLabel, @JsonKey(name: 'confirm_when')  TransitionFieldThreshold? confirmWhen, @JsonKey(fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson)  List<PrintColor> colors,  String? unit,  bool locked, @JsonKey(name: 'lock_reason')  String? lockReason,  String? follows, @JsonKey(name: 'reset_with')  String? resetWith)?  $default,) {final _that = this;
switch (_that) {
case _TransitionField() when $default != null:
return $default(_that.key,_that.type,_that.label,_that.isRequired,_that.multiple,_that.multiline,_that.hint,_that.min,_that.max,_that.whole,_that.options,_that.requiredIf,_that.extensions,_that.maxKilobytes,_that.requiredWith,_that.value,_that.valueLabel,_that.confirmWhen,_that.colors,_that.unit,_that.locked,_that.lockReason,_that.follows,_that.resetWith);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransitionField extends TransitionField {
  const _TransitionField({required this.key, @JsonKey(unknownEnumValue: TransitionFieldType.unknown) required this.type, required this.label, @JsonKey(name: 'required') this.isRequired = false, this.multiple = false, this.multiline = false, this.hint, this.min, this.max, this.whole = false,  List<TransitionFieldOption> options = const <TransitionFieldOption>[], @JsonKey(name: 'required_if') this.requiredIf,  List<String> extensions = const <String>[], @JsonKey(name: 'max_kilobytes') this.maxKilobytes, @JsonKey(name: 'required_with') this.requiredWith, this.value, @JsonKey(name: 'value_label') this.valueLabel, @JsonKey(name: 'confirm_when') this.confirmWhen, @JsonKey(fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson)  List<PrintColor> colors = const <PrintColor>[], this.unit, this.locked = false, @JsonKey(name: 'lock_reason') this.lockReason, this.follows, @JsonKey(name: 'reset_with') this.resetWith}): _options = options,_extensions = extensions,_colors = colors,super._();
  factory _TransitionField.fromJson(Map<String, dynamic> json) => _$TransitionFieldFromJson(json);

/// What the value is sent back as, inside `fields`.
@override final  String key;
@override@JsonKey(unknownEnumValue: TransitionFieldType.unknown) final  TransitionFieldType type;
/// The Arabic the server chose. Rendered as-is, like every other label in this app.
@override final  String label;
@override@JsonKey(name: 'required') final  bool isRequired;
/// The field takes several values. Only meaningful for kinds that can hold more than one.
@override@JsonKey() final  bool multiple;
/// A text field of several lines rather than one.
@override@JsonKey() final  bool multiline;
/// A sentence under the field, when the server has something to say about it.
@override final  String? hint;
/// Bounds for [TransitionFieldType.number]. [max] is typically what was ordered of one
/// line — «الناقص من 30*30» can never exceed it — so it travels with the field.
@override final  num? min;
@override final  num? max;
/// A [TransitionFieldType.number] that takes whole dinars only — the عربون boxes. The box
/// offers no decimal point, and the server refuses one all the same.
@override@JsonKey() final  bool whole;
/// The choices, for the one kind that carries its own — see
/// [TransitionFieldType.paymentMethod]. Empty for every other kind.
 final  List<TransitionFieldOption> _options;
/// The choices, for the one kind that carries its own — see
/// [TransitionFieldType.paymentMethod]. Empty for every other kind.
@override@JsonKey() List<TransitionFieldOption> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

/// The field-and-answer that makes this one mandatory — the sibling of [requiredWith], for
/// a rule that turns on a *particular* answer rather than on any answer at all.
///
/// «الواصل» is optional beside a card and obligatory beside a transfer, and which of the two
/// is decided by a chip on the same screen. Sent down so the day a fourth method starts
/// obliging one, this app follows with no release.
@override@JsonKey(name: 'required_if') final  TransitionFieldCondition? requiredIf;
/// What a [TransitionFieldType.file] will accept — the endpoint's own limits, so nothing
/// here restates `config/media.php`.
 final  List<String> _extensions;
/// What a [TransitionFieldType.file] will accept — the endpoint's own limits, so nothing
/// here restates `config/media.php`.
@override@JsonKey() List<String> get extensions {
  if (_extensions is EqualUnmodifiableListView) return _extensions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_extensions);
}

@override@JsonKey(name: 'max_kilobytes') final  int? maxKilobytes;
/// The key of the field that makes this one mandatory: empty is fine on its own, and
/// refused the moment that other field is answered.
///
/// «طريقة الدفع» is meaningless without an amount and obligatory with one, and neither
/// [isRequired] nor its absence can say that. Sent down so [canSubmit] can hold the same
/// rule the endpoint enforces rather than this app keeping a second copy of it.
@override@JsonKey(name: 'required_with') final  String? requiredWith;
/// What the box opens holding — **an answer, not a placeholder.**
///
/// Leaving «نواقص» asks how much of the shortage arrived, and nearly always the answer is
/// all of it: the server fills that in, and agreeing costs a tap. Null on almost every
/// field, because a box that suggests a wrong number is worse than an empty one.
@override final  String? value;
/// What to write on the box when [value] is an id rather than something a person reads.
///
/// «شركة التوصيل» travels as an id, so a form opening on the usual carrier would open on a
/// number nobody recognises. The name comes down beside it and the button says «النورس»
/// without this app fetching the list to learn one word. Both halves or neither: an answer
/// nobody can read is an answer nobody agreed to.
@override@JsonKey(name: 'value_label') final  String? valueLabel;
/// When a [TransitionFieldType.confirmation] is asked: the answer to `key` went past
/// `above`. Null on every other kind.
@override@JsonKey(name: 'confirm_when') final  TransitionFieldThreshold? confirmWhen;
/// The inks a [TransitionFieldType.printColors] reminder shows. Absent — and so empty — on
/// every other kind.
 final  List<PrintColor> _colors;
/// The inks a [TransitionFieldType.printColors] reminder shows. Absent — and so empty — on
/// every other kind.
@override@JsonKey(fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson) List<PrintColor> get colors {
  if (_colors is EqualUnmodifiableListView) return _colors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colors);
}

/// The unit the figure is counted in ("kg", "piece"), as the server named it. Null on every
/// status-change field; set on the line management screen.
@override final  String? unit;
/// **Shown, never answered.** The box draws [value] read-only and nothing is sent for it —
/// the server refuses it outright. [lockReason] says why when the lock is a refusal; null
/// when the box simply follows another one.
@override@JsonKey() final  bool locked;
@override@JsonKey(name: 'lock_reason') final  String? lockReason;
/// The key of the field whose answer this read-only box shows as it changes — the stock
/// quantity of a line stocked in the unit it is sold in is the quantity itself.
@override final  String? follows;
/// The key whose change empties this box: its answer belonged to the old value of that one,
/// so it has to be typed again. The server refuses the old figure beside a moved partner.
@override@JsonKey(name: 'reset_with') final  String? resetWith;

/// Create a copy of TransitionField
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitionFieldCopyWith<_TransitionField> get copyWith => __$TransitionFieldCopyWithImpl<_TransitionField>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransitionFieldToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitionField&&(identical(other.key, key) || other.key == key)&&(identical(other.type, type) || other.type == type)&&(identical(other.label, label) || other.label == label)&&(identical(other.isRequired, isRequired) || other.isRequired == isRequired)&&(identical(other.multiple, multiple) || other.multiple == multiple)&&(identical(other.multiline, multiline) || other.multiline == multiline)&&(identical(other.hint, hint) || other.hint == hint)&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max)&&(identical(other.whole, whole) || other.whole == whole)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.requiredIf, requiredIf) || other.requiredIf == requiredIf)&&const DeepCollectionEquality().equals(other.extensions, _extensions)&&(identical(other.maxKilobytes, maxKilobytes) || other.maxKilobytes == maxKilobytes)&&(identical(other.requiredWith, requiredWith) || other.requiredWith == requiredWith)&&(identical(other.value, value) || other.value == value)&&(identical(other.valueLabel, valueLabel) || other.valueLabel == valueLabel)&&(identical(other.confirmWhen, confirmWhen) || other.confirmWhen == confirmWhen)&&const DeepCollectionEquality().equals(other.colors, _colors)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.locked, locked) || other.locked == locked)&&(identical(other.lockReason, lockReason) || other.lockReason == lockReason)&&(identical(other.follows, follows) || other.follows == follows)&&(identical(other.resetWith, resetWith) || other.resetWith == resetWith));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,key,type,label,isRequired,multiple,multiline,hint,min,max,whole,const DeepCollectionEquality().hash(_options),requiredIf,const DeepCollectionEquality().hash(_extensions),maxKilobytes,requiredWith,value,valueLabel,confirmWhen,const DeepCollectionEquality().hash(_colors),unit,locked,lockReason,follows,resetWith]);
}

@override
String toString() {
    return 'TransitionField(key: $key, type: $type, label: $label, isRequired: $isRequired, multiple: $multiple, multiline: $multiline, hint: $hint, min: $min, max: $max, whole: $whole, options: $options, requiredIf: $requiredIf, extensions: $extensions, maxKilobytes: $maxKilobytes, requiredWith: $requiredWith, value: $value, valueLabel: $valueLabel, confirmWhen: $confirmWhen, colors: $colors, unit: $unit, locked: $locked, lockReason: $lockReason, follows: $follows, resetWith: $resetWith)';
}


}

/// @nodoc
abstract mixin class _$TransitionFieldCopyWith<$Res> implements $TransitionFieldCopyWith<$Res> {
  factory _$TransitionFieldCopyWith(_TransitionField value, $Res Function(_TransitionField) _then) = __$TransitionFieldCopyWithImpl;
@override @useResult
$Res call({
 String key,@JsonKey(unknownEnumValue: TransitionFieldType.unknown) TransitionFieldType type, String label,@JsonKey(name: 'required') bool isRequired, bool multiple, bool multiline, String? hint, num? min, num? max, bool whole, List<TransitionFieldOption> options,@JsonKey(name: 'required_if') TransitionFieldCondition? requiredIf, List<String> extensions,@JsonKey(name: 'max_kilobytes') int? maxKilobytes,@JsonKey(name: 'required_with') String? requiredWith, String? value,@JsonKey(name: 'value_label') String? valueLabel,@JsonKey(name: 'confirm_when') TransitionFieldThreshold? confirmWhen,@JsonKey(fromJson: PrintColor.listFromJson, toJson: PrintColor.listToJson) List<PrintColor> colors, String? unit, bool locked,@JsonKey(name: 'lock_reason') String? lockReason, String? follows,@JsonKey(name: 'reset_with') String? resetWith
});


@override $TransitionFieldConditionCopyWith<$Res>? get requiredIf;@override $TransitionFieldThresholdCopyWith<$Res>? get confirmWhen;

}
/// @nodoc
class __$TransitionFieldCopyWithImpl<$Res>
    implements _$TransitionFieldCopyWith<$Res> {
  __$TransitionFieldCopyWithImpl(this._self, this._then);

  final _TransitionField _self;
  final $Res Function(_TransitionField) _then;

/// Create a copy of TransitionField
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? type = null,Object? label = null,Object? isRequired = null,Object? multiple = null,Object? multiline = null,Object? hint = freezed,Object? min = freezed,Object? max = freezed,Object? whole = null,Object? options = null,Object? requiredIf = freezed,Object? extensions = null,Object? maxKilobytes = freezed,Object? requiredWith = freezed,Object? value = freezed,Object? valueLabel = freezed,Object? confirmWhen = freezed,Object? colors = null,Object? unit = freezed,Object? locked = null,Object? lockReason = freezed,Object? follows = freezed,Object? resetWith = freezed,}) {
  return _then(_TransitionField(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as TransitionFieldType,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,isRequired: null == isRequired ? _self.isRequired : isRequired // ignore: cast_nullable_to_non_nullable
as bool,multiple: null == multiple ? _self.multiple : multiple // ignore: cast_nullable_to_non_nullable
as bool,multiline: null == multiline ? _self.multiline : multiline // ignore: cast_nullable_to_non_nullable
as bool,hint: freezed == hint ? _self.hint : hint // ignore: cast_nullable_to_non_nullable
as String?,min: freezed == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as num?,max: freezed == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as num?,whole: null == whole ? _self.whole : whole // ignore: cast_nullable_to_non_nullable
as bool,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<TransitionFieldOption>,requiredIf: freezed == requiredIf ? _self.requiredIf : requiredIf // ignore: cast_nullable_to_non_nullable
as TransitionFieldCondition?,extensions: null == extensions ? _self._extensions : extensions // ignore: cast_nullable_to_non_nullable
as List<String>,maxKilobytes: freezed == maxKilobytes ? _self.maxKilobytes : maxKilobytes // ignore: cast_nullable_to_non_nullable
as int?,requiredWith: freezed == requiredWith ? _self.requiredWith : requiredWith // ignore: cast_nullable_to_non_nullable
as String?,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,valueLabel: freezed == valueLabel ? _self.valueLabel : valueLabel // ignore: cast_nullable_to_non_nullable
as String?,confirmWhen: freezed == confirmWhen ? _self.confirmWhen : confirmWhen // ignore: cast_nullable_to_non_nullable
as TransitionFieldThreshold?,colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<PrintColor>,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,lockReason: freezed == lockReason ? _self.lockReason : lockReason // ignore: cast_nullable_to_non_nullable
as String?,follows: freezed == follows ? _self.follows : follows // ignore: cast_nullable_to_non_nullable
as String?,resetWith: freezed == resetWith ? _self.resetWith : resetWith // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of TransitionField
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransitionFieldConditionCopyWith<$Res>? get requiredIf {
    if (_self.requiredIf == null) {
    return null;
  }

  return $TransitionFieldConditionCopyWith<$Res>(_self.requiredIf!, (value) {
    return _then(_self.copyWith(requiredIf: value));
  });
}/// Create a copy of TransitionField
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TransitionFieldThresholdCopyWith<$Res>? get confirmWhen {
    if (_self.confirmWhen == null) {
    return null;
  }

  return $TransitionFieldThresholdCopyWith<$Res>(_self.confirmWhen!, (value) {
    return _then(_self.copyWith(confirmWhen: value));
  });
}
}


/// @nodoc
mixin _$TransitionFieldCondition {

 String get key; String get value;
/// Create a copy of TransitionFieldCondition
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitionFieldConditionCopyWith<TransitionFieldCondition> get copyWith => _$TransitionFieldConditionCopyWithImpl<TransitionFieldCondition>(this as TransitionFieldCondition, _$identity);

  /// Serializes this TransitionFieldCondition to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransitionFieldCondition;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitionFieldCondition&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.value, _this.value) || other.value == _this.value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransitionFieldCondition;
  return Object.hash(runtimeType,_this.key,_this.value);
}

@override
String toString() {
  final _this = this as TransitionFieldCondition;
  return 'TransitionFieldCondition(key: ${_this.key}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $TransitionFieldConditionCopyWith<$Res>  {
  factory $TransitionFieldConditionCopyWith(TransitionFieldCondition value, $Res Function(TransitionFieldCondition) _then) = _$TransitionFieldConditionCopyWithImpl;
@useResult
$Res call({
 String key, String value
});




}
/// @nodoc
class _$TransitionFieldConditionCopyWithImpl<$Res>
    implements $TransitionFieldConditionCopyWith<$Res> {
  _$TransitionFieldConditionCopyWithImpl(this._self, this._then);

  final TransitionFieldCondition _self;
  final $Res Function(TransitionFieldCondition) _then;

/// Create a copy of TransitionFieldCondition
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? value = null,}) {
  return _then(TransitionFieldCondition(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitionFieldCondition].
extension TransitionFieldConditionPatterns on TransitionFieldCondition {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitionFieldCondition value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitionFieldCondition() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitionFieldCondition value)  $default,){
final _that = this;
switch (_that) {
case _TransitionFieldCondition():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitionFieldCondition value)?  $default,){
final _that = this;
switch (_that) {
case _TransitionFieldCondition() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitionFieldCondition() when $default != null:
return $default(_that.key,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String value)  $default,) {final _that = this;
switch (_that) {
case _TransitionFieldCondition():
return $default(_that.key,_that.value);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String value)?  $default,) {final _that = this;
switch (_that) {
case _TransitionFieldCondition() when $default != null:
return $default(_that.key,_that.value);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransitionFieldCondition implements TransitionFieldCondition {
  const _TransitionFieldCondition({required this.key, required this.value});
  factory _TransitionFieldCondition.fromJson(Map<String, dynamic> json) => _$TransitionFieldConditionFromJson(json);

@override final  String key;
@override final  String value;

/// Create a copy of TransitionFieldCondition
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitionFieldConditionCopyWith<_TransitionFieldCondition> get copyWith => __$TransitionFieldConditionCopyWithImpl<_TransitionFieldCondition>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransitionFieldConditionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitionFieldCondition&&(identical(other.key, key) || other.key == key)&&(identical(other.value, value) || other.value == value));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,value);
}

@override
String toString() {
    return 'TransitionFieldCondition(key: $key, value: $value)';
}


}

/// @nodoc
abstract mixin class _$TransitionFieldConditionCopyWith<$Res> implements $TransitionFieldConditionCopyWith<$Res> {
  factory _$TransitionFieldConditionCopyWith(_TransitionFieldCondition value, $Res Function(_TransitionFieldCondition) _then) = __$TransitionFieldConditionCopyWithImpl;
@override @useResult
$Res call({
 String key, String value
});




}
/// @nodoc
class __$TransitionFieldConditionCopyWithImpl<$Res>
    implements _$TransitionFieldConditionCopyWith<$Res> {
  __$TransitionFieldConditionCopyWithImpl(this._self, this._then);

  final _TransitionFieldCondition _self;
  final $Res Function(_TransitionFieldCondition) _then;

/// Create a copy of TransitionFieldCondition
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? value = null,}) {
  return _then(_TransitionFieldCondition(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TransitionFieldThreshold {

 String get key; String get above;
/// Create a copy of TransitionFieldThreshold
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitionFieldThresholdCopyWith<TransitionFieldThreshold> get copyWith => _$TransitionFieldThresholdCopyWithImpl<TransitionFieldThreshold>(this as TransitionFieldThreshold, _$identity);

  /// Serializes this TransitionFieldThreshold to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransitionFieldThreshold;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitionFieldThreshold&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.above, _this.above) || other.above == _this.above));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransitionFieldThreshold;
  return Object.hash(runtimeType,_this.key,_this.above);
}

@override
String toString() {
  final _this = this as TransitionFieldThreshold;
  return 'TransitionFieldThreshold(key: ${_this.key}, above: ${_this.above})';
}


}

/// @nodoc
abstract mixin class $TransitionFieldThresholdCopyWith<$Res>  {
  factory $TransitionFieldThresholdCopyWith(TransitionFieldThreshold value, $Res Function(TransitionFieldThreshold) _then) = _$TransitionFieldThresholdCopyWithImpl;
@useResult
$Res call({
 String key, String above
});




}
/// @nodoc
class _$TransitionFieldThresholdCopyWithImpl<$Res>
    implements $TransitionFieldThresholdCopyWith<$Res> {
  _$TransitionFieldThresholdCopyWithImpl(this._self, this._then);

  final TransitionFieldThreshold _self;
  final $Res Function(TransitionFieldThreshold) _then;

/// Create a copy of TransitionFieldThreshold
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? above = null,}) {
  return _then(TransitionFieldThreshold(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,above: null == above ? _self.above : above // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitionFieldThreshold].
extension TransitionFieldThresholdPatterns on TransitionFieldThreshold {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitionFieldThreshold value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitionFieldThreshold() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitionFieldThreshold value)  $default,){
final _that = this;
switch (_that) {
case _TransitionFieldThreshold():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitionFieldThreshold value)?  $default,){
final _that = this;
switch (_that) {
case _TransitionFieldThreshold() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String above)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TransitionFieldThreshold() when $default != null:
return $default(_that.key,_that.above);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String above)  $default,) {final _that = this;
switch (_that) {
case _TransitionFieldThreshold():
return $default(_that.key,_that.above);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String above)?  $default,) {final _that = this;
switch (_that) {
case _TransitionFieldThreshold() when $default != null:
return $default(_that.key,_that.above);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransitionFieldThreshold implements TransitionFieldThreshold {
  const _TransitionFieldThreshold({required this.key, required this.above});
  factory _TransitionFieldThreshold.fromJson(Map<String, dynamic> json) => _$TransitionFieldThresholdFromJson(json);

@override final  String key;
@override final  String above;

/// Create a copy of TransitionFieldThreshold
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitionFieldThresholdCopyWith<_TransitionFieldThreshold> get copyWith => __$TransitionFieldThresholdCopyWithImpl<_TransitionFieldThreshold>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransitionFieldThresholdToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitionFieldThreshold&&(identical(other.key, key) || other.key == key)&&(identical(other.above, above) || other.above == above));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,key,above);
}

@override
String toString() {
    return 'TransitionFieldThreshold(key: $key, above: $above)';
}


}

/// @nodoc
abstract mixin class _$TransitionFieldThresholdCopyWith<$Res> implements $TransitionFieldThresholdCopyWith<$Res> {
  factory _$TransitionFieldThresholdCopyWith(_TransitionFieldThreshold value, $Res Function(_TransitionFieldThreshold) _then) = __$TransitionFieldThresholdCopyWithImpl;
@override @useResult
$Res call({
 String key, String above
});




}
/// @nodoc
class __$TransitionFieldThresholdCopyWithImpl<$Res>
    implements _$TransitionFieldThresholdCopyWith<$Res> {
  __$TransitionFieldThresholdCopyWithImpl(this._self, this._then);

  final _TransitionFieldThreshold _self;
  final $Res Function(_TransitionFieldThreshold) _then;

/// Create a copy of TransitionFieldThreshold
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? above = null,}) {
  return _then(_TransitionFieldThreshold(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,above: null == above ? _self.above : above // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TransitionFieldOption {

 String get value; String get label;
/// Create a copy of TransitionFieldOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TransitionFieldOptionCopyWith<TransitionFieldOption> get copyWith => _$TransitionFieldOptionCopyWithImpl<TransitionFieldOption>(this as TransitionFieldOption, _$identity);

  /// Serializes this TransitionFieldOption to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TransitionFieldOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TransitionFieldOption&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.label, _this.label) || other.label == _this.label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TransitionFieldOption;
  return Object.hash(runtimeType,_this.value,_this.label);
}

@override
String toString() {
  final _this = this as TransitionFieldOption;
  return 'TransitionFieldOption(value: ${_this.value}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $TransitionFieldOptionCopyWith<$Res>  {
  factory $TransitionFieldOptionCopyWith(TransitionFieldOption value, $Res Function(TransitionFieldOption) _then) = _$TransitionFieldOptionCopyWithImpl;
@useResult
$Res call({
 String value, String label
});




}
/// @nodoc
class _$TransitionFieldOptionCopyWithImpl<$Res>
    implements $TransitionFieldOptionCopyWith<$Res> {
  _$TransitionFieldOptionCopyWithImpl(this._self, this._then);

  final TransitionFieldOption _self;
  final $Res Function(TransitionFieldOption) _then;

/// Create a copy of TransitionFieldOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? label = null,}) {
  return _then(TransitionFieldOption(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TransitionFieldOption].
extension TransitionFieldOptionPatterns on TransitionFieldOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TransitionFieldOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TransitionFieldOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TransitionFieldOption value)  $default,){
final _that = this;
switch (_that) {
case _TransitionFieldOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TransitionFieldOption value)?  $default,){
final _that = this;
switch (_that) {
case _TransitionFieldOption() when $default != null:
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
case _TransitionFieldOption() when $default != null:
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
case _TransitionFieldOption():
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
case _TransitionFieldOption() when $default != null:
return $default(_that.value,_that.label);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TransitionFieldOption implements TransitionFieldOption {
  const _TransitionFieldOption({required this.value, required this.label});
  factory _TransitionFieldOption.fromJson(Map<String, dynamic> json) => _$TransitionFieldOptionFromJson(json);

@override final  String value;
@override final  String label;

/// Create a copy of TransitionFieldOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TransitionFieldOptionCopyWith<_TransitionFieldOption> get copyWith => __$TransitionFieldOptionCopyWithImpl<_TransitionFieldOption>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TransitionFieldOptionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TransitionFieldOption&&(identical(other.value, value) || other.value == value)&&(identical(other.label, label) || other.label == label));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,value,label);
}

@override
String toString() {
    return 'TransitionFieldOption(value: $value, label: $label)';
}


}

/// @nodoc
abstract mixin class _$TransitionFieldOptionCopyWith<$Res> implements $TransitionFieldOptionCopyWith<$Res> {
  factory _$TransitionFieldOptionCopyWith(_TransitionFieldOption value, $Res Function(_TransitionFieldOption) _then) = __$TransitionFieldOptionCopyWithImpl;
@override @useResult
$Res call({
 String value, String label
});




}
/// @nodoc
class __$TransitionFieldOptionCopyWithImpl<$Res>
    implements _$TransitionFieldOptionCopyWith<$Res> {
  __$TransitionFieldOptionCopyWithImpl(this._self, this._then);

  final _TransitionFieldOption _self;
  final $Res Function(_TransitionFieldOption) _then;

/// Create a copy of TransitionFieldOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? label = null,}) {
  return _then(_TransitionFieldOption(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
