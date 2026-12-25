// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase_order_returnables.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PurchaseOrderReturnables {

 String get currency;/// The most the vendor may still hand back in money across all standing returns.
@JsonKey(name: 'refund_cap') String get refundCap;/// What is still here beyond the vendor's bill, in money: a return brings nothing for it.
@JsonKey(name: 'unbilled_value') String get unbilledValue;/// What the order still owes the vendor before this return, negative while a cash refund is
/// already due. Null on an order that does not count (from before the treasury, cancelled).
 String? get remaining; List<ReturnableWarehouse> get warehouses;
/// Create a copy of PurchaseOrderReturnables
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderReturnablesCopyWith<PurchaseOrderReturnables> get copyWith => _$PurchaseOrderReturnablesCopyWithImpl<PurchaseOrderReturnables>(this as PurchaseOrderReturnables, _$identity);

  /// Serializes this PurchaseOrderReturnables to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrderReturnables;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderReturnables&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.refundCap, _this.refundCap) || other.refundCap == _this.refundCap)&&(identical(other.unbilledValue, _this.unbilledValue) || other.unbilledValue == _this.unbilledValue)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining)&&const DeepCollectionEquality().equals(other.warehouses, _this.warehouses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseOrderReturnables;
  return Object.hash(runtimeType,_this.currency,_this.refundCap,_this.unbilledValue,_this.remaining,const DeepCollectionEquality().hash(_this.warehouses));
}

@override
String toString() {
  final _this = this as PurchaseOrderReturnables;
  return 'PurchaseOrderReturnables(currency: ${_this.currency}, refundCap: ${_this.refundCap}, unbilledValue: ${_this.unbilledValue}, remaining: ${_this.remaining}, warehouses: ${_this.warehouses})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderReturnablesCopyWith<$Res>  {
  factory $PurchaseOrderReturnablesCopyWith(PurchaseOrderReturnables value, $Res Function(PurchaseOrderReturnables) _then) = _$PurchaseOrderReturnablesCopyWithImpl;
@useResult
$Res call({
 String currency,@JsonKey(name: 'refund_cap') String refundCap,@JsonKey(name: 'unbilled_value') String unbilledValue, String? remaining, List<ReturnableWarehouse> warehouses
});




}
/// @nodoc
class _$PurchaseOrderReturnablesCopyWithImpl<$Res>
    implements $PurchaseOrderReturnablesCopyWith<$Res> {
  _$PurchaseOrderReturnablesCopyWithImpl(this._self, this._then);

  final PurchaseOrderReturnables _self;
  final $Res Function(PurchaseOrderReturnables) _then;

/// Create a copy of PurchaseOrderReturnables
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currency = null,Object? refundCap = null,Object? unbilledValue = null,Object? remaining = freezed,Object? warehouses = null,}) {
  return _then(PurchaseOrderReturnables(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,refundCap: null == refundCap ? _self.refundCap : refundCap // ignore: cast_nullable_to_non_nullable
as String,unbilledValue: null == unbilledValue ? _self.unbilledValue : unbilledValue // ignore: cast_nullable_to_non_nullable
as String,remaining: freezed == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as String?,warehouses: null == warehouses ? _self.warehouses : warehouses // ignore: cast_nullable_to_non_nullable
as List<ReturnableWarehouse>,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchaseOrderReturnables].
extension PurchaseOrderReturnablesPatterns on PurchaseOrderReturnables {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrderReturnables value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrderReturnables() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrderReturnables value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderReturnables():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrderReturnables value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderReturnables() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String currency, @JsonKey(name: 'refund_cap')  String refundCap, @JsonKey(name: 'unbilled_value')  String unbilledValue,  String? remaining,  List<ReturnableWarehouse> warehouses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrderReturnables() when $default != null:
return $default(_that.currency,_that.refundCap,_that.unbilledValue,_that.remaining,_that.warehouses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String currency, @JsonKey(name: 'refund_cap')  String refundCap, @JsonKey(name: 'unbilled_value')  String unbilledValue,  String? remaining,  List<ReturnableWarehouse> warehouses)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderReturnables():
return $default(_that.currency,_that.refundCap,_that.unbilledValue,_that.remaining,_that.warehouses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String currency, @JsonKey(name: 'refund_cap')  String refundCap, @JsonKey(name: 'unbilled_value')  String unbilledValue,  String? remaining,  List<ReturnableWarehouse> warehouses)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderReturnables() when $default != null:
return $default(_that.currency,_that.refundCap,_that.unbilledValue,_that.remaining,_that.warehouses);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseOrderReturnables implements PurchaseOrderReturnables {
  const _PurchaseOrderReturnables({this.currency = 'LYD', @JsonKey(name: 'refund_cap') this.refundCap = '0.00', @JsonKey(name: 'unbilled_value') this.unbilledValue = '0.00', this.remaining,  List<ReturnableWarehouse> warehouses = const <ReturnableWarehouse>[]}): _warehouses = warehouses;
  factory _PurchaseOrderReturnables.fromJson(Map<String, dynamic> json) => _$PurchaseOrderReturnablesFromJson(json);

@override@JsonKey() final  String currency;
/// The most the vendor may still hand back in money across all standing returns.
@override@JsonKey(name: 'refund_cap') final  String refundCap;
/// What is still here beyond the vendor's bill, in money: a return brings nothing for it.
@override@JsonKey(name: 'unbilled_value') final  String unbilledValue;
/// What the order still owes the vendor before this return, negative while a cash refund is
/// already due. Null on an order that does not count (from before the treasury, cancelled).
@override final  String? remaining;
 final  List<ReturnableWarehouse> _warehouses;
@override@JsonKey() List<ReturnableWarehouse> get warehouses {
  if (_warehouses is EqualUnmodifiableListView) return _warehouses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warehouses);
}


/// Create a copy of PurchaseOrderReturnables
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderReturnablesCopyWith<_PurchaseOrderReturnables> get copyWith => __$PurchaseOrderReturnablesCopyWithImpl<_PurchaseOrderReturnables>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderReturnablesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderReturnables&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.refundCap, refundCap) || other.refundCap == refundCap)&&(identical(other.unbilledValue, unbilledValue) || other.unbilledValue == unbilledValue)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&const DeepCollectionEquality().equals(other.warehouses, _warehouses));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,currency,refundCap,unbilledValue,remaining,const DeepCollectionEquality().hash(_warehouses));
}

