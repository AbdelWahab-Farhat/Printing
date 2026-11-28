// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'line_management.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LineManagement {

/// Whether the screen opens at all. When false, [reason] says why and every box is locked.
 bool get available; String? get reason;/// A fingerprint of this description, sent back with a save so the server can refuse one
/// built on a screen that is no longer the order.
 String get version; List<ManagedLine> get lines;/// Sentences for the whole screen — "the price follows the quantity", "the order is with the carrier…". Read,
/// never answered.
 List<TransitionField> get notices;
/// Create a copy of LineManagement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LineManagementCopyWith<LineManagement> get copyWith => _$LineManagementCopyWithImpl<LineManagement>(this as LineManagement, _$identity);

  /// Serializes this LineManagement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LineManagement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LineManagement&&(identical(other.available, _this.available) || other.available == _this.available)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.version, _this.version) || other.version == _this.version)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&const DeepCollectionEquality().equals(other.notices, _this.notices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LineManagement;
  return Object.hash(runtimeType,_this.available,_this.reason,_this.version,const DeepCollectionEquality().hash(_this.lines),const DeepCollectionEquality().hash(_this.notices));
}

@override
String toString() {
  final _this = this as LineManagement;
  return 'LineManagement(available: ${_this.available}, reason: ${_this.reason}, version: ${_this.version}, lines: ${_this.lines}, notices: ${_this.notices})';
}


}

/// @nodoc
abstract mixin class $LineManagementCopyWith<$Res>  {
  factory $LineManagementCopyWith(LineManagement value, $Res Function(LineManagement) _then) = _$LineManagementCopyWithImpl;
@useResult
$Res call({
 bool available, String? reason, String version, List<ManagedLine> lines, List<TransitionField> notices
});




}
/// @nodoc
class _$LineManagementCopyWithImpl<$Res>
    implements $LineManagementCopyWith<$Res> {
  _$LineManagementCopyWithImpl(this._self, this._then);

  final LineManagement _self;
  final $Res Function(LineManagement) _then;

/// Create a copy of LineManagement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? available = null,Object? reason = freezed,Object? version = null,Object? lines = null,Object? notices = null,}) {
  return _then(LineManagement(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<ManagedLine>,notices: null == notices ? _self.notices : notices // ignore: cast_nullable_to_non_nullable
as List<TransitionField>,
  ));
}

}


/// Adds pattern-matching-related methods to [LineManagement].
extension LineManagementPatterns on LineManagement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LineManagement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LineManagement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LineManagement value)  $default,){
final _that = this;
switch (_that) {
case _LineManagement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LineManagement value)?  $default,){
final _that = this;
switch (_that) {
case _LineManagement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool available,  String? reason,  String version,  List<ManagedLine> lines,  List<TransitionField> notices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LineManagement() when $default != null:
return $default(_that.available,_that.reason,_that.version,_that.lines,_that.notices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool available,  String? reason,  String version,  List<ManagedLine> lines,  List<TransitionField> notices)  $default,) {final _that = this;
switch (_that) {
case _LineManagement():
return $default(_that.available,_that.reason,_that.version,_that.lines,_that.notices);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool available,  String? reason,  String version,  List<ManagedLine> lines,  List<TransitionField> notices)?  $default,) {final _that = this;
switch (_that) {
case _LineManagement() when $default != null:
return $default(_that.available,_that.reason,_that.version,_that.lines,_that.notices);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LineManagement extends LineManagement {
  const _LineManagement({this.available = false, this.reason, this.version = '',  List<ManagedLine> lines = const <ManagedLine>[],  List<TransitionField> notices = const <TransitionField>[]}): _lines = lines,_notices = notices,super._();
  factory _LineManagement.fromJson(Map<String, dynamic> json) => _$LineManagementFromJson(json);

/// Whether the screen opens at all. When false, [reason] says why and every box is locked.
@override@JsonKey() final  bool available;
@override final  String? reason;
/// A fingerprint of this description, sent back with a save so the server can refuse one
/// built on a screen that is no longer the order.
@override@JsonKey() final  String version;
 final  List<ManagedLine> _lines;
@override@JsonKey() List<ManagedLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

/// Sentences for the whole screen — "the price follows the quantity", "the order is with the carrier…". Read,
/// never answered.
 final  List<TransitionField> _notices;
/// Sentences for the whole screen — "the price follows the quantity", "the order is with the carrier…". Read,
/// never answered.
@override@JsonKey() List<TransitionField> get notices {
  if (_notices is EqualUnmodifiableListView) return _notices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notices);
}


/// Create a copy of LineManagement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LineManagementCopyWith<_LineManagement> get copyWith => __$LineManagementCopyWithImpl<_LineManagement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LineManagementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LineManagement&&(identical(other.available, available) || other.available == available)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.lines, _lines)&&const DeepCollectionEquality().equals(other.notices, _notices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,available,reason,version,const DeepCollectionEquality().hash(_lines),const DeepCollectionEquality().hash(_notices));
}

@override
String toString() {
    return 'LineManagement(available: $available, reason: $reason, version: $version, lines: $lines, notices: $notices)';
}


}

/// @nodoc
abstract mixin class _$LineManagementCopyWith<$Res> implements $LineManagementCopyWith<$Res> {
  factory _$LineManagementCopyWith(_LineManagement value, $Res Function(_LineManagement) _then) = __$LineManagementCopyWithImpl;
@override @useResult
$Res call({
 bool available, String? reason, String version, List<ManagedLine> lines, List<TransitionField> notices
});




}
/// @nodoc
class __$LineManagementCopyWithImpl<$Res>
    implements _$LineManagementCopyWith<$Res> {
  __$LineManagementCopyWithImpl(this._self, this._then);

  final _LineManagement _self;
  final $Res Function(_LineManagement) _then;

/// Create a copy of LineManagement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? available = null,Object? reason = freezed,Object? version = null,Object? lines = null,Object? notices = null,}) {
  return _then(_LineManagement(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<ManagedLine>,notices: null == notices ? _self._notices : notices // ignore: cast_nullable_to_non_nullable
as List<TransitionField>,
  ));
}


}


/// @nodoc
mixin _$ManagedLine {

 int get id; String get title;/// Shown, never sent — the price follows the quantity on the server.
@JsonKey(name: 'unit_price') String? get unitPrice;@JsonKey(name: 'line_total') String? get lineTotal; List<TransitionField> get fields;
/// Create a copy of ManagedLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ManagedLineCopyWith<ManagedLine> get copyWith => _$ManagedLineCopyWithImpl<ManagedLine>(this as ManagedLine, _$identity);

  /// Serializes this ManagedLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ManagedLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ManagedLine&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice)&&(identical(other.lineTotal, _this.lineTotal) || other.lineTotal == _this.lineTotal)&&const DeepCollectionEquality().equals(other.fields, _this.fields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ManagedLine;
  return Object.hash(runtimeType,_this.id,_this.title,_this.unitPrice,_this.lineTotal,const DeepCollectionEquality().hash(_this.fields));
}

