// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_bundle.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OrderBundle {

 int get id;/// `G12` — the bundle's number, said out loud like an order's.
 String get code;@JsonKey(name: 'customer_id') int get customerId; Customer? get customer; String? get notes;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'orders_count') int get ordersCount;@JsonKey(name: 'status_counts') Map<String, int> get statusCounts; OrderBundleTotals get totals;/// Null only from a server older than this field.
 BundleReadiness? get readiness; List<Order> get orders;
/// Create a copy of OrderBundle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderBundleCopyWith<OrderBundle> get copyWith => _$OrderBundleCopyWithImpl<OrderBundle>(this as OrderBundle, _$identity);

  /// Serializes this OrderBundle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderBundle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderBundle&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.customer, _this.customer) || other.customer == _this.customer)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.ordersCount, _this.ordersCount) || other.ordersCount == _this.ordersCount)&&const DeepCollectionEquality().equals(other.statusCounts, _this.statusCounts)&&(identical(other.totals, _this.totals) || other.totals == _this.totals)&&(identical(other.readiness, _this.readiness) || other.readiness == _this.readiness)&&const DeepCollectionEquality().equals(other.orders, _this.orders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderBundle;
  return Object.hash(runtimeType,_this.id,_this.code,_this.customerId,_this.customer,_this.notes,_this.createdAt,_this.ordersCount,const DeepCollectionEquality().hash(_this.statusCounts),_this.totals,_this.readiness,const DeepCollectionEquality().hash(_this.orders));
}

@override
String toString() {
  final _this = this as OrderBundle;
  return 'OrderBundle(id: ${_this.id}, code: ${_this.code}, customerId: ${_this.customerId}, customer: ${_this.customer}, notes: ${_this.notes}, createdAt: ${_this.createdAt}, ordersCount: ${_this.ordersCount}, statusCounts: ${_this.statusCounts}, totals: ${_this.totals}, readiness: ${_this.readiness}, orders: ${_this.orders})';
}


}

/// @nodoc
abstract mixin class $OrderBundleCopyWith<$Res>  {
  factory $OrderBundleCopyWith(OrderBundle value, $Res Function(OrderBundle) _then) = _$OrderBundleCopyWithImpl;
@useResult
$Res call({
 int id, String code,@JsonKey(name: 'customer_id') int customerId, Customer? customer, String? notes,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'orders_count') int ordersCount,@JsonKey(name: 'status_counts') Map<String, int> statusCounts, OrderBundleTotals totals, BundleReadiness? readiness, List<Order> orders
});