@override
String toString() {
    return 'PurchaseOrderReturnables(currency: $currency, refundCap: $refundCap, unbilledValue: $unbilledValue, remaining: $remaining, warehouses: $warehouses)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderReturnablesCopyWith<$Res> implements $PurchaseOrderReturnablesCopyWith<$Res> {
  factory _$PurchaseOrderReturnablesCopyWith(_PurchaseOrderReturnables value, $Res Function(_PurchaseOrderReturnables) _then) = __$PurchaseOrderReturnablesCopyWithImpl;
@override @useResult
$Res call({
 String currency,@JsonKey(name: 'refund_cap') String refundCap,@JsonKey(name: 'unbilled_value') String unbilledValue, String? remaining, List<ReturnableWarehouse> warehouses
});




}
/// @nodoc
class __$PurchaseOrderReturnablesCopyWithImpl<$Res>
    implements _$PurchaseOrderReturnablesCopyWith<$Res> {
  __$PurchaseOrderReturnablesCopyWithImpl(this._self, this._then);

  final _PurchaseOrderReturnables _self;
  final $Res Function(_PurchaseOrderReturnables) _then;

/// Create a copy of PurchaseOrderReturnables
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currency = null,Object? refundCap = null,Object? unbilledValue = null,Object? remaining = freezed,Object? warehouses = null,}) {
  return _then(_PurchaseOrderReturnables(
currency: null == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String,refundCap: null == refundCap ? _self.refundCap : refundCap // ignore: cast_nullable_to_non_nullable
as String,unbilledValue: null == unbilledValue ? _self.unbilledValue : unbilledValue // ignore: cast_nullable_to_non_nullable
as String,remaining: freezed == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as String?,warehouses: null == warehouses ? _self._warehouses : warehouses // ignore: cast_nullable_to_non_nullable
as List<ReturnableWarehouse>,
  ));
}


}


/// @nodoc
mixin _$ReturnableWarehouse {

 int get id; String get name; List<ReturnableLine> get lines;
/// Create a copy of ReturnableWarehouse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReturnableWarehouseCopyWith<ReturnableWarehouse> get copyWith => _$ReturnableWarehouseCopyWithImpl<ReturnableWarehouse>(this as ReturnableWarehouse, _$identity);

  /// Serializes this ReturnableWarehouse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReturnableWarehouse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReturnableWarehouse&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.lines, _this.lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReturnableWarehouse;
  return Object.hash(runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.lines));
}