@override
String toString() {
  final _this = this as ManagedLine;
  return 'ManagedLine(id: ${_this.id}, title: ${_this.title}, unitPrice: ${_this.unitPrice}, lineTotal: ${_this.lineTotal}, fields: ${_this.fields})';
}


}

/// @nodoc
abstract mixin class $ManagedLineCopyWith<$Res>  {
  factory $ManagedLineCopyWith(ManagedLine value, $Res Function(ManagedLine) _then) = _$ManagedLineCopyWithImpl;
@useResult
$Res call({
 int id, String title,@JsonKey(name: 'unit_price') String? unitPrice,@JsonKey(name: 'line_total') String? lineTotal, List<TransitionField> fields
});




}
/// @nodoc
class _$ManagedLineCopyWithImpl<$Res>
    implements $ManagedLineCopyWith<$Res> {
  _$ManagedLineCopyWithImpl(this._self, this._then);

  final ManagedLine _self;
  final $Res Function(ManagedLine) _then;

/// Create a copy of ManagedLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? unitPrice = freezed,Object? lineTotal = freezed,Object? fields = null,}) {
  return _then(ManagedLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String?,lineTotal: freezed == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as String?,fields: null == fields ? _self.fields : fields // ignore: cast_nullable_to_non_nullable
as List<TransitionField>,
  ));
}

}


/// Adds pattern-matching-related methods to [ManagedLine].
extension ManagedLinePatterns on ManagedLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ManagedLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ManagedLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ManagedLine value)  $default,){
final _that = this;
switch (_that) {
case _ManagedLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ManagedLine value)?  $default,){
final _that = this;
switch (_that) {
case _ManagedLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title, @JsonKey(name: 'unit_price')  String? unitPrice, @JsonKey(name: 'line_total')  String? lineTotal,  List<TransitionField> fields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ManagedLine() when $default != null:
return $default(_that.id,_that.title,_that.unitPrice,_that.lineTotal,_that.fields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title, @JsonKey(name: 'unit_price')  String? unitPrice, @JsonKey(name: 'line_total')  String? lineTotal,  List<TransitionField> fields)  $default,) {final _that = this;
switch (_that) {
case _ManagedLine():
return $default(_that.id,_that.title,_that.unitPrice,_that.lineTotal,_that.fields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title, @JsonKey(name: 'unit_price')  String? unitPrice, @JsonKey(name: 'line_total')  String? lineTotal,  List<TransitionField> fields)?  $default,) {final _that = this;
switch (_that) {
case _ManagedLine() when $default != null:
return $default(_that.id,_that.title,_that.unitPrice,_that.lineTotal,_that.fields);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ManagedLine implements ManagedLine {
  const _ManagedLine({required this.id, required this.title, @JsonKey(name: 'unit_price') this.unitPrice, @JsonKey(name: 'line_total') this.lineTotal,  List<TransitionField> fields = const <TransitionField>[]}): _fields = fields;
  factory _ManagedLine.fromJson(Map<String, dynamic> json) => _$ManagedLineFromJson(json);

@override final  int id;
@override final  String title;
/// Shown, never sent — the price follows the quantity on the server.
@override@JsonKey(name: 'unit_price') final  String? unitPrice;
@override@JsonKey(name: 'line_total') final  String? lineTotal;
 final  List<TransitionField> _fields;
@override@JsonKey() List<TransitionField> get fields {
  if (_fields is EqualUnmodifiableListView) return _fields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fields);
}


/// Create a copy of ManagedLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ManagedLineCopyWith<_ManagedLine> get copyWith => __$ManagedLineCopyWithImpl<_ManagedLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ManagedLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ManagedLine&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.lineTotal, lineTotal) || other.lineTotal == lineTotal)&&const DeepCollectionEquality().equals(other.fields, _fields));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,unitPrice,lineTotal,const DeepCollectionEquality().hash(_fields));
}

@override
String toString() {
    return 'ManagedLine(id: $id, title: $title, unitPrice: $unitPrice, lineTotal: $lineTotal, fields: $fields)';
}


}

/// @nodoc
abstract mixin class _$ManagedLineCopyWith<$Res> implements $ManagedLineCopyWith<$Res> {
  factory _$ManagedLineCopyWith(_ManagedLine value, $Res Function(_ManagedLine) _then) = __$ManagedLineCopyWithImpl;
@override @useResult
$Res call({
 int id, String title,@JsonKey(name: 'unit_price') String? unitPrice,@JsonKey(name: 'line_total') String? lineTotal, List<TransitionField> fields
});




}
/// @nodoc
class __$ManagedLineCopyWithImpl<$Res>
    implements _$ManagedLineCopyWith<$Res> {
  __$ManagedLineCopyWithImpl(this._self, this._then);

  final _ManagedLine _self;
  final $Res Function(_ManagedLine) _then;

/// Create a copy of ManagedLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? unitPrice = freezed,Object? lineTotal = freezed,Object? fields = null,}) {
  return _then(_ManagedLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,unitPrice: freezed == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String?,lineTotal: freezed == lineTotal ? _self.lineTotal : lineTotal // ignore: cast_nullable_to_non_nullable
as String?,fields: null == fields ? _self._fields : fields // ignore: cast_nullable_to_non_nullable
as List<TransitionField>,
  ));
}


}