$CustomerCopyWith<$Res>? get customer;$OrderBundleTotalsCopyWith<$Res> get totals;$BundleReadinessCopyWith<$Res>? get readiness;

}
/// @nodoc
class _$OrderBundleCopyWithImpl<$Res>
    implements $OrderBundleCopyWith<$Res> {
  _$OrderBundleCopyWithImpl(this._self, this._then);

  final OrderBundle _self;
  final $Res Function(OrderBundle) _then;

/// Create a copy of OrderBundle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? customerId = null,Object? customer = freezed,Object? notes = freezed,Object? createdAt = freezed,Object? ordersCount = null,Object? statusCounts = null,Object? totals = null,Object? readiness = freezed,Object? orders = null,}) {
  return _then(OrderBundle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int,customer: freezed == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as Customer?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ordersCount: null == ordersCount ? _self.ordersCount : ordersCount // ignore: cast_nullable_to_non_nullable
as int,statusCounts: null == statusCounts ? _self.statusCounts : statusCounts // ignore: cast_nullable_to_non_nullable
as Map<String, int>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as OrderBundleTotals,readiness: freezed == readiness ? _self.readiness : readiness // ignore: cast_nullable_to_non_nullable
as BundleReadiness?,orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<Order>,
  ));
}
/// Create a copy of OrderBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerCopyWith<$Res>? get customer {
    if (_self.customer == null) {
    return null;
  }

  return $CustomerCopyWith<$Res>(_self.customer!, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of OrderBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderBundleTotalsCopyWith<$Res> get totals {
  
  return $OrderBundleTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}/// Create a copy of OrderBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BundleReadinessCopyWith<$Res>? get readiness {
    if (_self.readiness == null) {
    return null;
  }

  return $BundleReadinessCopyWith<$Res>(_self.readiness!, (value) {
    return _then(_self.copyWith(readiness: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderBundle].
extension OrderBundlePatterns on OrderBundle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderBundle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderBundle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderBundle value)  $default,){
final _that = this;
switch (_that) {
case _OrderBundle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderBundle value)?  $default,){
final _that = this;
switch (_that) {
case _OrderBundle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String code, @JsonKey(name: 'customer_id')  int customerId,  Customer? customer,  String? notes, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'orders_count')  int ordersCount, @JsonKey(name: 'status_counts')  Map<String, int> statusCounts,  OrderBundleTotals totals,  BundleReadiness? readiness,  List<Order> orders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderBundle() when $default != null:
return $default(_that.id,_that.code,_that.customerId,_that.customer,_that.notes,_that.createdAt,_that.ordersCount,_that.statusCounts,_that.totals,_that.readiness,_that.orders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String code, @JsonKey(name: 'customer_id')  int customerId,  Customer? customer,  String? notes, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'orders_count')  int ordersCount, @JsonKey(name: 'status_counts')  Map<String, int> statusCounts,  OrderBundleTotals totals,  BundleReadiness? readiness,  List<Order> orders)  $default,) {final _that = this;
switch (_that) {
case _OrderBundle():
return $default(_that.id,_that.code,_that.customerId,_that.customer,_that.notes,_that.createdAt,_that.ordersCount,_that.statusCounts,_that.totals,_that.readiness,_that.orders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String code, @JsonKey(name: 'customer_id')  int customerId,  Customer? customer,  String? notes, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'orders_count')  int ordersCount, @JsonKey(name: 'status_counts')  Map<String, int> statusCounts,  OrderBundleTotals totals,  BundleReadiness? readiness,  List<Order> orders)?  $default,) {final _that = this;
switch (_that) {
case _OrderBundle() when $default != null:
return $default(_that.id,_that.code,_that.customerId,_that.customer,_that.notes,_that.createdAt,_that.ordersCount,_that.statusCounts,_that.totals,_that.readiness,_that.orders);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderBundle implements OrderBundle {
  const _OrderBundle({required this.id, required this.code, @JsonKey(name: 'customer_id') required this.customerId, this.customer, this.notes, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'orders_count') required this.ordersCount, @JsonKey(name: 'status_counts')  Map<String, int> statusCounts = const <String, int>{}, required this.totals, this.readiness,  List<Order> orders = const <Order>[]}): _statusCounts = statusCounts,_orders = orders;
  factory _OrderBundle.fromJson(Map<String, dynamic> json) => _$OrderBundleFromJson(json);

@override final  int id;
/// `G12` — the bundle's number, said out loud like an order's.
@override final  String code;
@override@JsonKey(name: 'customer_id') final  int customerId;
@override final  Customer? customer;
@override final  String? notes;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'orders_count') final  int ordersCount;
 final  Map<String, int> _statusCounts;
@override@JsonKey(name: 'status_counts') Map<String, int> get statusCounts {
  if (_statusCounts is EqualUnmodifiableMapView) return _statusCounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_statusCounts);
}

@override final  OrderBundleTotals totals;
/// Null only from a server older than this field.
@override final  BundleReadiness? readiness;
 final  List<Order> _orders;
@override@JsonKey() List<Order> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}


/// Create a copy of OrderBundle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderBundleCopyWith<_OrderBundle> get copyWith => __$OrderBundleCopyWithImpl<_OrderBundle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderBundleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderBundle&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.customer, customer) || other.customer == customer)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.ordersCount, ordersCount) || other.ordersCount == ordersCount)&&const DeepCollectionEquality().equals(other.statusCounts, _statusCounts)&&(identical(other.totals, totals) || other.totals == totals)&&(identical(other.readiness, readiness) || other.readiness == readiness)&&const DeepCollectionEquality().equals(other.orders, _orders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,customerId,customer,notes,createdAt,ordersCount,const DeepCollectionEquality().hash(_statusCounts),totals,readiness,const DeepCollectionEquality().hash(_orders));
}

