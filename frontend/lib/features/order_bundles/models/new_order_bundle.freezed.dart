// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'new_order_bundle.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NewOrderBundle {

@JsonKey(name: 'customer_id', includeIfNull: false) int? get customerId;@JsonKey(name: 'city_id', includeIfNull: false) int? get cityId;@JsonKey(name: 'region_id', includeIfNull: false) int? get regionId;@JsonKey(name: 'customer_shop_id', includeIfNull: false) int? get customerShopId;@JsonKey(name: 'recipient_name', includeIfNull: false) String? get recipientName;@JsonKey(name: 'recipient_phone', includeIfNull: false) String? get recipientPhone;@JsonKey(name: 'address_details', includeIfNull: false) String? get addressDetails;@JsonKey(name: 'delivery_paid_by', includeIfNull: false) String? get deliveryPaidBy;/// The bundle's own note. Not accepted when adding to an existing bundle.
@JsonKey(includeIfNull: false) String? get notes;@JsonKey(name: 'client_token', includeIfNull: false) String? get clientToken; List<BundledOrder> get orders;
/// Create a copy of NewOrderBundle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewOrderBundleCopyWith<NewOrderBundle> get copyWith => _$NewOrderBundleCopyWithImpl<NewOrderBundle>(this as NewOrderBundle, _$identity);

  /// Serializes this NewOrderBundle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NewOrderBundle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewOrderBundle&&(identical(other.customerId, _this.customerId) || other.customerId == _this.customerId)&&(identical(other.cityId, _this.cityId) || other.cityId == _this.cityId)&&(identical(other.regionId, _this.regionId) || other.regionId == _this.regionId)&&(identical(other.customerShopId, _this.customerShopId) || other.customerShopId == _this.customerShopId)&&(identical(other.recipientName, _this.recipientName) || other.recipientName == _this.recipientName)&&(identical(other.recipientPhone, _this.recipientPhone) || other.recipientPhone == _this.recipientPhone)&&(identical(other.addressDetails, _this.addressDetails) || other.addressDetails == _this.addressDetails)&&(identical(other.deliveryPaidBy, _this.deliveryPaidBy) || other.deliveryPaidBy == _this.deliveryPaidBy)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.clientToken, _this.clientToken) || other.clientToken == _this.clientToken)&&const DeepCollectionEquality().equals(other.orders, _this.orders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NewOrderBundle;
  return Object.hash(runtimeType,_this.customerId,_this.cityId,_this.regionId,_this.customerShopId,_this.recipientName,_this.recipientPhone,_this.addressDetails,_this.deliveryPaidBy,_this.notes,_this.clientToken,const DeepCollectionEquality().hash(_this.orders));
}

@override
String toString() {
  final _this = this as NewOrderBundle;
  return 'NewOrderBundle(customerId: ${_this.customerId}, cityId: ${_this.cityId}, regionId: ${_this.regionId}, customerShopId: ${_this.customerShopId}, recipientName: ${_this.recipientName}, recipientPhone: ${_this.recipientPhone}, addressDetails: ${_this.addressDetails}, deliveryPaidBy: ${_this.deliveryPaidBy}, notes: ${_this.notes}, clientToken: ${_this.clientToken}, orders: ${_this.orders})';
}


}