/// @nodoc
mixin _$OrderLineEdit {

 int get id;@JsonKey(name: 'order_item_id') int get orderItemId; String? get title;@JsonKey(name: 'user_name') String? get userName;@JsonKey(name: 'order_status_label') String? get orderStatusLabel;@JsonKey(name: 'quantity_before') String get quantityBefore;@JsonKey(name: 'quantity_after') String get quantityAfter;@JsonKey(name: 'stock_quantity_before') String? get stockQuantityBefore;@JsonKey(name: 'stock_quantity_after') String? get stockQuantityAfter;@JsonKey(name: 'unit_price_before') String? get unitPriceBefore;@JsonKey(name: 'unit_price_after') String? get unitPriceAfter;@JsonKey(name: 'line_total_before') String? get lineTotalBefore;@JsonKey(name: 'line_total_after') String? get lineTotalAfter;@JsonKey(name: 'grand_total_before') String get grandTotalBefore;@JsonKey(name: 'grand_total_after') String get grandTotalAfter;@JsonKey(name: 'created_at') String? get createdAt;
/// Create a copy of OrderLineEdit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderLineEditCopyWith<OrderLineEdit> get copyWith => _$OrderLineEditCopyWithImpl<OrderLineEdit>(this as OrderLineEdit, _$identity);

  /// Serializes this OrderLineEdit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderLineEdit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderLineEdit&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderItemId, _this.orderItemId) || other.orderItemId == _this.orderItemId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.userName, _this.userName) || other.userName == _this.userName)&&(identical(other.orderStatusLabel, _this.orderStatusLabel) || other.orderStatusLabel == _this.orderStatusLabel)&&(identical(other.quantityBefore, _this.quantityBefore) || other.quantityBefore == _this.quantityBefore)&&(identical(other.quantityAfter, _this.quantityAfter) || other.quantityAfter == _this.quantityAfter)&&(identical(other.stockQuantityBefore, _this.stockQuantityBefore) || other.stockQuantityBefore == _this.stockQuantityBefore)&&(identical(other.stockQuantityAfter, _this.stockQuantityAfter) || other.stockQuantityAfter == _this.stockQuantityAfter)&&(identical(other.unitPriceBefore, _this.unitPriceBefore) || other.unitPriceBefore == _this.unitPriceBefore)&&(identical(other.unitPriceAfter, _this.unitPriceAfter) || other.unitPriceAfter == _this.unitPriceAfter)&&(identical(other.lineTotalBefore, _this.lineTotalBefore) || other.lineTotalBefore == _this.lineTotalBefore)&&(identical(other.lineTotalAfter, _this.lineTotalAfter) || other.lineTotalAfter == _this.lineTotalAfter)&&(identical(other.grandTotalBefore, _this.grandTotalBefore) || other.grandTotalBefore == _this.grandTotalBefore)&&(identical(other.grandTotalAfter, _this.grandTotalAfter) || other.grandTotalAfter == _this.grandTotalAfter)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderLineEdit;
  return Object.hash(runtimeType,_this.id,_this.orderItemId,_this.title,_this.userName,_this.orderStatusLabel,_this.quantityBefore,_this.quantityAfter,_this.stockQuantityBefore,_this.stockQuantityAfter,_this.unitPriceBefore,_this.unitPriceAfter,_this.lineTotalBefore,_this.lineTotalAfter,_this.grandTotalBefore,_this.grandTotalAfter,_this.createdAt);
}