@override
String toString() {
    return 'OrderBundle(id: $id, code: $code, customerId: $customerId, customer: $customer, notes: $notes, createdAt: $createdAt, ordersCount: $ordersCount, statusCounts: $statusCounts, totals: $totals, readiness: $readiness, orders: $orders)';
}


}

/// @nodoc
abstract mixin class _$OrderBundleCopyWith<$Res> implements $OrderBundleCopyWith<$Res> {
  factory _$OrderBundleCopyWith(_OrderBundle value, $Res Function(_OrderBundle) _then) = __$OrderBundleCopyWithImpl;
@override @useResult
$Res call({
 int id, String code,@JsonKey(name: 'customer_id') int customerId, Customer? customer, String? notes,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'orders_count') int ordersCount,@JsonKey(name: 'status_counts') Map<String, int> statusCounts, OrderBundleTotals totals, BundleReadiness? readiness, List<Order> orders
});


@override $CustomerCopyWith<$Res>? get customer;@override $OrderBundleTotalsCopyWith<$Res> get totals;@override $BundleReadinessCopyWith<$Res>? get readiness;

}
/// @nodoc
class __$OrderBundleCopyWithImpl<$Res>
    implements _$OrderBundleCopyWith<$Res> {
  __$OrderBundleCopyWithImpl(this._self, this._then);

  final _OrderBundle _self;
  final $Res Function(_OrderBundle) _then;

/// Create a copy of OrderBundle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? customerId = null,Object? customer = freezed,Object? notes = freezed,Object? createdAt = freezed,Object? ordersCount = null,Object? statusCounts = null,Object? totals = null,Object? readiness = freezed,Object? orders = null,}) {
  return _then(_OrderBundle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,customerId: null == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int,customer: freezed == customer ? _self.customer : customer // ignore: cast_nullable_to_non_nullable
as Customer?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ordersCount: null == ordersCount ? _self.ordersCount : ordersCount // ignore: cast_nullable_to_non_nullable
as int,statusCounts: null == statusCounts ? _self._statusCounts : statusCounts // ignore: cast_nullable_to_non_nullable
as Map<String, int>,totals: null == totals ? _self.totals : totals // ignore: cast_nullable_to_non_nullable
as OrderBundleTotals,readiness: freezed == readiness ? _self.readiness : readiness // ignore: cast_nullable_to_non_nullable
as BundleReadiness?,orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<Order>,
  ));
}

/// Create a copy of OrderBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CustomerCopyWith<$Res>? get customer {
    if (_self.customer == null) {
    return null;
  }

  return $CustomerCopyWith<$Res>(_self.customer!, (value) {
    return _then(_self.copyWith(customer: value));
  });
}/// Create a copy of OrderBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderBundleTotalsCopyWith<$Res> get totals {
  
  return $OrderBundleTotalsCopyWith<$Res>(_self.totals, (value) {
    return _then(_self.copyWith(totals: value));
  });
}/// Create a copy of OrderBundle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BundleReadinessCopyWith<$Res>? get readiness {
    if (_self.readiness == null) {
    return null;
  }

  return $BundleReadinessCopyWith<$Res>(_self.readiness!, (value) {
    return _then(_self.copyWith(readiness: value));
  });
}
}


/// @nodoc
mixin _$OrderBundleTotals {

@JsonKey(name: 'grand_total') String get grandTotal;@JsonKey(name: 'paid_amount') String get paidAmount;@JsonKey(name: 'remaining_amount') String get remainingAmount;
/// Create a copy of OrderBundleTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderBundleTotalsCopyWith<OrderBundleTotals> get copyWith => _$OrderBundleTotalsCopyWithImpl<OrderBundleTotals>(this as OrderBundleTotals, _$identity);

  /// Serializes this OrderBundleTotals to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderBundleTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderBundleTotals&&(identical(other.grandTotal, _this.grandTotal) || other.grandTotal == _this.grandTotal)&&(identical(other.paidAmount, _this.paidAmount) || other.paidAmount == _this.paidAmount)&&(identical(other.remainingAmount, _this.remainingAmount) || other.remainingAmount == _this.remainingAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderBundleTotals;
  return Object.hash(runtimeType,_this.grandTotal,_this.paidAmount,_this.remainingAmount);
}