/// @nodoc
abstract mixin class $NewOrderBundleCopyWith<$Res>  {
  factory $NewOrderBundleCopyWith(NewOrderBundle value, $Res Function(NewOrderBundle) _then) = _$NewOrderBundleCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'customer_id', includeIfNull: false) int? customerId,@JsonKey(name: 'city_id', includeIfNull: false) int? cityId,@JsonKey(name: 'region_id', includeIfNull: false) int? regionId,@JsonKey(name: 'customer_shop_id', includeIfNull: false) int? customerShopId,@JsonKey(name: 'recipient_name', includeIfNull: false) String? recipientName,@JsonKey(name: 'recipient_phone', includeIfNull: false) String? recipientPhone,@JsonKey(name: 'address_details', includeIfNull: false) String? addressDetails,@JsonKey(name: 'delivery_paid_by', includeIfNull: false) String? deliveryPaidBy,@JsonKey(includeIfNull: false) String? notes,@JsonKey(name: 'client_token', includeIfNull: false) String? clientToken, List<BundledOrder> orders
});




}
/// @nodoc
class _$NewOrderBundleCopyWithImpl<$Res>
    implements $NewOrderBundleCopyWith<$Res> {
  _$NewOrderBundleCopyWithImpl(this._self, this._then);

  final NewOrderBundle _self;
  final $Res Function(NewOrderBundle) _then;

/// Create a copy of NewOrderBundle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? customerId = freezed,Object? cityId = freezed,Object? regionId = freezed,Object? customerShopId = freezed,Object? recipientName = freezed,Object? recipientPhone = freezed,Object? addressDetails = freezed,Object? deliveryPaidBy = freezed,Object? notes = freezed,Object? clientToken = freezed,Object? orders = null,}) {
  return _then(NewOrderBundle(
customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as int?,regionId: freezed == regionId ? _self.regionId : regionId // ignore: cast_nullable_to_non_nullable
as int?,customerShopId: freezed == customerShopId ? _self.customerShopId : customerShopId // ignore: cast_nullable_to_non_nullable
as int?,recipientName: freezed == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String?,recipientPhone: freezed == recipientPhone ? _self.recipientPhone : recipientPhone // ignore: cast_nullable_to_non_nullable
as String?,addressDetails: freezed == addressDetails ? _self.addressDetails : addressDetails // ignore: cast_nullable_to_non_nullable
as String?,deliveryPaidBy: freezed == deliveryPaidBy ? _self.deliveryPaidBy : deliveryPaidBy // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,clientToken: freezed == clientToken ? _self.clientToken : clientToken // ignore: cast_nullable_to_non_nullable
as String?,orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as List<BundledOrder>,
  ));
}

}