@override
String toString() {
  final _this = this as OrderLineEdit;
  return 'OrderLineEdit(id: ${_this.id}, orderItemId: ${_this.orderItemId}, title: ${_this.title}, userName: ${_this.userName}, orderStatusLabel: ${_this.orderStatusLabel}, quantityBefore: ${_this.quantityBefore}, quantityAfter: ${_this.quantityAfter}, stockQuantityBefore: ${_this.stockQuantityBefore}, stockQuantityAfter: ${_this.stockQuantityAfter}, unitPriceBefore: ${_this.unitPriceBefore}, unitPriceAfter: ${_this.unitPriceAfter}, lineTotalBefore: ${_this.lineTotalBefore}, lineTotalAfter: ${_this.lineTotalAfter}, grandTotalBefore: ${_this.grandTotalBefore}, grandTotalAfter: ${_this.grandTotalAfter}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $OrderLineEditCopyWith<$Res>  {
  factory $OrderLineEditCopyWith(OrderLineEdit value, $Res Function(OrderLineEdit) _then) = _$OrderLineEditCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'order_item_id') int orderItemId, String? title,@JsonKey(name: 'user_name') String? userName,@JsonKey(name: 'order_status_label') String? orderStatusLabel,@JsonKey(name: 'quantity_before') String quantityBefore,@JsonKey(name: 'quantity_after') String quantityAfter,@JsonKey(name: 'stock_quantity_before') String? stockQuantityBefore,@JsonKey(name: 'stock_quantity_after') String? stockQuantityAfter,@JsonKey(name: 'unit_price_before') String? unitPriceBefore,@JsonKey(name: 'unit_price_after') String? unitPriceAfter,@JsonKey(name: 'line_total_before') String? lineTotalBefore,@JsonKey(name: 'line_total_after') String? lineTotalAfter,@JsonKey(name: 'grand_total_before') String grandTotalBefore,@JsonKey(name: 'grand_total_after') String grandTotalAfter,@JsonKey(name: 'created_at') String? createdAt
});




}
/// @nodoc
class _$OrderLineEditCopyWithImpl<$Res>
    implements $OrderLineEditCopyWith<$Res> {
  _$OrderLineEditCopyWithImpl(this._self, this._then);

  final OrderLineEdit _self;
  final $Res Function(OrderLineEdit) _then;

/// Create a copy of OrderLineEdit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderItemId = null,Object? title = freezed,Object? userName = freezed,Object? orderStatusLabel = freezed,Object? quantityBefore = null,Object? quantityAfter = null,Object? stockQuantityBefore = freezed,Object? stockQuantityAfter = freezed,Object? unitPriceBefore = freezed,Object? unitPriceAfter = freezed,Object? lineTotalBefore = freezed,Object? lineTotalAfter = freezed,Object? grandTotalBefore = null,Object? grandTotalAfter = null,Object? createdAt = freezed,}) {
  return _then(OrderLineEdit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,orderItemId: null == orderItemId ? _self.orderItemId : orderItemId // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,orderStatusLabel: freezed == orderStatusLabel ? _self.orderStatusLabel : orderStatusLabel // ignore: cast_nullable_to_non_nullable
as String?,quantityBefore: null == quantityBefore ? _self.quantityBefore : quantityBefore // ignore: cast_nullable_to_non_nullable
as String,quantityAfter: null == quantityAfter ? _self.quantityAfter : quantityAfter // ignore: cast_nullable_to_non_nullable
as String,stockQuantityBefore: freezed == stockQuantityBefore ? _self.stockQuantityBefore : stockQuantityBefore // ignore: cast_nullable_to_non_nullable
as String?,stockQuantityAfter: freezed == stockQuantityAfter ? _self.stockQuantityAfter : stockQuantityAfter // ignore: cast_nullable_to_non_nullable
as String?,unitPriceBefore: freezed == unitPriceBefore ? _self.unitPriceBefore : unitPriceBefore // ignore: cast_nullable_to_non_nullable
as String?,unitPriceAfter: freezed == unitPriceAfter ? _self.unitPriceAfter : unitPriceAfter // ignore: cast_nullable_to_non_nullable
as String?,lineTotalBefore: freezed == lineTotalBefore ? _self.lineTotalBefore : lineTotalBefore // ignore: cast_nullable_to_non_nullable
as String?,lineTotalAfter: freezed == lineTotalAfter ? _self.lineTotalAfter : lineTotalAfter // ignore: cast_nullable_to_non_nullable
as String?,grandTotalBefore: null == grandTotalBefore ? _self.grandTotalBefore : grandTotalBefore // ignore: cast_nullable_to_non_nullable
as String,grandTotalAfter: null == grandTotalAfter ? _self.grandTotalAfter : grandTotalAfter // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderLineEdit].
extension OrderLineEditPatterns on OrderLineEdit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderLineEdit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderLineEdit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderLineEdit value)  $default,){
final _that = this;
switch (_that) {
case _OrderLineEdit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderLineEdit value)?  $default,){
final _that = this;
switch (_that) {
case _OrderLineEdit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'order_item_id')  int orderItemId,  String? title, @JsonKey(name: 'user_name')  String? userName, @JsonKey(name: 'order_status_label')  String? orderStatusLabel, @JsonKey(name: 'quantity_before')  String quantityBefore, @JsonKey(name: 'quantity_after')  String quantityAfter, @JsonKey(name: 'stock_quantity_before')  String? stockQuantityBefore, @JsonKey(name: 'stock_quantity_after')  String? stockQuantityAfter, @JsonKey(name: 'unit_price_before')  String? unitPriceBefore, @JsonKey(name: 'unit_price_after')  String? unitPriceAfter, @JsonKey(name: 'line_total_before')  String? lineTotalBefore, @JsonKey(name: 'line_total_after')  String? lineTotalAfter, @JsonKey(name: 'grand_total_before')  String grandTotalBefore, @JsonKey(name: 'grand_total_after')  String grandTotalAfter, @JsonKey(name: 'created_at')  String? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderLineEdit() when $default != null:
return $default(_that.id,_that.orderItemId,_that.title,_that.userName,_that.orderStatusLabel,_that.quantityBefore,_that.quantityAfter,_that.stockQuantityBefore,_that.stockQuantityAfter,_that.unitPriceBefore,_that.unitPriceAfter,_that.lineTotalBefore,_that.lineTotalAfter,_that.grandTotalBefore,_that.grandTotalAfter,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'order_item_id')  int orderItemId,  String? title, @JsonKey(name: 'user_name')  String? userName, @JsonKey(name: 'order_status_label')  String? orderStatusLabel, @JsonKey(name: 'quantity_before')  String quantityBefore, @JsonKey(name: 'quantity_after')  String quantityAfter, @JsonKey(name: 'stock_quantity_before')  String? stockQuantityBefore, @JsonKey(name: 'stock_quantity_after')  String? stockQuantityAfter, @JsonKey(name: 'unit_price_before')  String? unitPriceBefore, @JsonKey(name: 'unit_price_after')  String? unitPriceAfter, @JsonKey(name: 'line_total_before')  String? lineTotalBefore, @JsonKey(name: 'line_total_after')  String? lineTotalAfter, @JsonKey(name: 'grand_total_before')  String grandTotalBefore, @JsonKey(name: 'grand_total_after')  String grandTotalAfter, @JsonKey(name: 'created_at')  String? createdAt)  $default,) {final _that = this;
switch (_that) {
case _OrderLineEdit():
return $default(_that.id,_that.orderItemId,_that.title,_that.userName,_that.orderStatusLabel,_that.quantityBefore,_that.quantityAfter,_that.stockQuantityBefore,_that.stockQuantityAfter,_that.unitPriceBefore,_that.unitPriceAfter,_that.lineTotalBefore,_that.lineTotalAfter,_that.grandTotalBefore,_that.grandTotalAfter,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'order_item_id')  int orderItemId,  String? title, @JsonKey(name: 'user_name')  String? userName, @JsonKey(name: 'order_status_label')  String? orderStatusLabel, @JsonKey(name: 'quantity_before')  String quantityBefore, @JsonKey(name: 'quantity_after')  String quantityAfter, @JsonKey(name: 'stock_quantity_before')  String? stockQuantityBefore, @JsonKey(name: 'stock_quantity_after')  String? stockQuantityAfter, @JsonKey(name: 'unit_price_before')  String? unitPriceBefore, @JsonKey(name: 'unit_price_after')  String? unitPriceAfter, @JsonKey(name: 'line_total_before')  String? lineTotalBefore, @JsonKey(name: 'line_total_after')  String? lineTotalAfter, @JsonKey(name: 'grand_total_before')  String grandTotalBefore, @JsonKey(name: 'grand_total_after')  String grandTotalAfter, @JsonKey(name: 'created_at')  String? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _OrderLineEdit() when $default != null:
return $default(_that.id,_that.orderItemId,_that.title,_that.userName,_that.orderStatusLabel,_that.quantityBefore,_that.quantityAfter,_that.stockQuantityBefore,_that.stockQuantityAfter,_that.unitPriceBefore,_that.unitPriceAfter,_that.lineTotalBefore,_that.lineTotalAfter,_that.grandTotalBefore,_that.grandTotalAfter,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderLineEdit implements OrderLineEdit {
  const _OrderLineEdit({required this.id, @JsonKey(name: 'order_item_id') required this.orderItemId, this.title, @JsonKey(name: 'user_name') this.userName, @JsonKey(name: 'order_status_label') this.orderStatusLabel, @JsonKey(name: 'quantity_before') required this.quantityBefore, @JsonKey(name: 'quantity_after') required this.quantityAfter, @JsonKey(name: 'stock_quantity_before') this.stockQuantityBefore, @JsonKey(name: 'stock_quantity_after') this.stockQuantityAfter, @JsonKey(name: 'unit_price_before') this.unitPriceBefore, @JsonKey(name: 'unit_price_after') this.unitPriceAfter, @JsonKey(name: 'line_total_before') this.lineTotalBefore, @JsonKey(name: 'line_total_after') this.lineTotalAfter, @JsonKey(name: 'grand_total_before') required this.grandTotalBefore, @JsonKey(name: 'grand_total_after') required this.grandTotalAfter, @JsonKey(name: 'created_at') this.createdAt});
  factory _OrderLineEdit.fromJson(Map<String, dynamic> json) => _$OrderLineEditFromJson(json);

@override final  int id;
@override@JsonKey(name: 'order_item_id') final  int orderItemId;
@override final  String? title;
@override@JsonKey(name: 'user_name') final  String? userName;
@override@JsonKey(name: 'order_status_label') final  String? orderStatusLabel;
@override@JsonKey(name: 'quantity_before') final  String quantityBefore;
@override@JsonKey(name: 'quantity_after') final  String quantityAfter;
@override@JsonKey(name: 'stock_quantity_before') final  String? stockQuantityBefore;
@override@JsonKey(name: 'stock_quantity_after') final  String? stockQuantityAfter;
@override@JsonKey(name: 'unit_price_before') final  String? unitPriceBefore;
@override@JsonKey(name: 'unit_price_after') final  String? unitPriceAfter;
@override@JsonKey(name: 'line_total_before') final  String? lineTotalBefore;
@override@JsonKey(name: 'line_total_after') final  String? lineTotalAfter;
@override@JsonKey(name: 'grand_total_before') final  String grandTotalBefore;
@override@JsonKey(name: 'grand_total_after') final  String grandTotalAfter;
@override@JsonKey(name: 'created_at') final  String? createdAt;

/// Create a copy of OrderLineEdit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderLineEditCopyWith<_OrderLineEdit> get copyWith => __$OrderLineEditCopyWithImpl<_OrderLineEdit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderLineEditToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderLineEdit&&(identical(other.id, id) || other.id == id)&&(identical(other.orderItemId, orderItemId) || other.orderItemId == orderItemId)&&(identical(other.title, title) || other.title == title)&&(identical(other.userName, userName) || other.userName == userName)&&(identical(other.orderStatusLabel, orderStatusLabel) || other.orderStatusLabel == orderStatusLabel)&&(identical(other.quantityBefore, quantityBefore) || other.quantityBefore == quantityBefore)&&(identical(other.quantityAfter, quantityAfter) || other.quantityAfter == quantityAfter)&&(identical(other.stockQuantityBefore, stockQuantityBefore) || other.stockQuantityBefore == stockQuantityBefore)&&(identical(other.stockQuantityAfter, stockQuantityAfter) || other.stockQuantityAfter == stockQuantityAfter)&&(identical(other.unitPriceBefore, unitPriceBefore) || other.unitPriceBefore == unitPriceBefore)&&(identical(other.unitPriceAfter, unitPriceAfter) || other.unitPriceAfter == unitPriceAfter)&&(identical(other.lineTotalBefore, lineTotalBefore) || other.lineTotalBefore == lineTotalBefore)&&(identical(other.lineTotalAfter, lineTotalAfter) || other.lineTotalAfter == lineTotalAfter)&&(identical(other.grandTotalBefore, grandTotalBefore) || other.grandTotalBefore == grandTotalBefore)&&(identical(other.grandTotalAfter, grandTotalAfter) || other.grandTotalAfter == grandTotalAfter)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,orderItemId,title,userName,orderStatusLabel,quantityBefore,quantityAfter,stockQuantityBefore,stockQuantityAfter,unitPriceBefore,unitPriceAfter,lineTotalBefore,lineTotalAfter,grandTotalBefore,grandTotalAfter,createdAt);
}

@override
String toString() {
    return 'OrderLineEdit(id: $id, orderItemId: $orderItemId, title: $title, userName: $userName, orderStatusLabel: $orderStatusLabel, quantityBefore: $quantityBefore, quantityAfter: $quantityAfter, stockQuantityBefore: $stockQuantityBefore, stockQuantityAfter: $stockQuantityAfter, unitPriceBefore: $unitPriceBefore, unitPriceAfter: $unitPriceAfter, lineTotalBefore: $lineTotalBefore, lineTotalAfter: $lineTotalAfter, grandTotalBefore: $grandTotalBefore, grandTotalAfter: $grandTotalAfter, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$OrderLineEditCopyWith<$Res> implements $OrderLineEditCopyWith<$Res> {
  factory _$OrderLineEditCopyWith(_OrderLineEdit value, $Res Function(_OrderLineEdit) _then) = __$OrderLineEditCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'order_item_id') int orderItemId, String? title,@JsonKey(name: 'user_name') String? userName,@JsonKey(name: 'order_status_label') String? orderStatusLabel,@JsonKey(name: 'quantity_before') String quantityBefore,@JsonKey(name: 'quantity_after') String quantityAfter,@JsonKey(name: 'stock_quantity_before') String? stockQuantityBefore,@JsonKey(name: 'stock_quantity_after') String? stockQuantityAfter,@JsonKey(name: 'unit_price_before') String? unitPriceBefore,@JsonKey(name: 'unit_price_after') String? unitPriceAfter,@JsonKey(name: 'line_total_before') String? lineTotalBefore,@JsonKey(name: 'line_total_after') String? lineTotalAfter,@JsonKey(name: 'grand_total_before') String grandTotalBefore,@JsonKey(name: 'grand_total_after') String grandTotalAfter,@JsonKey(name: 'created_at') String? createdAt
});




}
/// @nodoc
class __$OrderLineEditCopyWithImpl<$Res>
    implements _$OrderLineEditCopyWith<$Res> {
  __$OrderLineEditCopyWithImpl(this._self, this._then);

  final _OrderLineEdit _self;
  final $Res Function(_OrderLineEdit) _then;

/// Create a copy of OrderLineEdit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderItemId = null,Object? title = freezed,Object? userName = freezed,Object? orderStatusLabel = freezed,Object? quantityBefore = null,Object? quantityAfter = null,Object? stockQuantityBefore = freezed,Object? stockQuantityAfter = freezed,Object? unitPriceBefore = freezed,Object? unitPriceAfter = freezed,Object? lineTotalBefore = freezed,Object? lineTotalAfter = freezed,Object? grandTotalBefore = null,Object? grandTotalAfter = null,Object? createdAt = freezed,}) {
  return _then(_OrderLineEdit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,orderItemId: null == orderItemId ? _self.orderItemId : orderItemId // ignore: cast_nullable_to_non_nullable
as int,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,userName: freezed == userName ? _self.userName : userName // ignore: cast_nullable_to_non_nullable
as String?,orderStatusLabel: freezed == orderStatusLabel ? _self.orderStatusLabel : orderStatusLabel // ignore: cast_nullable_to_non_nullable
as String?,quantityBefore: null == quantityBefore ? _self.quantityBefore : quantityBefore // ignore: cast_nullable_to_non_nullable
as String,quantityAfter: null == quantityAfter ? _self.quantityAfter : quantityAfter // ignore: cast_nullable_to_non_nullable
as String,stockQuantityBefore: freezed == stockQuantityBefore ? _self.stockQuantityBefore : stockQuantityBefore // ignore: cast_nullable_to_non_nullable
as String?,stockQuantityAfter: freezed == stockQuantityAfter ? _self.stockQuantityAfter : stockQuantityAfter // ignore: cast_nullable_to_non_nullable
as String?,unitPriceBefore: freezed == unitPriceBefore ? _self.unitPriceBefore : unitPriceBefore // ignore: cast_nullable_to_non_nullable
as String?,unitPriceAfter: freezed == unitPriceAfter ? _self.unitPriceAfter : unitPriceAfter // ignore: cast_nullable_to_non_nullable
as String?,lineTotalBefore: freezed == lineTotalBefore ? _self.lineTotalBefore : lineTotalBefore // ignore: cast_nullable_to_non_nullable
as String?,lineTotalAfter: freezed == lineTotalAfter ? _self.lineTotalAfter : lineTotalAfter // ignore: cast_nullable_to_non_nullable
as String?,grandTotalBefore: null == grandTotalBefore ? _self.grandTotalBefore : grandTotalBefore // ignore: cast_nullable_to_non_nullable
as String,grandTotalAfter: null == grandTotalAfter ? _self.grandTotalAfter : grandTotalAfter // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$LineEditPreview {

@JsonKey(name: 'grand_total_before') String get grandTotalBefore;@JsonKey(name: 'grand_total_after') String get grandTotalAfter; List<LineEditPreviewLine> get lines;
/// Create a copy of LineEditPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LineEditPreviewCopyWith<LineEditPreview> get copyWith => _$LineEditPreviewCopyWithImpl<LineEditPreview>(this as LineEditPreview, _$identity);

  /// Serializes this LineEditPreview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LineEditPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LineEditPreview&&(identical(other.grandTotalBefore, _this.grandTotalBefore) || other.grandTotalBefore == _this.grandTotalBefore)&&(identical(other.grandTotalAfter, _this.grandTotalAfter) || other.grandTotalAfter == _this.grandTotalAfter)&&const DeepCollectionEquality().equals(other.lines, _this.lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LineEditPreview;
  return Object.hash(runtimeType,_this.grandTotalBefore,_this.grandTotalAfter,const DeepCollectionEquality().hash(_this.lines));
}

@override
String toString() {
  final _this = this as LineEditPreview;
  return 'LineEditPreview(grandTotalBefore: ${_this.grandTotalBefore}, grandTotalAfter: ${_this.grandTotalAfter}, lines: ${_this.lines})';
}


}