@override
String toString() {
  final _this = this as ReturnableWarehouse;
  return 'ReturnableWarehouse(id: ${_this.id}, name: ${_this.name}, lines: ${_this.lines})';
}


}

/// @nodoc
abstract mixin class $ReturnableWarehouseCopyWith<$Res>  {
  factory $ReturnableWarehouseCopyWith(ReturnableWarehouse value, $Res Function(ReturnableWarehouse) _then) = _$ReturnableWarehouseCopyWithImpl;
@useResult
$Res call({
 int id, String name, List<ReturnableLine> lines
});




}
/// @nodoc
class _$ReturnableWarehouseCopyWithImpl<$Res>
    implements $ReturnableWarehouseCopyWith<$Res> {
  _$ReturnableWarehouseCopyWithImpl(this._self, this._then);

  final ReturnableWarehouse _self;
  final $Res Function(ReturnableWarehouse) _then;

/// Create a copy of ReturnableWarehouse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? lines = null,}) {
  return _then(ReturnableWarehouse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<ReturnableLine>,
  ));
}

}


/// Adds pattern-matching-related methods to [ReturnableWarehouse].
extension ReturnableWarehousePatterns on ReturnableWarehouse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReturnableWarehouse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReturnableWarehouse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReturnableWarehouse value)  $default,){
final _that = this;
switch (_that) {
case _ReturnableWarehouse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReturnableWarehouse value)?  $default,){
final _that = this;
switch (_that) {
case _ReturnableWarehouse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  List<ReturnableLine> lines)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReturnableWarehouse() when $default != null:
return $default(_that.id,_that.name,_that.lines);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  List<ReturnableLine> lines)  $default,) {final _that = this;
switch (_that) {
case _ReturnableWarehouse():
return $default(_that.id,_that.name,_that.lines);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  List<ReturnableLine> lines)?  $default,) {final _that = this;
switch (_that) {
case _ReturnableWarehouse() when $default != null:
return $default(_that.id,_that.name,_that.lines);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReturnableWarehouse implements ReturnableWarehouse {
  const _ReturnableWarehouse({required this.id, required this.name,  List<ReturnableLine> lines = const <ReturnableLine>[]}): _lines = lines;
  factory _ReturnableWarehouse.fromJson(Map<String, dynamic> json) => _$ReturnableWarehouseFromJson(json);

@override final  int id;
@override final  String name;
 final  List<ReturnableLine> _lines;
@override@JsonKey() List<ReturnableLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}


/// Create a copy of ReturnableWarehouse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReturnableWarehouseCopyWith<_ReturnableWarehouse> get copyWith => __$ReturnableWarehouseCopyWithImpl<_ReturnableWarehouse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReturnableWarehouseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReturnableWarehouse&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.lines, _lines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_lines));
}

@override
String toString() {
    return 'ReturnableWarehouse(id: $id, name: $name, lines: $lines)';
}


}

/// @nodoc
abstract mixin class _$ReturnableWarehouseCopyWith<$Res> implements $ReturnableWarehouseCopyWith<$Res> {
  factory _$ReturnableWarehouseCopyWith(_ReturnableWarehouse value, $Res Function(_ReturnableWarehouse) _then) = __$ReturnableWarehouseCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, List<ReturnableLine> lines
});




}
/// @nodoc
class __$ReturnableWarehouseCopyWithImpl<$Res>
    implements _$ReturnableWarehouseCopyWith<$Res> {
  __$ReturnableWarehouseCopyWithImpl(this._self, this._then);

  final _ReturnableWarehouse _self;
  final $Res Function(_ReturnableWarehouse) _then;

/// Create a copy of ReturnableWarehouse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? lines = null,}) {
  return _then(_ReturnableWarehouse(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<ReturnableLine>,
  ));
}


}