@override
String toString() {
  final _this = this as OrderBundleTotals;
  return 'OrderBundleTotals(grandTotal: ${_this.grandTotal}, paidAmount: ${_this.paidAmount}, remainingAmount: ${_this.remainingAmount})';
}


}

/// @nodoc
abstract mixin class $OrderBundleTotalsCopyWith<$Res>  {
  factory $OrderBundleTotalsCopyWith(OrderBundleTotals value, $Res Function(OrderBundleTotals) _then) = _$OrderBundleTotalsCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'grand_total') String grandTotal,@JsonKey(name: 'paid_amount') String paidAmount,@JsonKey(name: 'remaining_amount') String remainingAmount
});




}
/// @nodoc
class _$OrderBundleTotalsCopyWithImpl<$Res>
    implements $OrderBundleTotalsCopyWith<$Res> {
  _$OrderBundleTotalsCopyWithImpl(this._self, this._then);

  final OrderBundleTotals _self;
  final $Res Function(OrderBundleTotals) _then;

/// Create a copy of OrderBundleTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? grandTotal = null,Object? paidAmount = null,Object? remainingAmount = null,}) {
  return _then(OrderBundleTotals(
grandTotal: null == grandTotal ? _self.grandTotal : grandTotal // ignore: cast_nullable_to_non_nullable
as String,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as String,remainingAmount: null == remainingAmount ? _self.remainingAmount : remainingAmount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderBundleTotals].
extension OrderBundleTotalsPatterns on OrderBundleTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderBundleTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderBundleTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderBundleTotals value)  $default,){
final _that = this;
switch (_that) {
case _OrderBundleTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderBundleTotals value)?  $default,){
final _that = this;
switch (_that) {
case _OrderBundleTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'grand_total')  String grandTotal, @JsonKey(name: 'paid_amount')  String paidAmount, @JsonKey(name: 'remaining_amount')  String remainingAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderBundleTotals() when $default != null:
return $default(_that.grandTotal,_that.paidAmount,_that.remainingAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'grand_total')  String grandTotal, @JsonKey(name: 'paid_amount')  String paidAmount, @JsonKey(name: 'remaining_amount')  String remainingAmount)  $default,) {final _that = this;
switch (_that) {
case _OrderBundleTotals():
return $default(_that.grandTotal,_that.paidAmount,_that.remainingAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'grand_total')  String grandTotal, @JsonKey(name: 'paid_amount')  String paidAmount, @JsonKey(name: 'remaining_amount')  String remainingAmount)?  $default,) {final _that = this;
switch (_that) {
case _OrderBundleTotals() when $default != null:
return $default(_that.grandTotal,_that.paidAmount,_that.remainingAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderBundleTotals implements OrderBundleTotals {
  const _OrderBundleTotals({@JsonKey(name: 'grand_total') required this.grandTotal, @JsonKey(name: 'paid_amount') required this.paidAmount, @JsonKey(name: 'remaining_amount') required this.remainingAmount});
  factory _OrderBundleTotals.fromJson(Map<String, dynamic> json) => _$OrderBundleTotalsFromJson(json);

@override@JsonKey(name: 'grand_total') final  String grandTotal;
@override@JsonKey(name: 'paid_amount') final  String paidAmount;
@override@JsonKey(name: 'remaining_amount') final  String remainingAmount;

/// Create a copy of OrderBundleTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderBundleTotalsCopyWith<_OrderBundleTotals> get copyWith => __$OrderBundleTotalsCopyWithImpl<_OrderBundleTotals>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderBundleTotalsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderBundleTotals&&(identical(other.grandTotal, grandTotal) || other.grandTotal == grandTotal)&&(identical(other.paidAmount, paidAmount) || other.paidAmount == paidAmount)&&(identical(other.remainingAmount, remainingAmount) || other.remainingAmount == remainingAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,grandTotal,paidAmount,remainingAmount);
}

@override
String toString() {
    return 'OrderBundleTotals(grandTotal: $grandTotal, paidAmount: $paidAmount, remainingAmount: $remainingAmount)';
}


}

/// @nodoc
abstract mixin class _$OrderBundleTotalsCopyWith<$Res> implements $OrderBundleTotalsCopyWith<$Res> {
  factory _$OrderBundleTotalsCopyWith(_OrderBundleTotals value, $Res Function(_OrderBundleTotals) _then) = __$OrderBundleTotalsCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'grand_total') String grandTotal,@JsonKey(name: 'paid_amount') String paidAmount,@JsonKey(name: 'remaining_amount') String remainingAmount
});




}
/// @nodoc
class __$OrderBundleTotalsCopyWithImpl<$Res>
    implements _$OrderBundleTotalsCopyWith<$Res> {
  __$OrderBundleTotalsCopyWithImpl(this._self, this._then);

  final _OrderBundleTotals _self;
  final $Res Function(_OrderBundleTotals) _then;

/// Create a copy of OrderBundleTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? grandTotal = null,Object? paidAmount = null,Object? remainingAmount = null,}) {
  return _then(_OrderBundleTotals(
grandTotal: null == grandTotal ? _self.grandTotal : grandTotal // ignore: cast_nullable_to_non_nullable
as String,paidAmount: null == paidAmount ? _self.paidAmount : paidAmount // ignore: cast_nullable_to_non_nullable
as String,remainingAmount: null == remainingAmount ? _self.remainingAmount : remainingAmount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$OrderBundleRef {

 int get id; String get code;@JsonKey(name: 'orders_count') int get ordersCount;/// Null only from a server older than this field.
 BundleReadiness? get readiness;
/// Create a copy of OrderBundleRef
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderBundleRefCopyWith<OrderBundleRef> get copyWith => _$OrderBundleRefCopyWithImpl<OrderBundleRef>(this as OrderBundleRef, _$identity);

  /// Serializes this OrderBundleRef to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OrderBundleRef;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderBundleRef&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.ordersCount, _this.ordersCount) || other.ordersCount == _this.ordersCount)&&(identical(other.readiness, _this.readiness) || other.readiness == _this.readiness));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OrderBundleRef;
  return Object.hash(runtimeType,_this.id,_this.code,_this.ordersCount,_this.readiness);
}

@override
String toString() {
  final _this = this as OrderBundleRef;
  return 'OrderBundleRef(id: ${_this.id}, code: ${_this.code}, ordersCount: ${_this.ordersCount}, readiness: ${_this.readiness})';
}


}

/// @nodoc
abstract mixin class $OrderBundleRefCopyWith<$Res>  {
  factory $OrderBundleRefCopyWith(OrderBundleRef value, $Res Function(OrderBundleRef) _then) = _$OrderBundleRefCopyWithImpl;
@useResult
$Res call({
 int id, String code,@JsonKey(name: 'orders_count') int ordersCount, BundleReadiness? readiness
});


$BundleReadinessCopyWith<$Res>? get readiness;

}
/// @nodoc
class _$OrderBundleRefCopyWithImpl<$Res>
    implements $OrderBundleRefCopyWith<$Res> {
  _$OrderBundleRefCopyWithImpl(this._self, this._then);

  final OrderBundleRef _self;
  final $Res Function(OrderBundleRef) _then;

/// Create a copy of OrderBundleRef
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? code = null,Object? ordersCount = null,Object? readiness = freezed,}) {
  return _then(OrderBundleRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,ordersCount: null == ordersCount ? _self.ordersCount : ordersCount // ignore: cast_nullable_to_non_nullable
as int,readiness: freezed == readiness ? _self.readiness : readiness // ignore: cast_nullable_to_non_nullable
as BundleReadiness?,
  ));
}
/// Create a copy of OrderBundleRef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BundleReadinessCopyWith<$Res>? get readiness {
    if (_self.readiness == null) {
    return null;
  }

  return $BundleReadinessCopyWith<$Res>(_self.readiness!, (value) {
    return _then(_self.copyWith(readiness: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderBundleRef].
extension OrderBundleRefPatterns on OrderBundleRef {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderBundleRef value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderBundleRef() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderBundleRef value)  $default,){
final _that = this;
switch (_that) {
case _OrderBundleRef():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderBundleRef value)?  $default,){
final _that = this;
switch (_that) {
case _OrderBundleRef() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String code, @JsonKey(name: 'orders_count')  int ordersCount,  BundleReadiness? readiness)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderBundleRef() when $default != null:
return $default(_that.id,_that.code,_that.ordersCount,_that.readiness);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String code, @JsonKey(name: 'orders_count')  int ordersCount,  BundleReadiness? readiness)  $default,) {final _that = this;
switch (_that) {
case _OrderBundleRef():
return $default(_that.id,_that.code,_that.ordersCount,_that.readiness);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String code, @JsonKey(name: 'orders_count')  int ordersCount,  BundleReadiness? readiness)?  $default,) {final _that = this;
switch (_that) {
case _OrderBundleRef() when $default != null:
return $default(_that.id,_that.code,_that.ordersCount,_that.readiness);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OrderBundleRef implements OrderBundleRef {
  const _OrderBundleRef({required this.id, required this.code, @JsonKey(name: 'orders_count') required this.ordersCount, this.readiness});
  factory _OrderBundleRef.fromJson(Map<String, dynamic> json) => _$OrderBundleRefFromJson(json);

@override final  int id;
@override final  String code;
@override@JsonKey(name: 'orders_count') final  int ordersCount;
/// Null only from a server older than this field.
@override final  BundleReadiness? readiness;

/// Create a copy of OrderBundleRef
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderBundleRefCopyWith<_OrderBundleRef> get copyWith => __$OrderBundleRefCopyWithImpl<_OrderBundleRef>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OrderBundleRefToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderBundleRef&&(identical(other.id, id) || other.id == id)&&(identical(other.code, code) || other.code == code)&&(identical(other.ordersCount, ordersCount) || other.ordersCount == ordersCount)&&(identical(other.readiness, readiness) || other.readiness == readiness));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,code,ordersCount,readiness);
}

@override
String toString() {
    return 'OrderBundleRef(id: $id, code: $code, ordersCount: $ordersCount, readiness: $readiness)';
}


}

