// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discounted_order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DiscountedOrder {

 int get id;@JsonKey(name: 'customer_name') String? get customerName;/// The day the report counts the order on: delivery, or settlement.
@JsonKey(name: 'recognized_on') String? get recognizedOn;/// What the order came to before the discount.
 String get gross; String get discount;@JsonKey(name: 'grand_total') String get grandTotal;/// The discount as a percentage of [gross], to one decimal.
@JsonKey(name: 'discount_share') String? get discountShare;
/// Create a copy of DiscountedOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscountedOrderCopyWith<DiscountedOrder> get copyWith => _$DiscountedOrderCopyWithImpl<DiscountedOrder>(this as DiscountedOrder, _$identity);

  /// Serializes this DiscountedOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DiscountedOrder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscountedOrder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.customerName, _this.customerName) || other.customerName == _this.customerName)&&(identical(other.recognizedOn, _this.recognizedOn) || other.recognizedOn == _this.recognizedOn)&&(identical(other.gross, _this.gross) || other.gross == _this.gross)&&(identical(other.discount, _this.discount) || other.discount == _this.discount)&&(identical(other.grandTotal, _this.grandTotal) || other.grandTotal == _this.grandTotal)&&(identical(other.discountShare, _this.discountShare) || other.discountShare == _this.discountShare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DiscountedOrder;
  return Object.hash(runtimeType,_this.id,_this.customerName,_this.recognizedOn,_this.gross,_this.discount,_this.grandTotal,_this.discountShare);
}

@override
String toString() {
  final _this = this as DiscountedOrder;
  return 'DiscountedOrder(id: ${_this.id}, customerName: ${_this.customerName}, recognizedOn: ${_this.recognizedOn}, gross: ${_this.gross}, discount: ${_this.discount}, grandTotal: ${_this.grandTotal}, discountShare: ${_this.discountShare})';
}


}