/// @nodoc
mixin _$ReturnableLine {

@JsonKey(name: 'purchase_order_item_id') int get purchaseOrderItemId;@JsonKey(name: 'stock_item_id') int get stockItemId;@JsonKey(name: 'returnable_quantity') String get returnableQuantity;/// How many of the line's units came beyond what was ordered and have not gone back. They are
/// free only up to the order's [PurchaseOrderReturnables.unbilledValue].
@JsonKey(name: 'unbilled_quantity') String get unbilledQuantity;/// What the vendor billed per unit.
@JsonKey(name: 'unit_price') String get unitPrice;/// The line's fair share of the bill's costs per unit, at eight decimals.
@JsonKey(name: 'unit_cost_share') String get unitCostShare;/// An older investor deal's line: it cannot go back.
@JsonKey(name: 'is_funded') bool get isFunded;/// The investment fund's line: it can go back, and its refund goes to the fund's cash.
@JsonKey(name: 'is_fund_line') bool get isFundLine;
/// Create a copy of ReturnableLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReturnableLineCopyWith<ReturnableLine> get copyWith => _$ReturnableLineCopyWithImpl<ReturnableLine>(this as ReturnableLine, _$identity);

  /// Serializes this ReturnableLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReturnableLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReturnableLine&&(identical(other.purchaseOrderItemId, _this.purchaseOrderItemId) || other.purchaseOrderItemId == _this.purchaseOrderItemId)&&(identical(other.stockItemId, _this.stockItemId) || other.stockItemId == _this.stockItemId)&&(identical(other.returnableQuantity, _this.returnableQuantity) || other.returnableQuantity == _this.returnableQuantity)&&(identical(other.unbilledQuantity, _this.unbilledQuantity) || other.unbilledQuantity == _this.unbilledQuantity)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice)&&(identical(other.unitCostShare, _this.unitCostShare) || other.unitCostShare == _this.unitCostShare)&&(identical(other.isFunded, _this.isFunded) || other.isFunded == _this.isFunded)&&(identical(other.isFundLine, _this.isFundLine) || other.isFundLine == _this.isFundLine));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReturnableLine;
  return Object.hash(runtimeType,_this.purchaseOrderItemId,_this.stockItemId,_this.returnableQuantity,_this.unbilledQuantity,_this.unitPrice,_this.unitCostShare,_this.isFunded,_this.isFundLine);
}

@override
String toString() {
  final _this = this as ReturnableLine;
  return 'ReturnableLine(purchaseOrderItemId: ${_this.purchaseOrderItemId}, stockItemId: ${_this.stockItemId}, returnableQuantity: ${_this.returnableQuantity}, unbilledQuantity: ${_this.unbilledQuantity}, unitPrice: ${_this.unitPrice}, unitCostShare: ${_this.unitCostShare}, isFunded: ${_this.isFunded}, isFundLine: ${_this.isFundLine})';
}


}