/// Adds pattern-matching-related methods to [NewOrderBundle].
extension NewOrderBundlePatterns on NewOrderBundle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewOrderBundle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewOrderBundle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewOrderBundle value)  $default,){
final _that = this;
switch (_that) {
case _NewOrderBundle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewOrderBundle value)?  $default,){
final _that = this;
switch (_that) {
case _NewOrderBundle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'customer_id', includeIfNull: false)  int? customerId, @JsonKey(name: 'city_id', includeIfNull: false)  int? cityId, @JsonKey(name: 'region_id', includeIfNull: false)  int? regionId, @JsonKey(name: 'customer_shop_id', includeIfNull: false)  int? customerShopId, @JsonKey(name: 'recipient_name', includeIfNull: false)  String? recipientName, @JsonKey(name: 'recipient_phone', includeIfNull: false)  String? recipientPhone, @JsonKey(name: 'address_details', includeIfNull: false)  String? addressDetails, @JsonKey(name: 'delivery_paid_by', includeIfNull: false)  String? deliveryPaidBy, @JsonKey(includeIfNull: false)  String? notes, @JsonKey(name: 'client_token', includeIfNull: false)  String? clientToken,  List<BundledOrder> orders)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewOrderBundle() when $default != null:
return $default(_that.customerId,_that.cityId,_that.regionId,_that.customerShopId,_that.recipientName,_that.recipientPhone,_that.addressDetails,_that.deliveryPaidBy,_that.notes,_that.clientToken,_that.orders);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'customer_id', includeIfNull: false)  int? customerId, @JsonKey(name: 'city_id', includeIfNull: false)  int? cityId, @JsonKey(name: 'region_id', includeIfNull: false)  int? regionId, @JsonKey(name: 'customer_shop_id', includeIfNull: false)  int? customerShopId, @JsonKey(name: 'recipient_name', includeIfNull: false)  String? recipientName, @JsonKey(name: 'recipient_phone', includeIfNull: false)  String? recipientPhone, @JsonKey(name: 'address_details', includeIfNull: false)  String? addressDetails, @JsonKey(name: 'delivery_paid_by', includeIfNull: false)  String? deliveryPaidBy, @JsonKey(includeIfNull: false)  String? notes, @JsonKey(name: 'client_token', includeIfNull: false)  String? clientToken,  List<BundledOrder> orders)  $default,) {final _that = this;
switch (_that) {
case _NewOrderBundle():
return $default(_that.customerId,_that.cityId,_that.regionId,_that.customerShopId,_that.recipientName,_that.recipientPhone,_that.addressDetails,_that.deliveryPaidBy,_that.notes,_that.clientToken,_that.orders);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'customer_id', includeIfNull: false)  int? customerId, @JsonKey(name: 'city_id', includeIfNull: false)  int? cityId, @JsonKey(name: 'region_id', includeIfNull: false)  int? regionId, @JsonKey(name: 'customer_shop_id', includeIfNull: false)  int? customerShopId, @JsonKey(name: 'recipient_name', includeIfNull: false)  String? recipientName, @JsonKey(name: 'recipient_phone', includeIfNull: false)  String? recipientPhone, @JsonKey(name: 'address_details', includeIfNull: false)  String? addressDetails, @JsonKey(name: 'delivery_paid_by', includeIfNull: false)  String? deliveryPaidBy, @JsonKey(includeIfNull: false)  String? notes, @JsonKey(name: 'client_token', includeIfNull: false)  String? clientToken,  List<BundledOrder> orders)?  $default,) {final _that = this;
switch (_that) {
case _NewOrderBundle() when $default != null:
return $default(_that.customerId,_that.cityId,_that.regionId,_that.customerShopId,_that.recipientName,_that.recipientPhone,_that.addressDetails,_that.deliveryPaidBy,_that.notes,_that.clientToken,_that.orders);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NewOrderBundle implements NewOrderBundle {
  const _NewOrderBundle({@JsonKey(name: 'customer_id', includeIfNull: false) this.customerId, @JsonKey(name: 'city_id', includeIfNull: false) this.cityId, @JsonKey(name: 'region_id', includeIfNull: false) this.regionId, @JsonKey(name: 'customer_shop_id', includeIfNull: false) this.customerShopId, @JsonKey(name: 'recipient_name', includeIfNull: false) this.recipientName, @JsonKey(name: 'recipient_phone', includeIfNull: false) this.recipientPhone, @JsonKey(name: 'address_details', includeIfNull: false) this.addressDetails, @JsonKey(name: 'delivery_paid_by', includeIfNull: false) this.deliveryPaidBy, @JsonKey(includeIfNull: false) this.notes, @JsonKey(name: 'client_token', includeIfNull: false) this.clientToken,  List<BundledOrder> orders = const <BundledOrder>[]}): _orders = orders;
  factory _NewOrderBundle.fromJson(Map<String, dynamic> json) => _$NewOrderBundleFromJson(json);

@override@JsonKey(name: 'customer_id', includeIfNull: false) final  int? customerId;
@override@JsonKey(name: 'city_id', includeIfNull: false) final  int? cityId;
@override@JsonKey(name: 'region_id', includeIfNull: false) final  int? regionId;
@override@JsonKey(name: 'customer_shop_id', includeIfNull: false) final  int? customerShopId;
@override@JsonKey(name: 'recipient_name', includeIfNull: false) final  String? recipientName;
@override@JsonKey(name: 'recipient_phone', includeIfNull: false) final  String? recipientPhone;
@override@JsonKey(name: 'address_details', includeIfNull: false) final  String? addressDetails;
@override@JsonKey(name: 'delivery_paid_by', includeIfNull: false) final  String? deliveryPaidBy;
/// The bundle's own note. Not accepted when adding to an existing bundle.
@override@JsonKey(includeIfNull: false) final  String? notes;
@override@JsonKey(name: 'client_token', includeIfNull: false) final  String? clientToken;
 final  List<BundledOrder> _orders;
@override@JsonKey() List<BundledOrder> get orders {
  if (_orders is EqualUnmodifiableListView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_orders);
}


/// Create a copy of NewOrderBundle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewOrderBundleCopyWith<_NewOrderBundle> get copyWith => __$NewOrderBundleCopyWithImpl<_NewOrderBundle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NewOrderBundleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewOrderBundle&&(identical(other.customerId, customerId) || other.customerId == customerId)&&(identical(other.cityId, cityId) || other.cityId == cityId)&&(identical(other.regionId, regionId) || other.regionId == regionId)&&(identical(other.customerShopId, customerShopId) || other.customerShopId == customerShopId)&&(identical(other.recipientName, recipientName) || other.recipientName == recipientName)&&(identical(other.recipientPhone, recipientPhone) || other.recipientPhone == recipientPhone)&&(identical(other.addressDetails, addressDetails) || other.addressDetails == addressDetails)&&(identical(other.deliveryPaidBy, deliveryPaidBy) || other.deliveryPaidBy == deliveryPaidBy)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.clientToken, clientToken) || other.clientToken == clientToken)&&const DeepCollectionEquality().equals(other.orders, _orders));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,customerId,cityId,regionId,customerShopId,recipientName,recipientPhone,addressDetails,deliveryPaidBy,notes,clientToken,const DeepCollectionEquality().hash(_orders));
}

@override
String toString() {
    return 'NewOrderBundle(customerId: $customerId, cityId: $cityId, regionId: $regionId, customerShopId: $customerShopId, recipientName: $recipientName, recipientPhone: $recipientPhone, addressDetails: $addressDetails, deliveryPaidBy: $deliveryPaidBy, notes: $notes, clientToken: $clientToken, orders: $orders)';
}


}

/// @nodoc
abstract mixin class _$NewOrderBundleCopyWith<$Res> implements $NewOrderBundleCopyWith<$Res> {
  factory _$NewOrderBundleCopyWith(_NewOrderBundle value, $Res Function(_NewOrderBundle) _then) = __$NewOrderBundleCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'customer_id', includeIfNull: false) int? customerId,@JsonKey(name: 'city_id', includeIfNull: false) int? cityId,@JsonKey(name: 'region_id', includeIfNull: false) int? regionId,@JsonKey(name: 'customer_shop_id', includeIfNull: false) int? customerShopId,@JsonKey(name: 'recipient_name', includeIfNull: false) String? recipientName,@JsonKey(name: 'recipient_phone', includeIfNull: false) String? recipientPhone,@JsonKey(name: 'address_details', includeIfNull: false) String? addressDetails,@JsonKey(name: 'delivery_paid_by', includeIfNull: false) String? deliveryPaidBy,@JsonKey(includeIfNull: false) String? notes,@JsonKey(name: 'client_token', includeIfNull: false) String? clientToken, List<BundledOrder> orders
});




}
/// @nodoc
class __$NewOrderBundleCopyWithImpl<$Res>
    implements _$NewOrderBundleCopyWith<$Res> {
  __$NewOrderBundleCopyWithImpl(this._self, this._then);

  final _NewOrderBundle _self;
  final $Res Function(_NewOrderBundle) _then;

/// Create a copy of NewOrderBundle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? customerId = freezed,Object? cityId = freezed,Object? regionId = freezed,Object? customerShopId = freezed,Object? recipientName = freezed,Object? recipientPhone = freezed,Object? addressDetails = freezed,Object? deliveryPaidBy = freezed,Object? notes = freezed,Object? clientToken = freezed,Object? orders = null,}) {
  return _then(_NewOrderBundle(
customerId: freezed == customerId ? _self.customerId : customerId // ignore: cast_nullable_to_non_nullable
as int?,cityId: freezed == cityId ? _self.cityId : cityId // ignore: cast_nullable_to_non_nullable
as int?,regionId: freezed == regionId ? _self.regionId : regionId // ignore: cast_nullable_to_non_nullable
as int?,customerShopId: freezed == customerShopId ? _self.customerShopId : customerShopId // ignore: cast_nullable_to_non_nullable
as int?,recipientName: freezed == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String?,recipientPhone: freezed == recipientPhone ? _self.recipientPhone : recipientPhone // ignore: cast_nullable_to_non_nullable
as String?,addressDetails: freezed == addressDetails ? _self.addressDetails : addressDetails // ignore: cast_nullable_to_non_nullable
as String?,deliveryPaidBy: freezed == deliveryPaidBy ? _self.deliveryPaidBy : deliveryPaidBy // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,clientToken: freezed == clientToken ? _self.clientToken : clientToken // ignore: cast_nullable_to_non_nullable
as String?,orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as List<BundledOrder>,
  ));
}


}