/// @nodoc
abstract mixin class $LineEditPreviewCopyWith<$Res>  {
  factory $LineEditPreviewCopyWith(LineEditPreview value, $Res Function(LineEditPreview) _then) = _$LineEditPreviewCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'grand_total_before') String grandTotalBefore,@JsonKey(name: 'grand_total_after') String grandTotalAfter, List<LineEditPreviewLine> lines
});




}
/// @nodoc
class _$LineEditPreviewCopyWithImpl<$Res>
    implements $LineEditPreviewCopyWith<$Res> {
  _$LineEditPreviewCopyWithImpl(this._self, this._then);

  final LineEditPreview _self;
  final $Res Function(LineEditPreview) _then;

/// Create a copy of LineEditPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? grandTotalBefore = null,Object? grandTotalAfter = null,Object? lines = null,}) {
  return _then(LineEditPreview(
grandTotalBefore: null == grandTotalBefore ? _self.grandTotalBefore : grandTotalBefore // ignore: cast_nullable_to_non_nullable
as String,grandTotalAfter: null == grandTotalAfter ? _self.grandTotalAfter : grandTotalAfter // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<LineEditPreviewLine>,
  ));
}

}


/// Adds pattern-matching-related methods to [LineEditPreview].
extension LineEditPreviewPatterns on LineEditPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LineEditPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LineEditPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LineEditPreview value)  $default,){
final _that = this;
switch (_that) {
case _LineEditPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LineEditPreview value)?  $default,){
final _that = this;
switch (_that) {
case _LineEditPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'grand_total_before')  String grandTotalBefore, @JsonKey(name: 'grand_total_after')  String grandTotalAfter,  List<LineEditPreviewLine> lines)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LineEditPreview() when $default != null:
return $default(_that.grandTotalBefore,_that.grandTotalAfter,_that.lines);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'grand_total_before')  String grandTotalBefore, @JsonKey(name: 'grand_total_after')  String grandTotalAfter,  List<LineEditPreviewLine> lines)  $default,) {final _that = this;
switch (_that) {
case _LineEditPreview():
return $default(_that.grandTotalBefore,_that.grandTotalAfter,_that.lines);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'grand_total_before')  String grandTotalBefore, @JsonKey(name: 'grand_total_after')  String grandTotalAfter,  List<LineEditPreviewLine> lines)?  $default,) {final _that = this;
switch (_that) {
case _LineEditPreview() when $default != null:
return $default(_that.grandTotalBefore,_that.grandTotalAfter,_that.lines);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LineEditPreview implements LineEditPreview {
  const _LineEditPreview({@JsonKey(name: 'grand_total_before') required this.grandTotalBefore, @JsonKey(name: 'grand_total_after') required this.grandTotalAfter,  List<LineEditPreviewLine> lines = const <LineEditPreviewLine>[]}): _lines = lines;
  factory _LineEditPreview.fromJson(Map<String, dynamic> json) => _$LineEditPreviewFromJson(json);

@override@JsonKey(name: 'grand_total_before') final  String grandTotalBefore;
@override@JsonKey(name: 'grand_total_after') final  String grandTotalAfter;
 final  List<LineEditPreviewLine> _lines;
@override@JsonKey() List<LineEditPreviewLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}


/// Create a copy of LineEditPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LineEditPreviewCopyWith<_LineEditPreview> get copyWith => __$LineEditPreviewCopyWithImpl<_LineEditPreview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LineEditPreviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LineEditPreview&&(identical(other.grandTotalBefore, grandTotalBefore) || other.grandTotalBefore == grandTotalBefore)&&(identical(other.grandTotalAfter, grandTotalAfter) || other.grandTotalAfter == grandTotalAfter)&&const DeepCollectionEquality().equals(other.lines, _lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,grandTotalBefore,grandTotalAfter,const DeepCollectionEquality().hash(_lines));
}

@override
String toString() {
    return 'LineEditPreview(grandTotalBefore: $grandTotalBefore, grandTotalAfter: $grandTotalAfter, lines: $lines)';
}


}