/// @nodoc
abstract mixin class _$OrderBundleRefCopyWith<$Res> implements $OrderBundleRefCopyWith<$Res> {
  factory _$OrderBundleRefCopyWith(_OrderBundleRef value, $Res Function(_OrderBundleRef) _then) = __$OrderBundleRefCopyWithImpl;
@override @useResult
$Res call({
 int id, String code,@JsonKey(name: 'orders_count') int ordersCount, BundleReadiness? readiness
});


@override $BundleReadinessCopyWith<$Res>? get readiness;

}
/// @nodoc
class __$OrderBundleRefCopyWithImpl<$Res>
    implements _$OrderBundleRefCopyWith<$Res> {
  __$OrderBundleRefCopyWithImpl(this._self, this._then);

  final _OrderBundleRef _self;
  final $Res Function(_OrderBundleRef) _then;

/// Create a copy of OrderBundleRef
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? code = null,Object? ordersCount = null,Object? readiness = freezed,}) {
  return _then(_OrderBundleRef(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,ordersCount: null == ordersCount ? _self.ordersCount : ordersCount // ignore: cast_nullable_to_non_nullable
as int,readiness: freezed == readiness ? _self.readiness : readiness // ignore: cast_nullable_to_non_nullable
as BundleReadiness?,
  ));
}

/// Create a copy of OrderBundleRef
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BundleReadinessCopyWith<$Res>? get readiness {
    if (_self.readiness == null) {
    return null;
  }

  return $BundleReadinessCopyWith<$Res>(_self.readiness!, (value) {
    return _then(_self.copyWith(readiness: value));
  });
}
}

// dart format on