/// @nodoc
mixin _$BundledOrder {

@JsonKey(name: 'design_source') String get designSource; List<NewOrderItem> get items;@JsonKey(name: 'design_fee', includeIfNull: false) String? get designFee;@JsonKey(name: 'design_ids', includeIfNull: false) List<int>? get designIds;@JsonKey(name: 'design_colors', includeIfNull: false) List<Map<String, dynamic>>? get designColors;@JsonKey(includeIfNull: false) String? get discount;@JsonKey(name: 'additional_cost', includeIfNull: false) String? get additionalCost;@JsonKey(name: 'additional_cost_reason', includeIfNull: false) AdditionalCostReason? get additionalCostReason;@JsonKey(name: 'additional_cost_note', includeIfNull: false) String? get additionalCostNote;@JsonKey(name: 'vendor_id', includeIfNull: false) int? get vendorId;@JsonKey(includeIfNull: false) String? get notes;@JsonKey(name: 'is_urgent', includeIfNull: false) bool? get isUrgent;
/// Create a copy of BundledOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BundledOrderCopyWith<BundledOrder> get copyWith => _$BundledOrderCopyWithImpl<BundledOrder>(this as BundledOrder, _$identity);

  /// Serializes this BundledOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BundledOrder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BundledOrder&&(identical(other.designSource, _this.designSource) || other.designSource == _this.designSource)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.designFee, _this.designFee) || other.designFee == _this.designFee)&&const DeepCollectionEquality().equals(other.designIds, _this.designIds)&&const DeepCollectionEquality().equals(other.designColors, _this.designColors)&&(identical(other.discount, _this.discount) || other.discount == _this.discount)&&(identical(other.additionalCost, _this.additionalCost) || other.additionalCost == _this.additionalCost)&&(identical(other.additionalCostReason, _this.additionalCostReason) || other.additionalCostReason == _this.additionalCostReason)&&(identical(other.additionalCostNote, _this.additionalCostNote) || other.additionalCostNote == _this.additionalCostNote)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.isUrgent, _this.isUrgent) || other.isUrgent == _this.isUrgent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BundledOrder;
  return Object.hash(runtimeType,_this.designSource,const DeepCollectionEquality().hash(_this.items),_this.designFee,const DeepCollectionEquality().hash(_this.designIds),const DeepCollectionEquality().hash(_this.designColors),_this.discount,_this.additionalCost,_this.additionalCostReason,_this.additionalCostNote,_this.vendorId,_this.notes,_this.isUrgent);
}