/// @nodoc
abstract mixin class _$LineEditPreviewCopyWith<$Res> implements $LineEditPreviewCopyWith<$Res> {
  factory _$LineEditPreviewCopyWith(_LineEditPreview value, $Res Function(_LineEditPreview) _then) = __$LineEditPreviewCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'grand_total_before') String grandTotalBefore,@JsonKey(name: 'grand_total_after') String grandTotalAfter, List<LineEditPreviewLine> lines
});




}
/// @nodoc
class __$LineEditPreviewCopyWithImpl<$Res>
    implements _$LineEditPreviewCopyWith<$Res> {
  __$LineEditPreviewCopyWithImpl(this._self, this._then);

  final _LineEditPreview _self;
  final $Res Function(_LineEditPreview) _then;

/// Create a copy of LineEditPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? grandTotalBefore = null,Object? grandTotalAfter = null,Object? lines = null,}) {
  return _then(_LineEditPreview(
grandTotalBefore: null == grandTotalBefore ? _self.grandTotalBefore : grandTotalBefore // ignore: cast_nullable_to_non_nullable
as String,grandTotalAfter: null == grandTotalAfter ? _self.grandTotalAfter : grandTotalAfter // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<LineEditPreviewLine>,
  ));
}


}


/// @nodoc
mixin _$LineEditPreviewLine {

 int get id; String get title; String? get unit;@JsonKey(name: 'stock_unit') String? get stockUnit;@JsonKey(name: 'quantity_before') String get quantityBefore;@JsonKey(name: 'quantity_after') String get quantityAfter;@JsonKey(name: 'stock_quantity_before') String? get stockQuantityBefore;@JsonKey(name: 'stock_quantity_after') String? get stockQuantityAfter;@JsonKey(name: 'line_total_before') String? get lineTotalBefore;@JsonKey(name: 'line_total_after') String? get lineTotalAfter;
/// Create a copy of LineEditPreviewLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LineEditPreviewLineCopyWith<LineEditPreviewLine> get copyWith => _$LineEditPreviewLineCopyWithImpl<LineEditPreviewLine>(this as LineEditPreviewLine, _$identity);

  /// Serializes this LineEditPreviewLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LineEditPreviewLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LineEditPreviewLine&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.stockUnit, _this.stockUnit) || other.stockUnit == _this.stockUnit)&&(identical(other.quantityBefore, _this.quantityBefore) || other.quantityBefore == _this.quantityBefore)&&(identical(other.quantityAfter, _this.quantityAfter) || other.quantityAfter == _this.quantityAfter)&&(identical(other.stockQuantityBefore, _this.stockQuantityBefore) || other.stockQuantityBefore == _this.stockQuantityBefore)&&(identical(other.stockQuantityAfter, _this.stockQuantityAfter) || other.stockQuantityAfter == _this.stockQuantityAfter)&&(identical(other.lineTotalBefore, _this.lineTotalBefore) || other.lineTotalBefore == _this.lineTotalBefore)&&(identical(other.lineTotalAfter, _this.lineTotalAfter) || other.lineTotalAfter == _this.lineTotalAfter));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LineEditPreviewLine;
  return Object.hash(runtimeType,_this.id,_this.title,_this.unit,_this.stockUnit,_this.quantityBefore,_this.quantityAfter,_this.stockQuantityBefore,_this.stockQuantityAfter,_this.lineTotalBefore,_this.lineTotalAfter);
}