/// @nodoc
abstract mixin class $ReturnableLineCopyWith<$Res>  {
  factory $ReturnableLineCopyWith(ReturnableLine value, $Res Function(ReturnableLine) _then) = _$ReturnableLineCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'purchase_order_item_id') int purchaseOrderItemId,@JsonKey(name: 'stock_item_id') int stockItemId,@JsonKey(name: 'returnable_quantity') String returnableQuantity,@JsonKey(name: 'unbilled_quantity') String unbilledQuantity,@JsonKey(name: 'unit_price') String unitPrice,@JsonKey(name: 'unit_cost_share') String unitCostShare,@JsonKey(name: 'is_funded') bool isFunded,@JsonKey(name: 'is_fund_line') bool isFundLine
});




}
/// @nodoc
class _$ReturnableLineCopyWithImpl<$Res>
    implements $ReturnableLineCopyWith<$Res> {
  _$ReturnableLineCopyWithImpl(this._self, this._then);

  final ReturnableLine _self;
  final $Res Function(ReturnableLine) _then;

/// Create a copy of ReturnableLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? purchaseOrderItemId = null,Object? stockItemId = null,Object? returnableQuantity = null,Object? unbilledQuantity = null,Object? unitPrice = null,Object? unitCostShare = null,Object? isFunded = null,Object? isFundLine = null,}) {
  return _then(ReturnableLine(
purchaseOrderItemId: null == purchaseOrderItemId ? _self.purchaseOrderItemId : purchaseOrderItemId // ignore: cast_nullable_to_non_nullable
as int,stockItemId: null == stockItemId ? _self.stockItemId : stockItemId // ignore: cast_nullable_to_non_nullable
as int,returnableQuantity: null == returnableQuantity ? _self.returnableQuantity : returnableQuantity // ignore: cast_nullable_to_non_nullable
as String,unbilledQuantity: null == unbilledQuantity ? _self.unbilledQuantity : unbilledQuantity // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String,unitCostShare: null == unitCostShare ? _self.unitCostShare : unitCostShare // ignore: cast_nullable_to_non_nullable
as String,isFunded: null == isFunded ? _self.isFunded : isFunded // ignore: cast_nullable_to_non_nullable
as bool,isFundLine: null == isFundLine ? _self.isFundLine : isFundLine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReturnableLine].
extension ReturnableLinePatterns on ReturnableLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReturnableLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReturnableLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReturnableLine value)  $default,){
final _that = this;
switch (_that) {
case _ReturnableLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReturnableLine value)?  $default,){
final _that = this;
switch (_that) {
case _ReturnableLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'purchase_order_item_id')  int purchaseOrderItemId, @JsonKey(name: 'stock_item_id')  int stockItemId, @JsonKey(name: 'returnable_quantity')  String returnableQuantity, @JsonKey(name: 'unbilled_quantity')  String unbilledQuantity, @JsonKey(name: 'unit_price')  String unitPrice, @JsonKey(name: 'unit_cost_share')  String unitCostShare, @JsonKey(name: 'is_funded')  bool isFunded, @JsonKey(name: 'is_fund_line')  bool isFundLine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReturnableLine() when $default != null:
return $default(_that.purchaseOrderItemId,_that.stockItemId,_that.returnableQuantity,_that.unbilledQuantity,_that.unitPrice,_that.unitCostShare,_that.isFunded,_that.isFundLine);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'purchase_order_item_id')  int purchaseOrderItemId, @JsonKey(name: 'stock_item_id')  int stockItemId, @JsonKey(name: 'returnable_quantity')  String returnableQuantity, @JsonKey(name: 'unbilled_quantity')  String unbilledQuantity, @JsonKey(name: 'unit_price')  String unitPrice, @JsonKey(name: 'unit_cost_share')  String unitCostShare, @JsonKey(name: 'is_funded')  bool isFunded, @JsonKey(name: 'is_fund_line')  bool isFundLine)  $default,) {final _that = this;
switch (_that) {
case _ReturnableLine():
return $default(_that.purchaseOrderItemId,_that.stockItemId,_that.returnableQuantity,_that.unbilledQuantity,_that.unitPrice,_that.unitCostShare,_that.isFunded,_that.isFundLine);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'purchase_order_item_id')  int purchaseOrderItemId, @JsonKey(name: 'stock_item_id')  int stockItemId, @JsonKey(name: 'returnable_quantity')  String returnableQuantity, @JsonKey(name: 'unbilled_quantity')  String unbilledQuantity, @JsonKey(name: 'unit_price')  String unitPrice, @JsonKey(name: 'unit_cost_share')  String unitCostShare, @JsonKey(name: 'is_funded')  bool isFunded, @JsonKey(name: 'is_fund_line')  bool isFundLine)?  $default,) {final _that = this;
switch (_that) {
case _ReturnableLine() when $default != null:
return $default(_that.purchaseOrderItemId,_that.stockItemId,_that.returnableQuantity,_that.unbilledQuantity,_that.unitPrice,_that.unitCostShare,_that.isFunded,_that.isFundLine);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReturnableLine implements ReturnableLine {
  const _ReturnableLine({@JsonKey(name: 'purchase_order_item_id') required this.purchaseOrderItemId, @JsonKey(name: 'stock_item_id') required this.stockItemId, @JsonKey(name: 'returnable_quantity') required this.returnableQuantity, @JsonKey(name: 'unbilled_quantity') this.unbilledQuantity = '0.000', @JsonKey(name: 'unit_price') required this.unitPrice, @JsonKey(name: 'unit_cost_share') required this.unitCostShare, @JsonKey(name: 'is_funded') this.isFunded = false, @JsonKey(name: 'is_fund_line') this.isFundLine = false});
  factory _ReturnableLine.fromJson(Map<String, dynamic> json) => _$ReturnableLineFromJson(json);

@override@JsonKey(name: 'purchase_order_item_id') final  int purchaseOrderItemId;
@override@JsonKey(name: 'stock_item_id') final  int stockItemId;
@override@JsonKey(name: 'returnable_quantity') final  String returnableQuantity;
/// How many of the line's units came beyond what was ordered and have not gone back. They are
/// free only up to the order's [PurchaseOrderReturnables.unbilledValue].
@override@JsonKey(name: 'unbilled_quantity') final  String unbilledQuantity;
/// What the vendor billed per unit.
@override@JsonKey(name: 'unit_price') final  String unitPrice;
/// The line's fair share of the bill's costs per unit, at eight decimals.
@override@JsonKey(name: 'unit_cost_share') final  String unitCostShare;
/// An older investor deal's line: it cannot go back.
@override@JsonKey(name: 'is_funded') final  bool isFunded;
/// The investment fund's line: it can go back, and its refund goes to the fund's cash.
@override@JsonKey(name: 'is_fund_line') final  bool isFundLine;

/// Create a copy of ReturnableLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReturnableLineCopyWith<_ReturnableLine> get copyWith => __$ReturnableLineCopyWithImpl<_ReturnableLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReturnableLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReturnableLine&&(identical(other.purchaseOrderItemId, purchaseOrderItemId) || other.purchaseOrderItemId == purchaseOrderItemId)&&(identical(other.stockItemId, stockItemId) || other.stockItemId == stockItemId)&&(identical(other.returnableQuantity, returnableQuantity) || other.returnableQuantity == returnableQuantity)&&(identical(other.unbilledQuantity, unbilledQuantity) || other.unbilledQuantity == unbilledQuantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.unitCostShare, unitCostShare) || other.unitCostShare == unitCostShare)&&(identical(other.isFunded, isFunded) || other.isFunded == isFunded)&&(identical(other.isFundLine, isFundLine) || other.isFundLine == isFundLine));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,purchaseOrderItemId,stockItemId,returnableQuantity,unbilledQuantity,unitPrice,unitCostShare,isFunded,isFundLine);
}

@override
String toString() {
    return 'ReturnableLine(purchaseOrderItemId: $purchaseOrderItemId, stockItemId: $stockItemId, returnableQuantity: $returnableQuantity, unbilledQuantity: $unbilledQuantity, unitPrice: $unitPrice, unitCostShare: $unitCostShare, isFunded: $isFunded, isFundLine: $isFundLine)';
}


}

/// @nodoc
abstract mixin class _$ReturnableLineCopyWith<$Res> implements $ReturnableLineCopyWith<$Res> {
  factory _$ReturnableLineCopyWith(_ReturnableLine value, $Res Function(_ReturnableLine) _then) = __$ReturnableLineCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'purchase_order_item_id') int purchaseOrderItemId,@JsonKey(name: 'stock_item_id') int stockItemId,@JsonKey(name: 'returnable_quantity') String returnableQuantity,@JsonKey(name: 'unbilled_quantity') String unbilledQuantity,@JsonKey(name: 'unit_price') String unitPrice,@JsonKey(name: 'unit_cost_share') String unitCostShare,@JsonKey(name: 'is_funded') bool isFunded,@JsonKey(name: 'is_fund_line') bool isFundLine
});




}
/// @nodoc
class __$ReturnableLineCopyWithImpl<$Res>
    implements _$ReturnableLineCopyWith<$Res> {
  __$ReturnableLineCopyWithImpl(this._self, this._then);

  final _ReturnableLine _self;
  final $Res Function(_ReturnableLine) _then;

/// Create a copy of ReturnableLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? purchaseOrderItemId = null,Object? stockItemId = null,Object? returnableQuantity = null,Object? unbilledQuantity = null,Object? unitPrice = null,Object? unitCostShare = null,Object? isFunded = null,Object? isFundLine = null,}) {
  return _then(_ReturnableLine(
purchaseOrderItemId: null == purchaseOrderItemId ? _self.purchaseOrderItemId : purchaseOrderItemId // ignore: cast_nullable_to_non_nullable
as int,stockItemId: null == stockItemId ? _self.stockItemId : stockItemId // ignore: cast_nullable_to_non_nullable
as int,returnableQuantity: null == returnableQuantity ? _self.returnableQuantity : returnableQuantity // ignore: cast_nullable_to_non_nullable
as String,unbilledQuantity: null == unbilledQuantity ? _self.unbilledQuantity : unbilledQuantity // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as String,unitCostShare: null == unitCostShare ? _self.unitCostShare : unitCostShare // ignore: cast_nullable_to_non_nullable
as String,isFunded: null == isFunded ? _self.isFunded : isFunded // ignore: cast_nullable_to_non_nullable
as bool,isFundLine: null == isFundLine ? _self.isFundLine : isFundLine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