/// @nodoc
abstract mixin class $DiscountedOrderCopyWith<$Res>  {
  factory $DiscountedOrderCopyWith(DiscountedOrder value, $Res Function(DiscountedOrder) _then) = _$DiscountedOrderCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'customer_name') String? customerName,@JsonKey(name: 'recognized_on') String? recognizedOn, String gross, String discount,@JsonKey(name: 'grand_total') String grandTotal,@JsonKey(name: 'discount_share') String? discountShare
});




}
/// @nodoc
class _$DiscountedOrderCopyWithImpl<$Res>
    implements $DiscountedOrderCopyWith<$Res> {
  _$DiscountedOrderCopyWithImpl(this._self, this._then);

  final DiscountedOrder _self;
  final $Res Function(DiscountedOrder) _then;

/// Create a copy of DiscountedOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? customerName = freezed,Object? recognizedOn = freezed,Object? gross = null,Object? discount = null,Object? grandTotal = null,Object? discountShare = freezed,}) {
  return _then(DiscountedOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,customerName: freezed == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String?,recognizedOn: freezed == recognizedOn ? _self.recognizedOn : recognizedOn // ignore: cast_nullable_to_non_nullable
as String?,gross: null == gross ? _self.gross : gross // ignore: cast_nullable_to_non_nullable
as String,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as String,grandTotal: null == grandTotal ? _self.grandTotal : grandTotal // ignore: cast_nullable_to_non_nullable
as String,discountShare: freezed == discountShare ? _self.discountShare : discountShare // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DiscountedOrder].
extension DiscountedOrderPatterns on DiscountedOrder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiscountedOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiscountedOrder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiscountedOrder value)  $default,){
final _that = this;
switch (_that) {
case _DiscountedOrder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiscountedOrder value)?  $default,){
final _that = this;
switch (_that) {
case _DiscountedOrder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'customer_name')  String? customerName, @JsonKey(name: 'recognized_on')  String? recognizedOn,  String gross,  String discount, @JsonKey(name: 'grand_total')  String grandTotal, @JsonKey(name: 'discount_share')  String? discountShare)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiscountedOrder() when $default != null:
return $default(_that.id,_that.customerName,_that.recognizedOn,_that.gross,_that.discount,_that.grandTotal,_that.discountShare);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'customer_name')  String? customerName, @JsonKey(name: 'recognized_on')  String? recognizedOn,  String gross,  String discount, @JsonKey(name: 'grand_total')  String grandTotal, @JsonKey(name: 'discount_share')  String? discountShare)  $default,) {final _that = this;
switch (_that) {
case _DiscountedOrder():
return $default(_that.id,_that.customerName,_that.recognizedOn,_that.gross,_that.discount,_that.grandTotal,_that.discountShare);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'customer_name')  String? customerName, @JsonKey(name: 'recognized_on')  String? recognizedOn,  String gross,  String discount, @JsonKey(name: 'grand_total')  String grandTotal, @JsonKey(name: 'discount_share')  String? discountShare)?  $default,) {final _that = this;
switch (_that) {
case _DiscountedOrder() when $default != null:
return $default(_that.id,_that.customerName,_that.recognizedOn,_that.gross,_that.discount,_that.grandTotal,_that.discountShare);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DiscountedOrder implements DiscountedOrder {
  const _DiscountedOrder({required this.id, @JsonKey(name: 'customer_name') this.customerName, @JsonKey(name: 'recognized_on') this.recognizedOn, required this.gross, required this.discount, @JsonKey(name: 'grand_total') required this.grandTotal, @JsonKey(name: 'discount_share') this.discountShare});
  factory _DiscountedOrder.fromJson(Map<String, dynamic> json) => _$DiscountedOrderFromJson(json);

@override final  int id;
@override@JsonKey(name: 'customer_name') final  String? customerName;
/// The day the report counts the order on: delivery, or settlement.
@override@JsonKey(name: 'recognized_on') final  String? recognizedOn;
/// What the order came to before the discount.
@override final  String gross;
@override final  String discount;
@override@JsonKey(name: 'grand_total') final  String grandTotal;
/// The discount as a percentage of [gross], to one decimal.
@override@JsonKey(name: 'discount_share') final  String? discountShare;

/// Create a copy of DiscountedOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiscountedOrderCopyWith<_DiscountedOrder> get copyWith => __$DiscountedOrderCopyWithImpl<_DiscountedOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DiscountedOrderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiscountedOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.recognizedOn, recognizedOn) || other.recognizedOn == recognizedOn)&&(identical(other.gross, gross) || other.gross == gross)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.grandTotal, grandTotal) || other.grandTotal == grandTotal)&&(identical(other.discountShare, discountShare) || other.discountShare == discountShare));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,customerName,recognizedOn,gross,discount,grandTotal,discountShare);
}

@override
String toString() {
    return 'DiscountedOrder(id: $id, customerName: $customerName, recognizedOn: $recognizedOn, gross: $gross, discount: $discount, grandTotal: $grandTotal, discountShare: $discountShare)';
}


}

/// @nodoc
abstract mixin class _$DiscountedOrderCopyWith<$Res> implements $DiscountedOrderCopyWith<$Res> {
  factory _$DiscountedOrderCopyWith(_DiscountedOrder value, $Res Function(_DiscountedOrder) _then) = __$DiscountedOrderCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'customer_name') String? customerName,@JsonKey(name: 'recognized_on') String? recognizedOn, String gross, String discount,@JsonKey(name: 'grand_total') String grandTotal,@JsonKey(name: 'discount_share') String? discountShare
});




}
/// @nodoc
class __$DiscountedOrderCopyWithImpl<$Res>
    implements _$DiscountedOrderCopyWith<$Res> {
  __$DiscountedOrderCopyWithImpl(this._self, this._then);

  final _DiscountedOrder _self;
  final $Res Function(_DiscountedOrder) _then;

/// Create a copy of DiscountedOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? customerName = freezed,Object? recognizedOn = freezed,Object? gross = null,Object? discount = null,Object? grandTotal = null,Object? discountShare = freezed,}) {
  return _then(_DiscountedOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,customerName: freezed == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String?,recognizedOn: freezed == recognizedOn ? _self.recognizedOn : recognizedOn // ignore: cast_nullable_to_non_nullable
as String?,gross: null == gross ? _self.gross : gross // ignore: cast_nullable_to_non_nullable
as String,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as String,grandTotal: null == grandTotal ? _self.grandTotal : grandTotal // ignore: cast_nullable_to_non_nullable
as String,discountShare: freezed == discountShare ? _self.discountShare : discountShare // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