@override
String toString() {
  final _this = this as LineEditPreviewLine;
  return 'LineEditPreviewLine(id: ${_this.id}, title: ${_this.title}, unit: ${_this.unit}, stockUnit: ${_this.stockUnit}, quantityBefore: ${_this.quantityBefore}, quantityAfter: ${_this.quantityAfter}, stockQuantityBefore: ${_this.stockQuantityBefore}, stockQuantityAfter: ${_this.stockQuantityAfter}, lineTotalBefore: ${_this.lineTotalBefore}, lineTotalAfter: ${_this.lineTotalAfter})';
}


}

/// @nodoc
abstract mixin class $LineEditPreviewLineCopyWith<$Res>  {
  factory $LineEditPreviewLineCopyWith(LineEditPreviewLine value, $Res Function(LineEditPreviewLine) _then) = _$LineEditPreviewLineCopyWithImpl;
@useResult
$Res call({
 int id, String title, String? unit,@JsonKey(name: 'stock_unit') String? stockUnit,@JsonKey(name: 'quantity_before') String quantityBefore,@JsonKey(name: 'quantity_after') String quantityAfter,@JsonKey(name: 'stock_quantity_before') String? stockQuantityBefore,@JsonKey(name: 'stock_quantity_after') String? stockQuantityAfter,@JsonKey(name: 'line_total_before') String? lineTotalBefore,@JsonKey(name: 'line_total_after') String? lineTotalAfter
});




}
/// @nodoc
class _$LineEditPreviewLineCopyWithImpl<$Res>
    implements $LineEditPreviewLineCopyWith<$Res> {
  _$LineEditPreviewLineCopyWithImpl(this._self, this._then);

  final LineEditPreviewLine _self;
  final $Res Function(LineEditPreviewLine) _then;

/// Create a copy of LineEditPreviewLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? unit = freezed,Object? stockUnit = freezed,Object? quantityBefore = null,Object? quantityAfter = null,Object? stockQuantityBefore = freezed,Object? stockQuantityAfter = freezed,Object? lineTotalBefore = freezed,Object? lineTotalAfter = freezed,}) {
  return _then(LineEditPreviewLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,stockUnit: freezed == stockUnit ? _self.stockUnit : stockUnit // ignore: cast_nullable_to_non_nullable
as String?,quantityBefore: null == quantityBefore ? _self.quantityBefore : quantityBefore // ignore: cast_nullable_to_non_nullable
as String,quantityAfter: null == quantityAfter ? _self.quantityAfter : quantityAfter // ignore: cast_nullable_to_non_nullable
as String,stockQuantityBefore: freezed == stockQuantityBefore ? _self.stockQuantityBefore : stockQuantityBefore // ignore: cast_nullable_to_non_nullable
as String?,stockQuantityAfter: freezed == stockQuantityAfter ? _self.stockQuantityAfter : stockQuantityAfter // ignore: cast_nullable_to_non_nullable
as String?,lineTotalBefore: freezed == lineTotalBefore ? _self.lineTotalBefore : lineTotalBefore // ignore: cast_nullable_to_non_nullable
as String?,lineTotalAfter: freezed == lineTotalAfter ? _self.lineTotalAfter : lineTotalAfter // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LineEditPreviewLine].
extension LineEditPreviewLinePatterns on LineEditPreviewLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LineEditPreviewLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LineEditPreviewLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LineEditPreviewLine value)  $default,){
final _that = this;
switch (_that) {
case _LineEditPreviewLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LineEditPreviewLine value)?  $default,){
final _that = this;
switch (_that) {
case _LineEditPreviewLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String title,  String? unit, @JsonKey(name: 'stock_unit')  String? stockUnit, @JsonKey(name: 'quantity_before')  String quantityBefore, @JsonKey(name: 'quantity_after')  String quantityAfter, @JsonKey(name: 'stock_quantity_before')  String? stockQuantityBefore, @JsonKey(name: 'stock_quantity_after')  String? stockQuantityAfter, @JsonKey(name: 'line_total_before')  String? lineTotalBefore, @JsonKey(name: 'line_total_after')  String? lineTotalAfter)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LineEditPreviewLine() when $default != null:
return $default(_that.id,_that.title,_that.unit,_that.stockUnit,_that.quantityBefore,_that.quantityAfter,_that.stockQuantityBefore,_that.stockQuantityAfter,_that.lineTotalBefore,_that.lineTotalAfter);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String title,  String? unit, @JsonKey(name: 'stock_unit')  String? stockUnit, @JsonKey(name: 'quantity_before')  String quantityBefore, @JsonKey(name: 'quantity_after')  String quantityAfter, @JsonKey(name: 'stock_quantity_before')  String? stockQuantityBefore, @JsonKey(name: 'stock_quantity_after')  String? stockQuantityAfter, @JsonKey(name: 'line_total_before')  String? lineTotalBefore, @JsonKey(name: 'line_total_after')  String? lineTotalAfter)  $default,) {final _that = this;
switch (_that) {
case _LineEditPreviewLine():
return $default(_that.id,_that.title,_that.unit,_that.stockUnit,_that.quantityBefore,_that.quantityAfter,_that.stockQuantityBefore,_that.stockQuantityAfter,_that.lineTotalBefore,_that.lineTotalAfter);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String title,  String? unit, @JsonKey(name: 'stock_unit')  String? stockUnit, @JsonKey(name: 'quantity_before')  String quantityBefore, @JsonKey(name: 'quantity_after')  String quantityAfter, @JsonKey(name: 'stock_quantity_before')  String? stockQuantityBefore, @JsonKey(name: 'stock_quantity_after')  String? stockQuantityAfter, @JsonKey(name: 'line_total_before')  String? lineTotalBefore, @JsonKey(name: 'line_total_after')  String? lineTotalAfter)?  $default,) {final _that = this;
switch (_that) {
case _LineEditPreviewLine() when $default != null:
return $default(_that.id,_that.title,_that.unit,_that.stockUnit,_that.quantityBefore,_that.quantityAfter,_that.stockQuantityBefore,_that.stockQuantityAfter,_that.lineTotalBefore,_that.lineTotalAfter);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LineEditPreviewLine implements LineEditPreviewLine {
  const _LineEditPreviewLine({required this.id, required this.title, this.unit, @JsonKey(name: 'stock_unit') this.stockUnit, @JsonKey(name: 'quantity_before') required this.quantityBefore, @JsonKey(name: 'quantity_after') required this.quantityAfter, @JsonKey(name: 'stock_quantity_before') this.stockQuantityBefore, @JsonKey(name: 'stock_quantity_after') this.stockQuantityAfter, @JsonKey(name: 'line_total_before') this.lineTotalBefore, @JsonKey(name: 'line_total_after') this.lineTotalAfter});
  factory _LineEditPreviewLine.fromJson(Map<String, dynamic> json) => _$LineEditPreviewLineFromJson(json);

@override final  int id;
@override final  String title;
@override final  String? unit;
@override@JsonKey(name: 'stock_unit') final  String? stockUnit;
@override@JsonKey(name: 'quantity_before') final  String quantityBefore;
@override@JsonKey(name: 'quantity_after') final  String quantityAfter;
@override@JsonKey(name: 'stock_quantity_before') final  String? stockQuantityBefore;
@override@JsonKey(name: 'stock_quantity_after') final  String? stockQuantityAfter;
@override@JsonKey(name: 'line_total_before') final  String? lineTotalBefore;
@override@JsonKey(name: 'line_total_after') final  String? lineTotalAfter;

/// Create a copy of LineEditPreviewLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LineEditPreviewLineCopyWith<_LineEditPreviewLine> get copyWith => __$LineEditPreviewLineCopyWithImpl<_LineEditPreviewLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LineEditPreviewLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LineEditPreviewLine&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.stockUnit, stockUnit) || other.stockUnit == stockUnit)&&(identical(other.quantityBefore, quantityBefore) || other.quantityBefore == quantityBefore)&&(identical(other.quantityAfter, quantityAfter) || other.quantityAfter == quantityAfter)&&(identical(other.stockQuantityBefore, stockQuantityBefore) || other.stockQuantityBefore == stockQuantityBefore)&&(identical(other.stockQuantityAfter, stockQuantityAfter) || other.stockQuantityAfter == stockQuantityAfter)&&(identical(other.lineTotalBefore, lineTotalBefore) || other.lineTotalBefore == lineTotalBefore)&&(identical(other.lineTotalAfter, lineTotalAfter) || other.lineTotalAfter == lineTotalAfter));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,unit,stockUnit,quantityBefore,quantityAfter,stockQuantityBefore,stockQuantityAfter,lineTotalBefore,lineTotalAfter);
}

@override
String toString() {
    return 'LineEditPreviewLine(id: $id, title: $title, unit: $unit, stockUnit: $stockUnit, quantityBefore: $quantityBefore, quantityAfter: $quantityAfter, stockQuantityBefore: $stockQuantityBefore, stockQuantityAfter: $stockQuantityAfter, lineTotalBefore: $lineTotalBefore, lineTotalAfter: $lineTotalAfter)';
}


}

/// @nodoc
abstract mixin class _$LineEditPreviewLineCopyWith<$Res> implements $LineEditPreviewLineCopyWith<$Res> {
  factory _$LineEditPreviewLineCopyWith(_LineEditPreviewLine value, $Res Function(_LineEditPreviewLine) _then) = __$LineEditPreviewLineCopyWithImpl;
@override @useResult
$Res call({
 int id, String title, String? unit,@JsonKey(name: 'stock_unit') String? stockUnit,@JsonKey(name: 'quantity_before') String quantityBefore,@JsonKey(name: 'quantity_after') String quantityAfter,@JsonKey(name: 'stock_quantity_before') String? stockQuantityBefore,@JsonKey(name: 'stock_quantity_after') String? stockQuantityAfter,@JsonKey(name: 'line_total_before') String? lineTotalBefore,@JsonKey(name: 'line_total_after') String? lineTotalAfter
});




}
/// @nodoc
class __$LineEditPreviewLineCopyWithImpl<$Res>
    implements _$LineEditPreviewLineCopyWith<$Res> {
  __$LineEditPreviewLineCopyWithImpl(this._self, this._then);

  final _LineEditPreviewLine _self;
  final $Res Function(_LineEditPreviewLine) _then;

/// Create a copy of LineEditPreviewLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? unit = freezed,Object? stockUnit = freezed,Object? quantityBefore = null,Object? quantityAfter = null,Object? stockQuantityBefore = freezed,Object? stockQuantityAfter = freezed,Object? lineTotalBefore = freezed,Object? lineTotalAfter = freezed,}) {
  return _then(_LineEditPreviewLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,stockUnit: freezed == stockUnit ? _self.stockUnit : stockUnit // ignore: cast_nullable_to_non_nullable
as String?,quantityBefore: null == quantityBefore ? _self.quantityBefore : quantityBefore // ignore: cast_nullable_to_non_nullable
as String,quantityAfter: null == quantityAfter ? _self.quantityAfter : quantityAfter // ignore: cast_nullable_to_non_nullable
as String,stockQuantityBefore: freezed == stockQuantityBefore ? _self.stockQuantityBefore : stockQuantityBefore // ignore: cast_nullable_to_non_nullable
as String?,stockQuantityAfter: freezed == stockQuantityAfter ? _self.stockQuantityAfter : stockQuantityAfter // ignore: cast_nullable_to_non_nullable
as String?,lineTotalBefore: freezed == lineTotalBefore ? _self.lineTotalBefore : lineTotalBefore // ignore: cast_nullable_to_non_nullable
as String?,lineTotalAfter: freezed == lineTotalAfter ? _self.lineTotalAfter : lineTotalAfter // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