@override
String toString() {
  final _this = this as BundledOrder;
  return 'BundledOrder(designSource: ${_this.designSource}, items: ${_this.items}, designFee: ${_this.designFee}, designIds: ${_this.designIds}, designColors: ${_this.designColors}, discount: ${_this.discount}, additionalCost: ${_this.additionalCost}, additionalCostReason: ${_this.additionalCostReason}, additionalCostNote: ${_this.additionalCostNote}, vendorId: ${_this.vendorId}, notes: ${_this.notes}, isUrgent: ${_this.isUrgent})';
}


}

/// @nodoc
abstract mixin class $BundledOrderCopyWith<$Res>  {
  factory $BundledOrderCopyWith(BundledOrder value, $Res Function(BundledOrder) _then) = _$BundledOrderCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'design_source') String designSource, List<NewOrderItem> items,@JsonKey(name: 'design_fee', includeIfNull: false) String? designFee,@JsonKey(name: 'design_ids', includeIfNull: false) List<int>? designIds,@JsonKey(name: 'design_colors', includeIfNull: false) List<Map<String, dynamic>>? designColors,@JsonKey(includeIfNull: false) String? discount,@JsonKey(name: 'additional_cost', includeIfNull: false) String? additionalCost,@JsonKey(name: 'additional_cost_reason', includeIfNull: false) AdditionalCostReason? additionalCostReason,@JsonKey(name: 'additional_cost_note', includeIfNull: false) String? additionalCostNote,@JsonKey(name: 'vendor_id', includeIfNull: false) int? vendorId,@JsonKey(includeIfNull: false) String? notes,@JsonKey(name: 'is_urgent', includeIfNull: false) bool? isUrgent
});




}
/// @nodoc
class _$BundledOrderCopyWithImpl<$Res>
    implements $BundledOrderCopyWith<$Res> {
  _$BundledOrderCopyWithImpl(this._self, this._then);

  final BundledOrder _self;
  final $Res Function(BundledOrder) _then;

/// Create a copy of BundledOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? designSource = null,Object? items = null,Object? designFee = freezed,Object? designIds = freezed,Object? designColors = freezed,Object? discount = freezed,Object? additionalCost = freezed,Object? additionalCostReason = freezed,Object? additionalCostNote = freezed,Object? vendorId = freezed,Object? notes = freezed,Object? isUrgent = freezed,}) {
  return _then(BundledOrder(
designSource: null == designSource ? _self.designSource : designSource // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<NewOrderItem>,designFee: freezed == designFee ? _self.designFee : designFee // ignore: cast_nullable_to_non_nullable
as String?,designIds: freezed == designIds ? _self.designIds : designIds // ignore: cast_nullable_to_non_nullable
as List<int>?,designColors: freezed == designColors ? _self.designColors : designColors // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,discount: freezed == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as String?,additionalCost: freezed == additionalCost ? _self.additionalCost : additionalCost // ignore: cast_nullable_to_non_nullable
as String?,additionalCostReason: freezed == additionalCostReason ? _self.additionalCostReason : additionalCostReason // ignore: cast_nullable_to_non_nullable
as AdditionalCostReason?,additionalCostNote: freezed == additionalCostNote ? _self.additionalCostNote : additionalCostNote // ignore: cast_nullable_to_non_nullable
as String?,vendorId: freezed == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,isUrgent: freezed == isUrgent ? _self.isUrgent : isUrgent // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [BundledOrder].
extension BundledOrderPatterns on BundledOrder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BundledOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BundledOrder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BundledOrder value)  $default,){
final _that = this;
switch (_that) {
case _BundledOrder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BundledOrder value)?  $default,){
final _that = this;
switch (_that) {
case _BundledOrder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'design_source')  String designSource,  List<NewOrderItem> items, @JsonKey(name: 'design_fee', includeIfNull: false)  String? designFee, @JsonKey(name: 'design_ids', includeIfNull: false)  List<int>? designIds, @JsonKey(name: 'design_colors', includeIfNull: false)  List<Map<String, dynamic>>? designColors, @JsonKey(includeIfNull: false)  String? discount, @JsonKey(name: 'additional_cost', includeIfNull: false)  String? additionalCost, @JsonKey(name: 'additional_cost_reason', includeIfNull: false)  AdditionalCostReason? additionalCostReason, @JsonKey(name: 'additional_cost_note', includeIfNull: false)  String? additionalCostNote, @JsonKey(name: 'vendor_id', includeIfNull: false)  int? vendorId, @JsonKey(includeIfNull: false)  String? notes, @JsonKey(name: 'is_urgent', includeIfNull: false)  bool? isUrgent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BundledOrder() when $default != null:
return $default(_that.designSource,_that.items,_that.designFee,_that.designIds,_that.designColors,_that.discount,_that.additionalCost,_that.additionalCostReason,_that.additionalCostNote,_that.vendorId,_that.notes,_that.isUrgent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'design_source')  String designSource,  List<NewOrderItem> items, @JsonKey(name: 'design_fee', includeIfNull: false)  String? designFee, @JsonKey(name: 'design_ids', includeIfNull: false)  List<int>? designIds, @JsonKey(name: 'design_colors', includeIfNull: false)  List<Map<String, dynamic>>? designColors, @JsonKey(includeIfNull: false)  String? discount, @JsonKey(name: 'additional_cost', includeIfNull: false)  String? additionalCost, @JsonKey(name: 'additional_cost_reason', includeIfNull: false)  AdditionalCostReason? additionalCostReason, @JsonKey(name: 'additional_cost_note', includeIfNull: false)  String? additionalCostNote, @JsonKey(name: 'vendor_id', includeIfNull: false)  int? vendorId, @JsonKey(includeIfNull: false)  String? notes, @JsonKey(name: 'is_urgent', includeIfNull: false)  bool? isUrgent)  $default,) {final _that = this;
switch (_that) {
case _BundledOrder():
return $default(_that.designSource,_that.items,_that.designFee,_that.designIds,_that.designColors,_that.discount,_that.additionalCost,_that.additionalCostReason,_that.additionalCostNote,_that.vendorId,_that.notes,_that.isUrgent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'design_source')  String designSource,  List<NewOrderItem> items, @JsonKey(name: 'design_fee', includeIfNull: false)  String? designFee, @JsonKey(name: 'design_ids', includeIfNull: false)  List<int>? designIds, @JsonKey(name: 'design_colors', includeIfNull: false)  List<Map<String, dynamic>>? designColors, @JsonKey(includeIfNull: false)  String? discount, @JsonKey(name: 'additional_cost', includeIfNull: false)  String? additionalCost, @JsonKey(name: 'additional_cost_reason', includeIfNull: false)  AdditionalCostReason? additionalCostReason, @JsonKey(name: 'additional_cost_note', includeIfNull: false)  String? additionalCostNote, @JsonKey(name: 'vendor_id', includeIfNull: false)  int? vendorId, @JsonKey(includeIfNull: false)  String? notes, @JsonKey(name: 'is_urgent', includeIfNull: false)  bool? isUrgent)?  $default,) {final _that = this;
switch (_that) {
case _BundledOrder() when $default != null:
return $default(_that.designSource,_that.items,_that.designFee,_that.designIds,_that.designColors,_that.discount,_that.additionalCost,_that.additionalCostReason,_that.additionalCostNote,_that.vendorId,_that.notes,_that.isUrgent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BundledOrder implements BundledOrder {
  const _BundledOrder({@JsonKey(name: 'design_source') required this.designSource, required  List<NewOrderItem> items, @JsonKey(name: 'design_fee', includeIfNull: false) this.designFee, @JsonKey(name: 'design_ids', includeIfNull: false)  List<int>? designIds, @JsonKey(name: 'design_colors', includeIfNull: false)  List<Map<String, dynamic>>? designColors, @JsonKey(includeIfNull: false) this.discount, @JsonKey(name: 'additional_cost', includeIfNull: false) this.additionalCost, @JsonKey(name: 'additional_cost_reason', includeIfNull: false) this.additionalCostReason, @JsonKey(name: 'additional_cost_note', includeIfNull: false) this.additionalCostNote, @JsonKey(name: 'vendor_id', includeIfNull: false) this.vendorId, @JsonKey(includeIfNull: false) this.notes, @JsonKey(name: 'is_urgent', includeIfNull: false) this.isUrgent}): _items = items,_designIds = designIds,_designColors = designColors;
  factory _BundledOrder.fromJson(Map<String, dynamic> json) => _$BundledOrderFromJson(json);

@override@JsonKey(name: 'design_source') final  String designSource;
 final  List<NewOrderItem> _items;
@override List<NewOrderItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override@JsonKey(name: 'design_fee', includeIfNull: false) final  String? designFee;
 final  List<int>? _designIds;
@override@JsonKey(name: 'design_ids', includeIfNull: false) List<int>? get designIds {
  final value = _designIds;
  if (value == null) return null;
  if (_designIds is EqualUnmodifiableListView) return _designIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<Map<String, dynamic>>? _designColors;
@override@JsonKey(name: 'design_colors', includeIfNull: false) List<Map<String, dynamic>>? get designColors {
  final value = _designColors;
  if (value == null) return null;
  if (_designColors is EqualUnmodifiableListView) return _designColors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(includeIfNull: false) final  String? discount;
@override@JsonKey(name: 'additional_cost', includeIfNull: false) final  String? additionalCost;
@override@JsonKey(name: 'additional_cost_reason', includeIfNull: false) final  AdditionalCostReason? additionalCostReason;
@override@JsonKey(name: 'additional_cost_note', includeIfNull: false) final  String? additionalCostNote;
@override@JsonKey(name: 'vendor_id', includeIfNull: false) final  int? vendorId;
@override@JsonKey(includeIfNull: false) final  String? notes;
@override@JsonKey(name: 'is_urgent', includeIfNull: false) final  bool? isUrgent;

/// Create a copy of BundledOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BundledOrderCopyWith<_BundledOrder> get copyWith => __$BundledOrderCopyWithImpl<_BundledOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BundledOrderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BundledOrder&&(identical(other.designSource, designSource) || other.designSource == designSource)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.designFee, designFee) || other.designFee == designFee)&&const DeepCollectionEquality().equals(other.designIds, _designIds)&&const DeepCollectionEquality().equals(other.designColors, _designColors)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.additionalCost, additionalCost) || other.additionalCost == additionalCost)&&(identical(other.additionalCostReason, additionalCostReason) || other.additionalCostReason == additionalCostReason)&&(identical(other.additionalCostNote, additionalCostNote) || other.additionalCostNote == additionalCostNote)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.isUrgent, isUrgent) || other.isUrgent == isUrgent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,designSource,const DeepCollectionEquality().hash(_items),designFee,const DeepCollectionEquality().hash(_designIds),const DeepCollectionEquality().hash(_designColors),discount,additionalCost,additionalCostReason,additionalCostNote,vendorId,notes,isUrgent);
}

@override
String toString() {
    return 'BundledOrder(designSource: $designSource, items: $items, designFee: $designFee, designIds: $designIds, designColors: $designColors, discount: $discount, additionalCost: $additionalCost, additionalCostReason: $additionalCostReason, additionalCostNote: $additionalCostNote, vendorId: $vendorId, notes: $notes, isUrgent: $isUrgent)';
}


}

/// @nodoc
abstract mixin class _$BundledOrderCopyWith<$Res> implements $BundledOrderCopyWith<$Res> {
  factory _$BundledOrderCopyWith(_BundledOrder value, $Res Function(_BundledOrder) _then) = __$BundledOrderCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'design_source') String designSource, List<NewOrderItem> items,@JsonKey(name: 'design_fee', includeIfNull: false) String? designFee,@JsonKey(name: 'design_ids', includeIfNull: false) List<int>? designIds,@JsonKey(name: 'design_colors', includeIfNull: false) List<Map<String, dynamic>>? designColors,@JsonKey(includeIfNull: false) String? discount,@JsonKey(name: 'additional_cost', includeIfNull: false) String? additionalCost,@JsonKey(name: 'additional_cost_reason', includeIfNull: false) AdditionalCostReason? additionalCostReason,@JsonKey(name: 'additional_cost_note', includeIfNull: false) String? additionalCostNote,@JsonKey(name: 'vendor_id', includeIfNull: false) int? vendorId,@JsonKey(includeIfNull: false) String? notes,@JsonKey(name: 'is_urgent', includeIfNull: false) bool? isUrgent
});




}
/// @nodoc
class __$BundledOrderCopyWithImpl<$Res>
    implements _$BundledOrderCopyWith<$Res> {
  __$BundledOrderCopyWithImpl(this._self, this._then);

  final _BundledOrder _self;
  final $Res Function(_BundledOrder) _then;

/// Create a copy of BundledOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? designSource = null,Object? items = null,Object? designFee = freezed,Object? designIds = freezed,Object? designColors = freezed,Object? discount = freezed,Object? additionalCost = freezed,Object? additionalCostReason = freezed,Object? additionalCostNote = freezed,Object? vendorId = freezed,Object? notes = freezed,Object? isUrgent = freezed,}) {
  return _then(_BundledOrder(
designSource: null == designSource ? _self.designSource : designSource // ignore: cast_nullable_to_non_nullable
as String,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<NewOrderItem>,designFee: freezed == designFee ? _self.designFee : designFee // ignore: cast_nullable_to_non_nullable
as String?,designIds: freezed == designIds ? _self._designIds : designIds // ignore: cast_nullable_to_non_nullable
as List<int>?,designColors: freezed == designColors ? _self._designColors : designColors // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>?,discount: freezed == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as String?,additionalCost: freezed == additionalCost ? _self.additionalCost : additionalCost // ignore: cast_nullable_to_non_nullable
as String?,additionalCostReason: freezed == additionalCostReason ? _self.additionalCostReason : additionalCostReason // ignore: cast_nullable_to_non_nullable
as AdditionalCostReason?,additionalCostNote: freezed == additionalCostNote ? _self.additionalCostNote : additionalCostNote // ignore: cast_nullable_to_non_nullable
as String?,vendorId: freezed == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as int?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,isUrgent: freezed == isUrgent ? _self.isUrgent : isUrgent // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
