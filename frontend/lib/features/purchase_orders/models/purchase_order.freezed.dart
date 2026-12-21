// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase_order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PurchaseOrder {

 int get id;@JsonKey(name: 'vendor_id') int get vendorId;/// Present on every screen that lists or opens one; absent from the reply to a status
/// change, which is why the detail screen re-reads rather than trusting what came back.
 ArrivalRef? get vendor;/// Nullable: a warehouse can be deleted once it is empty, and an order that named it keeps
/// its key pointing at nothing. Receiving refuses in that case rather than guessing.
@JsonKey(name: 'warehouse_id') int? get warehouseId; ArrivalRef? get warehouse;@JsonKey(unknownEnumValue: PurchaseOrderStatus.unknown) PurchaseOrderStatus get status;/// The Arabic the server chose. Rendered as-is wherever *this* order is on screen, so a
/// status added on the server still reads correctly here.
@JsonKey(name: 'status_label') String get statusLabel;/// `LYD` or `USD` — every amount on the order is in it (USD-ACCOUNTS.md §٤). Picked when the
/// order is raised and never changed. Read it through [currency].
@JsonKey(name: 'currency') String get currencyCode;/// Dinars per dollar a dollar order's stock was priced at when it was received
/// (USD-ACCOUNTS.md §٥). Null until then, and always on a dinar order.
@JsonKey(name: 'arrival_rate') String? get arrivalRate;/// «سعر النظام» — what the receive screen opens its rate field on. Sent on a dollar order
/// alone, and null until the owner writes one.
@JsonKey(name: 'system_usd_rate') String? get systemUsdRate;/// Dinars per dollar the funded lines were bought at — asked when the order was funded. The
/// funded goods keep it at arrival (USD-ACCOUNTS.md §٥).
@JsonKey(name: 'funding_rate') String? get fundingRate;/// The funding rate and the arrival rate disagree. Nothing is booked for it — the owner's
/// decision of 2026-11-10 — so this is what the order's screen says.
@JsonKey(name: 'rate_difference') PurchaseOrderRateDifference? get rateDifference;/// Plain `YYYY-MM-DD`, not a timestamp — the day the order was placed, not an instant.
@JsonKey(name: 'order_date') String get orderDate;@JsonKey(name: 'expected_date') String? get expectedDate; String? get notes;/// What the whole order costs, summed by the server from its lines.
///
/// Null on an order raised before cost tracking existed — which is «غير مسجّل», not «صفر»,
/// and the screens say so rather than drawing a free purchase.
///
/// **Already inclusive of [totalAdditionalCost].** Each line's `final_total_cost` carries its
/// allocated share, and this is the sum of those — so the two are never added together on
/// screen, only shown as a total and the part of it that was not goods.
@JsonKey(name: 'total_amount') String? get totalAmount;/// Delivery, unloading, customs — what the order cost beyond the goods themselves, summed
/// by the server from [additionalCosts].
@JsonKey(name: 'total_additional_cost') String? get totalAdditionalCost;/// What the vendor is owed — [totalAmount] less every cost paid to somebody else (a drawer,
/// or a «التزام»). The figure the vendor's account reads; null where [totalAmount] is.
@JsonKey(name: 'vendor_amount') String? get vendorAmount;/// The order-level costs one by one, as they were typed.
///
/// **Sent with the list as well as with a single order**, so the edit form always opens on
/// the full current set — which matters, because saving replaces the set wholesale and a
/// form that opened on half of it would delete the rest.
@JsonKey(name: 'additional_costs') List<PurchaseOrderAdditionalCost> get additionalCosts;/// Present when one order was fetched, and on the list. Absent from a status change.
 List<PurchaseOrderItem> get items;/// The deals financing this order — **one per group of lines**, because the claim the
/// receipt reads is per line and one lorry may be paid for by two sets of partners.
///
/// Sent with a single order only, and empty on the ordinary one the company bought for
/// itself. Each carries the money each man put in beside the percentage it produced.
@JsonKey(name: 'investor_funding') List<PurchaseOrderFunding> get investorFunding;/// The investors' share of profit a deal struck on this order would be born with — the
/// company default, sent so the funding screen shows the number rather than implying it.
@JsonKey(name: 'default_investor_profit_share_percent') String? get defaultInvestorProfitSharePercent;/// When the ordinary 24-hour window on undoing this order's receipt closes.
///
/// Null when there is no live receipt behind it — anything not «مكتمل», or a receipt already
/// undone. **Sent on the detail endpoint only**, so the list carries neither this nor
/// [canReverseReceipt] and nothing drawn from a list row may reach for them.
@JsonKey(name: 'receipt_reversible_until') DateTime? get receiptReversibleUntil;/// Whether **this** caller may undo the receipt right now — the clock, or the grant that
/// waives it, already folded together by the server.
///
/// The same order answers `false` to a storekeeper on day three and `true` to a manager
/// holding `purchase_orders.reverse_receipt_any_time`. **Read it; never re-derive it from
/// [receiptReversibleUntil]**, or the two disagree the day the window changes.
///
/// **Defaults to `false`, and that default is the point.** The list omits the key, and a
/// missing answer has to read as «no» rather than as «unknown, so offer the button».
@JsonKey(name: 'can_reverse_receipt') bool get canReverseReceipt;/// Goods handed back to the vendor, newest first — the ones taken back too.
 List<PurchaseOrderReturn> get returns;/// `none`, `partial` or `full` — read off the server, never recounted here.
@JsonKey(name: 'return_state') String get returnState;/// Whether this caller may hand goods back right now. Defaults to `false`: the list omits it,
/// and a missing answer reads as «no» rather than «unknown, so offer the button».
@JsonKey(name: 'can_return') bool get canReturn;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'updated_at') DateTime? get updatedAt;
/// Create a copy of PurchaseOrder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderCopyWith<PurchaseOrder> get copyWith => _$PurchaseOrderCopyWithImpl<PurchaseOrder>(this as PurchaseOrder, _$identity);

  /// Serializes this PurchaseOrder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.vendorId, _this.vendorId) || other.vendorId == _this.vendorId)&&(identical(other.vendor, _this.vendor) || other.vendor == _this.vendor)&&(identical(other.warehouseId, _this.warehouseId) || other.warehouseId == _this.warehouseId)&&(identical(other.warehouse, _this.warehouse) || other.warehouse == _this.warehouse)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.statusLabel, _this.statusLabel) || other.statusLabel == _this.statusLabel)&&(identical(other.currencyCode, _this.currencyCode) || other.currencyCode == _this.currencyCode)&&(identical(other.arrivalRate, _this.arrivalRate) || other.arrivalRate == _this.arrivalRate)&&(identical(other.systemUsdRate, _this.systemUsdRate) || other.systemUsdRate == _this.systemUsdRate)&&(identical(other.fundingRate, _this.fundingRate) || other.fundingRate == _this.fundingRate)&&(identical(other.rateDifference, _this.rateDifference) || other.rateDifference == _this.rateDifference)&&(identical(other.orderDate, _this.orderDate) || other.orderDate == _this.orderDate)&&(identical(other.expectedDate, _this.expectedDate) || other.expectedDate == _this.expectedDate)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.totalAmount, _this.totalAmount) || other.totalAmount == _this.totalAmount)&&(identical(other.totalAdditionalCost, _this.totalAdditionalCost) || other.totalAdditionalCost == _this.totalAdditionalCost)&&(identical(other.vendorAmount, _this.vendorAmount) || other.vendorAmount == _this.vendorAmount)&&const DeepCollectionEquality().equals(other.additionalCosts, _this.additionalCosts)&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.investorFunding, _this.investorFunding)&&(identical(other.defaultInvestorProfitSharePercent, _this.defaultInvestorProfitSharePercent) || other.defaultInvestorProfitSharePercent == _this.defaultInvestorProfitSharePercent)&&(identical(other.receiptReversibleUntil, _this.receiptReversibleUntil) || other.receiptReversibleUntil == _this.receiptReversibleUntil)&&(identical(other.canReverseReceipt, _this.canReverseReceipt) || other.canReverseReceipt == _this.canReverseReceipt)&&const DeepCollectionEquality().equals(other.returns, _this.returns)&&(identical(other.returnState, _this.returnState) || other.returnState == _this.returnState)&&(identical(other.canReturn, _this.canReturn) || other.canReturn == _this.canReturn)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseOrder;
  return Object.hashAll([runtimeType,_this.id,_this.vendorId,_this.vendor,_this.warehouseId,_this.warehouse,_this.status,_this.statusLabel,_this.currencyCode,_this.arrivalRate,_this.systemUsdRate,_this.fundingRate,_this.rateDifference,_this.orderDate,_this.expectedDate,_this.notes,_this.totalAmount,_this.totalAdditionalCost,_this.vendorAmount,const DeepCollectionEquality().hash(_this.additionalCosts),const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.investorFunding),_this.defaultInvestorProfitSharePercent,_this.receiptReversibleUntil,_this.canReverseReceipt,const DeepCollectionEquality().hash(_this.returns),_this.returnState,_this.canReturn,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as PurchaseOrder;
  return 'PurchaseOrder(id: ${_this.id}, vendorId: ${_this.vendorId}, vendor: ${_this.vendor}, warehouseId: ${_this.warehouseId}, warehouse: ${_this.warehouse}, status: ${_this.status}, statusLabel: ${_this.statusLabel}, currencyCode: ${_this.currencyCode}, arrivalRate: ${_this.arrivalRate}, systemUsdRate: ${_this.systemUsdRate}, fundingRate: ${_this.fundingRate}, rateDifference: ${_this.rateDifference}, orderDate: ${_this.orderDate}, expectedDate: ${_this.expectedDate}, notes: ${_this.notes}, totalAmount: ${_this.totalAmount}, totalAdditionalCost: ${_this.totalAdditionalCost}, vendorAmount: ${_this.vendorAmount}, additionalCosts: ${_this.additionalCosts}, items: ${_this.items}, investorFunding: ${_this.investorFunding}, defaultInvestorProfitSharePercent: ${_this.defaultInvestorProfitSharePercent}, receiptReversibleUntil: ${_this.receiptReversibleUntil}, canReverseReceipt: ${_this.canReverseReceipt}, returns: ${_this.returns}, returnState: ${_this.returnState}, canReturn: ${_this.canReturn}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderCopyWith<$Res>  {
  factory $PurchaseOrderCopyWith(PurchaseOrder value, $Res Function(PurchaseOrder) _then) = _$PurchaseOrderCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'vendor_id') int vendorId, ArrivalRef? vendor,@JsonKey(name: 'warehouse_id') int? warehouseId, ArrivalRef? warehouse,@JsonKey(unknownEnumValue: PurchaseOrderStatus.unknown) PurchaseOrderStatus status,@JsonKey(name: 'status_label') String statusLabel,@JsonKey(name: 'currency') String currencyCode,@JsonKey(name: 'arrival_rate') String? arrivalRate,@JsonKey(name: 'system_usd_rate') String? systemUsdRate,@JsonKey(name: 'funding_rate') String? fundingRate,@JsonKey(name: 'rate_difference') PurchaseOrderRateDifference? rateDifference,@JsonKey(name: 'order_date') String orderDate,@JsonKey(name: 'expected_date') String? expectedDate, String? notes,@JsonKey(name: 'total_amount') String? totalAmount,@JsonKey(name: 'total_additional_cost') String? totalAdditionalCost,@JsonKey(name: 'vendor_amount') String? vendorAmount,@JsonKey(name: 'additional_costs') List<PurchaseOrderAdditionalCost> additionalCosts, List<PurchaseOrderItem> items,@JsonKey(name: 'investor_funding') List<PurchaseOrderFunding> investorFunding,@JsonKey(name: 'default_investor_profit_share_percent') String? defaultInvestorProfitSharePercent,@JsonKey(name: 'receipt_reversible_until') DateTime? receiptReversibleUntil,@JsonKey(name: 'can_reverse_receipt') bool canReverseReceipt, List<PurchaseOrderReturn> returns,@JsonKey(name: 'return_state') String returnState,@JsonKey(name: 'can_return') bool canReturn,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});


$ArrivalRefCopyWith<$Res>? get vendor;$ArrivalRefCopyWith<$Res>? get warehouse;$PurchaseOrderRateDifferenceCopyWith<$Res>? get rateDifference;

}
/// @nodoc
class _$PurchaseOrderCopyWithImpl<$Res>
    implements $PurchaseOrderCopyWith<$Res> {
  _$PurchaseOrderCopyWithImpl(this._self, this._then);

  final PurchaseOrder _self;
  final $Res Function(PurchaseOrder) _then;

/// Create a copy of PurchaseOrder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? vendorId = null,Object? vendor = freezed,Object? warehouseId = freezed,Object? warehouse = freezed,Object? status = null,Object? statusLabel = null,Object? currencyCode = null,Object? arrivalRate = freezed,Object? systemUsdRate = freezed,Object? fundingRate = freezed,Object? rateDifference = freezed,Object? orderDate = null,Object? expectedDate = freezed,Object? notes = freezed,Object? totalAmount = freezed,Object? totalAdditionalCost = freezed,Object? vendorAmount = freezed,Object? additionalCosts = null,Object? items = null,Object? investorFunding = null,Object? defaultInvestorProfitSharePercent = freezed,Object? receiptReversibleUntil = freezed,Object? canReverseReceipt = null,Object? returns = null,Object? returnState = null,Object? canReturn = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(PurchaseOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as int,vendor: freezed == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ArrivalRef?,warehouseId: freezed == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as int?,warehouse: freezed == warehouse ? _self.warehouse : warehouse // ignore: cast_nullable_to_non_nullable
as ArrivalRef?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PurchaseOrderStatus,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,arrivalRate: freezed == arrivalRate ? _self.arrivalRate : arrivalRate // ignore: cast_nullable_to_non_nullable
as String?,systemUsdRate: freezed == systemUsdRate ? _self.systemUsdRate : systemUsdRate // ignore: cast_nullable_to_non_nullable
as String?,fundingRate: freezed == fundingRate ? _self.fundingRate : fundingRate // ignore: cast_nullable_to_non_nullable
as String?,rateDifference: freezed == rateDifference ? _self.rateDifference : rateDifference // ignore: cast_nullable_to_non_nullable
as PurchaseOrderRateDifference?,orderDate: null == orderDate ? _self.orderDate : orderDate // ignore: cast_nullable_to_non_nullable
as String,expectedDate: freezed == expectedDate ? _self.expectedDate : expectedDate // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: freezed == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as String?,totalAdditionalCost: freezed == totalAdditionalCost ? _self.totalAdditionalCost : totalAdditionalCost // ignore: cast_nullable_to_non_nullable
as String?,vendorAmount: freezed == vendorAmount ? _self.vendorAmount : vendorAmount // ignore: cast_nullable_to_non_nullable
as String?,additionalCosts: null == additionalCosts ? _self.additionalCosts : additionalCosts // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderAdditionalCost>,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderItem>,investorFunding: null == investorFunding ? _self.investorFunding : investorFunding // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderFunding>,defaultInvestorProfitSharePercent: freezed == defaultInvestorProfitSharePercent ? _self.defaultInvestorProfitSharePercent : defaultInvestorProfitSharePercent // ignore: cast_nullable_to_non_nullable
as String?,receiptReversibleUntil: freezed == receiptReversibleUntil ? _self.receiptReversibleUntil : receiptReversibleUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,canReverseReceipt: null == canReverseReceipt ? _self.canReverseReceipt : canReverseReceipt // ignore: cast_nullable_to_non_nullable
as bool,returns: null == returns ? _self.returns : returns // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderReturn>,returnState: null == returnState ? _self.returnState : returnState // ignore: cast_nullable_to_non_nullable
as String,canReturn: null == canReturn ? _self.canReturn : canReturn // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of PurchaseOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ArrivalRefCopyWith<$Res>? get vendor {
    if (_self.vendor == null) {
    return null;
  }

  return $ArrivalRefCopyWith<$Res>(_self.vendor!, (value) {
    return _then(_self.copyWith(vendor: value));
  });
}/// Create a copy of PurchaseOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ArrivalRefCopyWith<$Res>? get warehouse {
    if (_self.warehouse == null) {
    return null;
  }

  return $ArrivalRefCopyWith<$Res>(_self.warehouse!, (value) {
    return _then(_self.copyWith(warehouse: value));
  });
}/// Create a copy of PurchaseOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PurchaseOrderRateDifferenceCopyWith<$Res>? get rateDifference {
    if (_self.rateDifference == null) {
    return null;
  }

  return $PurchaseOrderRateDifferenceCopyWith<$Res>(_self.rateDifference!, (value) {
    return _then(_self.copyWith(rateDifference: value));
  });
}
}


/// Adds pattern-matching-related methods to [PurchaseOrder].
extension PurchaseOrderPatterns on PurchaseOrder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrder value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrder value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'vendor_id')  int vendorId,  ArrivalRef? vendor, @JsonKey(name: 'warehouse_id')  int? warehouseId,  ArrivalRef? warehouse, @JsonKey(unknownEnumValue: PurchaseOrderStatus.unknown)  PurchaseOrderStatus status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'currency')  String currencyCode, @JsonKey(name: 'arrival_rate')  String? arrivalRate, @JsonKey(name: 'system_usd_rate')  String? systemUsdRate, @JsonKey(name: 'funding_rate')  String? fundingRate, @JsonKey(name: 'rate_difference')  PurchaseOrderRateDifference? rateDifference, @JsonKey(name: 'order_date')  String orderDate, @JsonKey(name: 'expected_date')  String? expectedDate,  String? notes, @JsonKey(name: 'total_amount')  String? totalAmount, @JsonKey(name: 'total_additional_cost')  String? totalAdditionalCost, @JsonKey(name: 'vendor_amount')  String? vendorAmount, @JsonKey(name: 'additional_costs')  List<PurchaseOrderAdditionalCost> additionalCosts,  List<PurchaseOrderItem> items, @JsonKey(name: 'investor_funding')  List<PurchaseOrderFunding> investorFunding, @JsonKey(name: 'default_investor_profit_share_percent')  String? defaultInvestorProfitSharePercent, @JsonKey(name: 'receipt_reversible_until')  DateTime? receiptReversibleUntil, @JsonKey(name: 'can_reverse_receipt')  bool canReverseReceipt,  List<PurchaseOrderReturn> returns, @JsonKey(name: 'return_state')  String returnState, @JsonKey(name: 'can_return')  bool canReturn, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrder() when $default != null:
return $default(_that.id,_that.vendorId,_that.vendor,_that.warehouseId,_that.warehouse,_that.status,_that.statusLabel,_that.currencyCode,_that.arrivalRate,_that.systemUsdRate,_that.fundingRate,_that.rateDifference,_that.orderDate,_that.expectedDate,_that.notes,_that.totalAmount,_that.totalAdditionalCost,_that.vendorAmount,_that.additionalCosts,_that.items,_that.investorFunding,_that.defaultInvestorProfitSharePercent,_that.receiptReversibleUntil,_that.canReverseReceipt,_that.returns,_that.returnState,_that.canReturn,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'vendor_id')  int vendorId,  ArrivalRef? vendor, @JsonKey(name: 'warehouse_id')  int? warehouseId,  ArrivalRef? warehouse, @JsonKey(unknownEnumValue: PurchaseOrderStatus.unknown)  PurchaseOrderStatus status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'currency')  String currencyCode, @JsonKey(name: 'arrival_rate')  String? arrivalRate, @JsonKey(name: 'system_usd_rate')  String? systemUsdRate, @JsonKey(name: 'funding_rate')  String? fundingRate, @JsonKey(name: 'rate_difference')  PurchaseOrderRateDifference? rateDifference, @JsonKey(name: 'order_date')  String orderDate, @JsonKey(name: 'expected_date')  String? expectedDate,  String? notes, @JsonKey(name: 'total_amount')  String? totalAmount, @JsonKey(name: 'total_additional_cost')  String? totalAdditionalCost, @JsonKey(name: 'vendor_amount')  String? vendorAmount, @JsonKey(name: 'additional_costs')  List<PurchaseOrderAdditionalCost> additionalCosts,  List<PurchaseOrderItem> items, @JsonKey(name: 'investor_funding')  List<PurchaseOrderFunding> investorFunding, @JsonKey(name: 'default_investor_profit_share_percent')  String? defaultInvestorProfitSharePercent, @JsonKey(name: 'receipt_reversible_until')  DateTime? receiptReversibleUntil, @JsonKey(name: 'can_reverse_receipt')  bool canReverseReceipt,  List<PurchaseOrderReturn> returns, @JsonKey(name: 'return_state')  String returnState, @JsonKey(name: 'can_return')  bool canReturn, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrder():
return $default(_that.id,_that.vendorId,_that.vendor,_that.warehouseId,_that.warehouse,_that.status,_that.statusLabel,_that.currencyCode,_that.arrivalRate,_that.systemUsdRate,_that.fundingRate,_that.rateDifference,_that.orderDate,_that.expectedDate,_that.notes,_that.totalAmount,_that.totalAdditionalCost,_that.vendorAmount,_that.additionalCosts,_that.items,_that.investorFunding,_that.defaultInvestorProfitSharePercent,_that.receiptReversibleUntil,_that.canReverseReceipt,_that.returns,_that.returnState,_that.canReturn,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'vendor_id')  int vendorId,  ArrivalRef? vendor, @JsonKey(name: 'warehouse_id')  int? warehouseId,  ArrivalRef? warehouse, @JsonKey(unknownEnumValue: PurchaseOrderStatus.unknown)  PurchaseOrderStatus status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'currency')  String currencyCode, @JsonKey(name: 'arrival_rate')  String? arrivalRate, @JsonKey(name: 'system_usd_rate')  String? systemUsdRate, @JsonKey(name: 'funding_rate')  String? fundingRate, @JsonKey(name: 'rate_difference')  PurchaseOrderRateDifference? rateDifference, @JsonKey(name: 'order_date')  String orderDate, @JsonKey(name: 'expected_date')  String? expectedDate,  String? notes, @JsonKey(name: 'total_amount')  String? totalAmount, @JsonKey(name: 'total_additional_cost')  String? totalAdditionalCost, @JsonKey(name: 'vendor_amount')  String? vendorAmount, @JsonKey(name: 'additional_costs')  List<PurchaseOrderAdditionalCost> additionalCosts,  List<PurchaseOrderItem> items, @JsonKey(name: 'investor_funding')  List<PurchaseOrderFunding> investorFunding, @JsonKey(name: 'default_investor_profit_share_percent')  String? defaultInvestorProfitSharePercent, @JsonKey(name: 'receipt_reversible_until')  DateTime? receiptReversibleUntil, @JsonKey(name: 'can_reverse_receipt')  bool canReverseReceipt,  List<PurchaseOrderReturn> returns, @JsonKey(name: 'return_state')  String returnState, @JsonKey(name: 'can_return')  bool canReturn, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'updated_at')  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrder() when $default != null:
return $default(_that.id,_that.vendorId,_that.vendor,_that.warehouseId,_that.warehouse,_that.status,_that.statusLabel,_that.currencyCode,_that.arrivalRate,_that.systemUsdRate,_that.fundingRate,_that.rateDifference,_that.orderDate,_that.expectedDate,_that.notes,_that.totalAmount,_that.totalAdditionalCost,_that.vendorAmount,_that.additionalCosts,_that.items,_that.investorFunding,_that.defaultInvestorProfitSharePercent,_that.receiptReversibleUntil,_that.canReverseReceipt,_that.returns,_that.returnState,_that.canReturn,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseOrder extends PurchaseOrder {
  const _PurchaseOrder({required this.id, @JsonKey(name: 'vendor_id') required this.vendorId, this.vendor, @JsonKey(name: 'warehouse_id') this.warehouseId, this.warehouse, @JsonKey(unknownEnumValue: PurchaseOrderStatus.unknown) required this.status, @JsonKey(name: 'status_label') required this.statusLabel, @JsonKey(name: 'currency') this.currencyCode = 'LYD', @JsonKey(name: 'arrival_rate') this.arrivalRate, @JsonKey(name: 'system_usd_rate') this.systemUsdRate, @JsonKey(name: 'funding_rate') this.fundingRate, @JsonKey(name: 'rate_difference') this.rateDifference, @JsonKey(name: 'order_date') required this.orderDate, @JsonKey(name: 'expected_date') this.expectedDate, this.notes, @JsonKey(name: 'total_amount') this.totalAmount, @JsonKey(name: 'total_additional_cost') this.totalAdditionalCost, @JsonKey(name: 'vendor_amount') this.vendorAmount, @JsonKey(name: 'additional_costs')  List<PurchaseOrderAdditionalCost> additionalCosts = const <PurchaseOrderAdditionalCost>[],  List<PurchaseOrderItem> items = const <PurchaseOrderItem>[], @JsonKey(name: 'investor_funding')  List<PurchaseOrderFunding> investorFunding = const <PurchaseOrderFunding>[], @JsonKey(name: 'default_investor_profit_share_percent') this.defaultInvestorProfitSharePercent, @JsonKey(name: 'receipt_reversible_until') this.receiptReversibleUntil, @JsonKey(name: 'can_reverse_receipt') this.canReverseReceipt = false,  List<PurchaseOrderReturn> returns = const <PurchaseOrderReturn>[], @JsonKey(name: 'return_state') this.returnState = 'none', @JsonKey(name: 'can_return') this.canReturn = false, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'updated_at') this.updatedAt}): _additionalCosts = additionalCosts,_items = items,_investorFunding = investorFunding,_returns = returns,super._();
  factory _PurchaseOrder.fromJson(Map<String, dynamic> json) => _$PurchaseOrderFromJson(json);

@override final  int id;
@override@JsonKey(name: 'vendor_id') final  int vendorId;
/// Present on every screen that lists or opens one; absent from the reply to a status
/// change, which is why the detail screen re-reads rather than trusting what came back.
@override final  ArrivalRef? vendor;
/// Nullable: a warehouse can be deleted once it is empty, and an order that named it keeps
/// its key pointing at nothing. Receiving refuses in that case rather than guessing.
@override@JsonKey(name: 'warehouse_id') final  int? warehouseId;
@override final  ArrivalRef? warehouse;
@override@JsonKey(unknownEnumValue: PurchaseOrderStatus.unknown) final  PurchaseOrderStatus status;
/// The Arabic the server chose. Rendered as-is wherever *this* order is on screen, so a
/// status added on the server still reads correctly here.
@override@JsonKey(name: 'status_label') final  String statusLabel;
/// `LYD` or `USD` — every amount on the order is in it (USD-ACCOUNTS.md §٤). Picked when the
/// order is raised and never changed. Read it through [currency].
@override@JsonKey(name: 'currency') final  String currencyCode;
/// Dinars per dollar a dollar order's stock was priced at when it was received
/// (USD-ACCOUNTS.md §٥). Null until then, and always on a dinar order.
@override@JsonKey(name: 'arrival_rate') final  String? arrivalRate;
/// «سعر النظام» — what the receive screen opens its rate field on. Sent on a dollar order
/// alone, and null until the owner writes one.
@override@JsonKey(name: 'system_usd_rate') final  String? systemUsdRate;
/// Dinars per dollar the funded lines were bought at — asked when the order was funded. The
/// funded goods keep it at arrival (USD-ACCOUNTS.md §٥).
@override@JsonKey(name: 'funding_rate') final  String? fundingRate;
/// The funding rate and the arrival rate disagree. Nothing is booked for it — the owner's
/// decision of 2026-11-10 — so this is what the order's screen says.
@override@JsonKey(name: 'rate_difference') final  PurchaseOrderRateDifference? rateDifference;
/// Plain `YYYY-MM-DD`, not a timestamp — the day the order was placed, not an instant.
@override@JsonKey(name: 'order_date') final  String orderDate;
@override@JsonKey(name: 'expected_date') final  String? expectedDate;
@override final  String? notes;
/// What the whole order costs, summed by the server from its lines.
///
/// Null on an order raised before cost tracking existed — which is «غير مسجّل», not «صفر»,
/// and the screens say so rather than drawing a free purchase.
///
/// **Already inclusive of [totalAdditionalCost].** Each line's `final_total_cost` carries its
/// allocated share, and this is the sum of those — so the two are never added together on
/// screen, only shown as a total and the part of it that was not goods.
@override@JsonKey(name: 'total_amount') final  String? totalAmount;
/// Delivery, unloading, customs — what the order cost beyond the goods themselves, summed
/// by the server from [additionalCosts].
@override@JsonKey(name: 'total_additional_cost') final  String? totalAdditionalCost;
/// What the vendor is owed — [totalAmount] less every cost paid to somebody else (a drawer,
/// or a «التزام»). The figure the vendor's account reads; null where [totalAmount] is.
@override@JsonKey(name: 'vendor_amount') final  String? vendorAmount;
/// The order-level costs one by one, as they were typed.
///
/// **Sent with the list as well as with a single order**, so the edit form always opens on
/// the full current set — which matters, because saving replaces the set wholesale and a
/// form that opened on half of it would delete the rest.
 final  List<PurchaseOrderAdditionalCost> _additionalCosts;
/// The order-level costs one by one, as they were typed.
///
/// **Sent with the list as well as with a single order**, so the edit form always opens on
/// the full current set — which matters, because saving replaces the set wholesale and a
/// form that opened on half of it would delete the rest.
@override@JsonKey(name: 'additional_costs') List<PurchaseOrderAdditionalCost> get additionalCosts {
  if (_additionalCosts is EqualUnmodifiableListView) return _additionalCosts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_additionalCosts);
}

/// Present when one order was fetched, and on the list. Absent from a status change.
 final  List<PurchaseOrderItem> _items;
/// Present when one order was fetched, and on the list. Absent from a status change.
@override@JsonKey() List<PurchaseOrderItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// The deals financing this order — **one per group of lines**, because the claim the
/// receipt reads is per line and one lorry may be paid for by two sets of partners.
///
/// Sent with a single order only, and empty on the ordinary one the company bought for
/// itself. Each carries the money each man put in beside the percentage it produced.
 final  List<PurchaseOrderFunding> _investorFunding;
/// The deals financing this order — **one per group of lines**, because the claim the
/// receipt reads is per line and one lorry may be paid for by two sets of partners.
///
/// Sent with a single order only, and empty on the ordinary one the company bought for
/// itself. Each carries the money each man put in beside the percentage it produced.
@override@JsonKey(name: 'investor_funding') List<PurchaseOrderFunding> get investorFunding {
  if (_investorFunding is EqualUnmodifiableListView) return _investorFunding;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_investorFunding);
}

/// The investors' share of profit a deal struck on this order would be born with — the
/// company default, sent so the funding screen shows the number rather than implying it.
@override@JsonKey(name: 'default_investor_profit_share_percent') final  String? defaultInvestorProfitSharePercent;
/// When the ordinary 24-hour window on undoing this order's receipt closes.
///
/// Null when there is no live receipt behind it — anything not «مكتمل», or a receipt already
/// undone. **Sent on the detail endpoint only**, so the list carries neither this nor
/// [canReverseReceipt] and nothing drawn from a list row may reach for them.
@override@JsonKey(name: 'receipt_reversible_until') final  DateTime? receiptReversibleUntil;
/// Whether **this** caller may undo the receipt right now — the clock, or the grant that
/// waives it, already folded together by the server.
///
/// The same order answers `false` to a storekeeper on day three and `true` to a manager
/// holding `purchase_orders.reverse_receipt_any_time`. **Read it; never re-derive it from
/// [receiptReversibleUntil]**, or the two disagree the day the window changes.
///
/// **Defaults to `false`, and that default is the point.** The list omits the key, and a
/// missing answer has to read as «no» rather than as «unknown, so offer the button».
@override@JsonKey(name: 'can_reverse_receipt') final  bool canReverseReceipt;
/// Goods handed back to the vendor, newest first — the ones taken back too.
 final  List<PurchaseOrderReturn> _returns;
/// Goods handed back to the vendor, newest first — the ones taken back too.
@override@JsonKey() List<PurchaseOrderReturn> get returns {
  if (_returns is EqualUnmodifiableListView) return _returns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_returns);
}

/// `none`, `partial` or `full` — read off the server, never recounted here.
@override@JsonKey(name: 'return_state') final  String returnState;
/// Whether this caller may hand goods back right now. Defaults to `false`: the list omits it,
/// and a missing answer reads as «no» rather than «unknown, so offer the button».
@override@JsonKey(name: 'can_return') final  bool canReturn;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;

/// Create a copy of PurchaseOrder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderCopyWith<_PurchaseOrder> get copyWith => __$PurchaseOrderCopyWithImpl<_PurchaseOrder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrder&&(identical(other.id, id) || other.id == id)&&(identical(other.vendorId, vendorId) || other.vendorId == vendorId)&&(identical(other.vendor, vendor) || other.vendor == vendor)&&(identical(other.warehouseId, warehouseId) || other.warehouseId == warehouseId)&&(identical(other.warehouse, warehouse) || other.warehouse == warehouse)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.arrivalRate, arrivalRate) || other.arrivalRate == arrivalRate)&&(identical(other.systemUsdRate, systemUsdRate) || other.systemUsdRate == systemUsdRate)&&(identical(other.fundingRate, fundingRate) || other.fundingRate == fundingRate)&&(identical(other.rateDifference, rateDifference) || other.rateDifference == rateDifference)&&(identical(other.orderDate, orderDate) || other.orderDate == orderDate)&&(identical(other.expectedDate, expectedDate) || other.expectedDate == expectedDate)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.totalAdditionalCost, totalAdditionalCost) || other.totalAdditionalCost == totalAdditionalCost)&&(identical(other.vendorAmount, vendorAmount) || other.vendorAmount == vendorAmount)&&const DeepCollectionEquality().equals(other.additionalCosts, _additionalCosts)&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.investorFunding, _investorFunding)&&(identical(other.defaultInvestorProfitSharePercent, defaultInvestorProfitSharePercent) || other.defaultInvestorProfitSharePercent == defaultInvestorProfitSharePercent)&&(identical(other.receiptReversibleUntil, receiptReversibleUntil) || other.receiptReversibleUntil == receiptReversibleUntil)&&(identical(other.canReverseReceipt, canReverseReceipt) || other.canReverseReceipt == canReverseReceipt)&&const DeepCollectionEquality().equals(other.returns, _returns)&&(identical(other.returnState, returnState) || other.returnState == returnState)&&(identical(other.canReturn, canReturn) || other.canReturn == canReturn)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,vendorId,vendor,warehouseId,warehouse,status,statusLabel,currencyCode,arrivalRate,systemUsdRate,fundingRate,rateDifference,orderDate,expectedDate,notes,totalAmount,totalAdditionalCost,vendorAmount,const DeepCollectionEquality().hash(_additionalCosts),const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_investorFunding),defaultInvestorProfitSharePercent,receiptReversibleUntil,canReverseReceipt,const DeepCollectionEquality().hash(_returns),returnState,canReturn,createdAt,updatedAt]);
}

@override
String toString() {
    return 'PurchaseOrder(id: $id, vendorId: $vendorId, vendor: $vendor, warehouseId: $warehouseId, warehouse: $warehouse, status: $status, statusLabel: $statusLabel, currencyCode: $currencyCode, arrivalRate: $arrivalRate, systemUsdRate: $systemUsdRate, fundingRate: $fundingRate, rateDifference: $rateDifference, orderDate: $orderDate, expectedDate: $expectedDate, notes: $notes, totalAmount: $totalAmount, totalAdditionalCost: $totalAdditionalCost, vendorAmount: $vendorAmount, additionalCosts: $additionalCosts, items: $items, investorFunding: $investorFunding, defaultInvestorProfitSharePercent: $defaultInvestorProfitSharePercent, receiptReversibleUntil: $receiptReversibleUntil, canReverseReceipt: $canReverseReceipt, returns: $returns, returnState: $returnState, canReturn: $canReturn, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderCopyWith<$Res> implements $PurchaseOrderCopyWith<$Res> {
  factory _$PurchaseOrderCopyWith(_PurchaseOrder value, $Res Function(_PurchaseOrder) _then) = __$PurchaseOrderCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'vendor_id') int vendorId, ArrivalRef? vendor,@JsonKey(name: 'warehouse_id') int? warehouseId, ArrivalRef? warehouse,@JsonKey(unknownEnumValue: PurchaseOrderStatus.unknown) PurchaseOrderStatus status,@JsonKey(name: 'status_label') String statusLabel,@JsonKey(name: 'currency') String currencyCode,@JsonKey(name: 'arrival_rate') String? arrivalRate,@JsonKey(name: 'system_usd_rate') String? systemUsdRate,@JsonKey(name: 'funding_rate') String? fundingRate,@JsonKey(name: 'rate_difference') PurchaseOrderRateDifference? rateDifference,@JsonKey(name: 'order_date') String orderDate,@JsonKey(name: 'expected_date') String? expectedDate, String? notes,@JsonKey(name: 'total_amount') String? totalAmount,@JsonKey(name: 'total_additional_cost') String? totalAdditionalCost,@JsonKey(name: 'vendor_amount') String? vendorAmount,@JsonKey(name: 'additional_costs') List<PurchaseOrderAdditionalCost> additionalCosts, List<PurchaseOrderItem> items,@JsonKey(name: 'investor_funding') List<PurchaseOrderFunding> investorFunding,@JsonKey(name: 'default_investor_profit_share_percent') String? defaultInvestorProfitSharePercent,@JsonKey(name: 'receipt_reversible_until') DateTime? receiptReversibleUntil,@JsonKey(name: 'can_reverse_receipt') bool canReverseReceipt, List<PurchaseOrderReturn> returns,@JsonKey(name: 'return_state') String returnState,@JsonKey(name: 'can_return') bool canReturn,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'updated_at') DateTime? updatedAt
});


@override $ArrivalRefCopyWith<$Res>? get vendor;@override $ArrivalRefCopyWith<$Res>? get warehouse;@override $PurchaseOrderRateDifferenceCopyWith<$Res>? get rateDifference;

}
/// @nodoc
class __$PurchaseOrderCopyWithImpl<$Res>
    implements _$PurchaseOrderCopyWith<$Res> {
  __$PurchaseOrderCopyWithImpl(this._self, this._then);

  final _PurchaseOrder _self;
  final $Res Function(_PurchaseOrder) _then;

/// Create a copy of PurchaseOrder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? vendorId = null,Object? vendor = freezed,Object? warehouseId = freezed,Object? warehouse = freezed,Object? status = null,Object? statusLabel = null,Object? currencyCode = null,Object? arrivalRate = freezed,Object? systemUsdRate = freezed,Object? fundingRate = freezed,Object? rateDifference = freezed,Object? orderDate = null,Object? expectedDate = freezed,Object? notes = freezed,Object? totalAmount = freezed,Object? totalAdditionalCost = freezed,Object? vendorAmount = freezed,Object? additionalCosts = null,Object? items = null,Object? investorFunding = null,Object? defaultInvestorProfitSharePercent = freezed,Object? receiptReversibleUntil = freezed,Object? canReverseReceipt = null,Object? returns = null,Object? returnState = null,Object? canReturn = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_PurchaseOrder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,vendorId: null == vendorId ? _self.vendorId : vendorId // ignore: cast_nullable_to_non_nullable
as int,vendor: freezed == vendor ? _self.vendor : vendor // ignore: cast_nullable_to_non_nullable
as ArrivalRef?,warehouseId: freezed == warehouseId ? _self.warehouseId : warehouseId // ignore: cast_nullable_to_non_nullable
as int?,warehouse: freezed == warehouse ? _self.warehouse : warehouse // ignore: cast_nullable_to_non_nullable
as ArrivalRef?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PurchaseOrderStatus,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,arrivalRate: freezed == arrivalRate ? _self.arrivalRate : arrivalRate // ignore: cast_nullable_to_non_nullable
as String?,systemUsdRate: freezed == systemUsdRate ? _self.systemUsdRate : systemUsdRate // ignore: cast_nullable_to_non_nullable
as String?,fundingRate: freezed == fundingRate ? _self.fundingRate : fundingRate // ignore: cast_nullable_to_non_nullable
as String?,rateDifference: freezed == rateDifference ? _self.rateDifference : rateDifference // ignore: cast_nullable_to_non_nullable
as PurchaseOrderRateDifference?,orderDate: null == orderDate ? _self.orderDate : orderDate // ignore: cast_nullable_to_non_nullable
as String,expectedDate: freezed == expectedDate ? _self.expectedDate : expectedDate // ignore: cast_nullable_to_non_nullable
as String?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,totalAmount: freezed == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as String?,totalAdditionalCost: freezed == totalAdditionalCost ? _self.totalAdditionalCost : totalAdditionalCost // ignore: cast_nullable_to_non_nullable
as String?,vendorAmount: freezed == vendorAmount ? _self.vendorAmount : vendorAmount // ignore: cast_nullable_to_non_nullable
as String?,additionalCosts: null == additionalCosts ? _self._additionalCosts : additionalCosts // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderAdditionalCost>,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderItem>,investorFunding: null == investorFunding ? _self._investorFunding : investorFunding // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderFunding>,defaultInvestorProfitSharePercent: freezed == defaultInvestorProfitSharePercent ? _self.defaultInvestorProfitSharePercent : defaultInvestorProfitSharePercent // ignore: cast_nullable_to_non_nullable
as String?,receiptReversibleUntil: freezed == receiptReversibleUntil ? _self.receiptReversibleUntil : receiptReversibleUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,canReverseReceipt: null == canReverseReceipt ? _self.canReverseReceipt : canReverseReceipt // ignore: cast_nullable_to_non_nullable
as bool,returns: null == returns ? _self._returns : returns // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderReturn>,returnState: null == returnState ? _self.returnState : returnState // ignore: cast_nullable_to_non_nullable
as String,canReturn: null == canReturn ? _self.canReturn : canReturn // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of PurchaseOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ArrivalRefCopyWith<$Res>? get vendor {
    if (_self.vendor == null) {
    return null;
  }

  return $ArrivalRefCopyWith<$Res>(_self.vendor!, (value) {
    return _then(_self.copyWith(vendor: value));
  });
}/// Create a copy of PurchaseOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ArrivalRefCopyWith<$Res>? get warehouse {
    if (_self.warehouse == null) {
    return null;
  }

  return $ArrivalRefCopyWith<$Res>(_self.warehouse!, (value) {
    return _then(_self.copyWith(warehouse: value));
  });
}/// Create a copy of PurchaseOrder
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PurchaseOrderRateDifferenceCopyWith<$Res>? get rateDifference {
    if (_self.rateDifference == null) {
    return null;
  }

  return $PurchaseOrderRateDifferenceCopyWith<$Res>(_self.rateDifference!, (value) {
    return _then(_self.copyWith(rateDifference: value));
  });
}
}


/// @nodoc
mixin _$PurchaseOrderRateDifference {

@JsonKey(name: 'funding_rate') String get fundingRate;@JsonKey(name: 'arrival_rate') String get arrivalRate;@JsonKey(name: 'per_dollar') String get perDollar; String get direction;/// The funded lines' dollars — what the gap is counted on.
@JsonKey(name: 'funded_dollars') String get fundedDollars;/// [perDollar] × [fundedDollars], in dinars.
 String get dinars;
/// Create a copy of PurchaseOrderRateDifference
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderRateDifferenceCopyWith<PurchaseOrderRateDifference> get copyWith => _$PurchaseOrderRateDifferenceCopyWithImpl<PurchaseOrderRateDifference>(this as PurchaseOrderRateDifference, _$identity);

  /// Serializes this PurchaseOrderRateDifference to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrderRateDifference;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderRateDifference&&(identical(other.fundingRate, _this.fundingRate) || other.fundingRate == _this.fundingRate)&&(identical(other.arrivalRate, _this.arrivalRate) || other.arrivalRate == _this.arrivalRate)&&(identical(other.perDollar, _this.perDollar) || other.perDollar == _this.perDollar)&&(identical(other.direction, _this.direction) || other.direction == _this.direction)&&(identical(other.fundedDollars, _this.fundedDollars) || other.fundedDollars == _this.fundedDollars)&&(identical(other.dinars, _this.dinars) || other.dinars == _this.dinars));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseOrderRateDifference;
  return Object.hash(runtimeType,_this.fundingRate,_this.arrivalRate,_this.perDollar,_this.direction,_this.fundedDollars,_this.dinars);
}

@override
String toString() {
  final _this = this as PurchaseOrderRateDifference;
  return 'PurchaseOrderRateDifference(fundingRate: ${_this.fundingRate}, arrivalRate: ${_this.arrivalRate}, perDollar: ${_this.perDollar}, direction: ${_this.direction}, fundedDollars: ${_this.fundedDollars}, dinars: ${_this.dinars})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderRateDifferenceCopyWith<$Res>  {
  factory $PurchaseOrderRateDifferenceCopyWith(PurchaseOrderRateDifference value, $Res Function(PurchaseOrderRateDifference) _then) = _$PurchaseOrderRateDifferenceCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'funding_rate') String fundingRate,@JsonKey(name: 'arrival_rate') String arrivalRate,@JsonKey(name: 'per_dollar') String perDollar, String direction,@JsonKey(name: 'funded_dollars') String fundedDollars, String dinars
});




}
/// @nodoc
class _$PurchaseOrderRateDifferenceCopyWithImpl<$Res>
    implements $PurchaseOrderRateDifferenceCopyWith<$Res> {
  _$PurchaseOrderRateDifferenceCopyWithImpl(this._self, this._then);

  final PurchaseOrderRateDifference _self;
  final $Res Function(PurchaseOrderRateDifference) _then;

/// Create a copy of PurchaseOrderRateDifference
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fundingRate = null,Object? arrivalRate = null,Object? perDollar = null,Object? direction = null,Object? fundedDollars = null,Object? dinars = null,}) {
  return _then(PurchaseOrderRateDifference(
fundingRate: null == fundingRate ? _self.fundingRate : fundingRate // ignore: cast_nullable_to_non_nullable
as String,arrivalRate: null == arrivalRate ? _self.arrivalRate : arrivalRate // ignore: cast_nullable_to_non_nullable
as String,perDollar: null == perDollar ? _self.perDollar : perDollar // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String,fundedDollars: null == fundedDollars ? _self.fundedDollars : fundedDollars // ignore: cast_nullable_to_non_nullable
as String,dinars: null == dinars ? _self.dinars : dinars // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchaseOrderRateDifference].
extension PurchaseOrderRateDifferencePatterns on PurchaseOrderRateDifference {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrderRateDifference value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrderRateDifference() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrderRateDifference value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderRateDifference():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrderRateDifference value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderRateDifference() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'funding_rate')  String fundingRate, @JsonKey(name: 'arrival_rate')  String arrivalRate, @JsonKey(name: 'per_dollar')  String perDollar,  String direction, @JsonKey(name: 'funded_dollars')  String fundedDollars,  String dinars)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrderRateDifference() when $default != null:
return $default(_that.fundingRate,_that.arrivalRate,_that.perDollar,_that.direction,_that.fundedDollars,_that.dinars);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'funding_rate')  String fundingRate, @JsonKey(name: 'arrival_rate')  String arrivalRate, @JsonKey(name: 'per_dollar')  String perDollar,  String direction, @JsonKey(name: 'funded_dollars')  String fundedDollars,  String dinars)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderRateDifference():
return $default(_that.fundingRate,_that.arrivalRate,_that.perDollar,_that.direction,_that.fundedDollars,_that.dinars);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'funding_rate')  String fundingRate, @JsonKey(name: 'arrival_rate')  String arrivalRate, @JsonKey(name: 'per_dollar')  String perDollar,  String direction, @JsonKey(name: 'funded_dollars')  String fundedDollars,  String dinars)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderRateDifference() when $default != null:
return $default(_that.fundingRate,_that.arrivalRate,_that.perDollar,_that.direction,_that.fundedDollars,_that.dinars);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseOrderRateDifference extends PurchaseOrderRateDifference {
  const _PurchaseOrderRateDifference({@JsonKey(name: 'funding_rate') required this.fundingRate, @JsonKey(name: 'arrival_rate') required this.arrivalRate, @JsonKey(name: 'per_dollar') required this.perDollar, required this.direction, @JsonKey(name: 'funded_dollars') required this.fundedDollars, required this.dinars}): super._();
  factory _PurchaseOrderRateDifference.fromJson(Map<String, dynamic> json) => _$PurchaseOrderRateDifferenceFromJson(json);

@override@JsonKey(name: 'funding_rate') final  String fundingRate;
@override@JsonKey(name: 'arrival_rate') final  String arrivalRate;
@override@JsonKey(name: 'per_dollar') final  String perDollar;
@override final  String direction;
/// The funded lines' dollars — what the gap is counted on.
@override@JsonKey(name: 'funded_dollars') final  String fundedDollars;
/// [perDollar] × [fundedDollars], in dinars.
@override final  String dinars;

/// Create a copy of PurchaseOrderRateDifference
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderRateDifferenceCopyWith<_PurchaseOrderRateDifference> get copyWith => __$PurchaseOrderRateDifferenceCopyWithImpl<_PurchaseOrderRateDifference>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderRateDifferenceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderRateDifference&&(identical(other.fundingRate, fundingRate) || other.fundingRate == fundingRate)&&(identical(other.arrivalRate, arrivalRate) || other.arrivalRate == arrivalRate)&&(identical(other.perDollar, perDollar) || other.perDollar == perDollar)&&(identical(other.direction, direction) || other.direction == direction)&&(identical(other.fundedDollars, fundedDollars) || other.fundedDollars == fundedDollars)&&(identical(other.dinars, dinars) || other.dinars == dinars));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,fundingRate,arrivalRate,perDollar,direction,fundedDollars,dinars);
}

@override
String toString() {
    return 'PurchaseOrderRateDifference(fundingRate: $fundingRate, arrivalRate: $arrivalRate, perDollar: $perDollar, direction: $direction, fundedDollars: $fundedDollars, dinars: $dinars)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderRateDifferenceCopyWith<$Res> implements $PurchaseOrderRateDifferenceCopyWith<$Res> {
  factory _$PurchaseOrderRateDifferenceCopyWith(_PurchaseOrderRateDifference value, $Res Function(_PurchaseOrderRateDifference) _then) = __$PurchaseOrderRateDifferenceCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'funding_rate') String fundingRate,@JsonKey(name: 'arrival_rate') String arrivalRate,@JsonKey(name: 'per_dollar') String perDollar, String direction,@JsonKey(name: 'funded_dollars') String fundedDollars, String dinars
});




}
/// @nodoc
class __$PurchaseOrderRateDifferenceCopyWithImpl<$Res>
    implements _$PurchaseOrderRateDifferenceCopyWith<$Res> {
  __$PurchaseOrderRateDifferenceCopyWithImpl(this._self, this._then);

  final _PurchaseOrderRateDifference _self;
  final $Res Function(_PurchaseOrderRateDifference) _then;

/// Create a copy of PurchaseOrderRateDifference
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fundingRate = null,Object? arrivalRate = null,Object? perDollar = null,Object? direction = null,Object? fundedDollars = null,Object? dinars = null,}) {
  return _then(_PurchaseOrderRateDifference(
fundingRate: null == fundingRate ? _self.fundingRate : fundingRate // ignore: cast_nullable_to_non_nullable
as String,arrivalRate: null == arrivalRate ? _self.arrivalRate : arrivalRate // ignore: cast_nullable_to_non_nullable
as String,perDollar: null == perDollar ? _self.perDollar : perDollar // ignore: cast_nullable_to_non_nullable
as String,direction: null == direction ? _self.direction : direction // ignore: cast_nullable_to_non_nullable
as String,fundedDollars: null == fundedDollars ? _self.fundedDollars : fundedDollars // ignore: cast_nullable_to_non_nullable
as String,dinars: null == dinars ? _self.dinars : dinars // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PurchaseOrderAdditionalCost {

 int get id; String get name;/// A string like every other money field here: `'10.00'` as the server stored it.
 String get amount;/// `LYD` or `USD` — the order's on the vendor's bill, the drawer's when paid from one
/// (USD-ACCOUNTS.md §٧). [amount] is in it. Read it through [currency].
@JsonKey(name: 'currency') String get currencyCode;/// The receipt it was typed on; null on a cost planned when the order was raised.
@JsonKey(name: 'stock_arrival_id') int? get stockArrivalId;/// Who was paid. Null is the vendor's bill; otherwise the drawer that paid it, or the
/// «التزام» it is owed to ([treasuryAccount]'s `kind` is `payable`).
@JsonKey(name: 'treasury_account_id') int? get treasuryAccountId;@JsonKey(name: 'treasury_account') PaymentAccountRef? get treasuryAccount;/// What can still come back. The server reads it off the treasury, so a deal's share of the
/// cost is never in it. Absent everywhere but one order's own screen.
@JsonKey(name: 'refundable_amount') String? get refundableAmount;/// Every refund on this cost, newest first — the ones taken back too.
 List<PurchaseOrderCostRefund> get refunds;
/// Create a copy of PurchaseOrderAdditionalCost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderAdditionalCostCopyWith<PurchaseOrderAdditionalCost> get copyWith => _$PurchaseOrderAdditionalCostCopyWithImpl<PurchaseOrderAdditionalCost>(this as PurchaseOrderAdditionalCost, _$identity);

  /// Serializes this PurchaseOrderAdditionalCost to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrderAdditionalCost;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderAdditionalCost&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.currencyCode, _this.currencyCode) || other.currencyCode == _this.currencyCode)&&(identical(other.stockArrivalId, _this.stockArrivalId) || other.stockArrivalId == _this.stockArrivalId)&&(identical(other.treasuryAccountId, _this.treasuryAccountId) || other.treasuryAccountId == _this.treasuryAccountId)&&(identical(other.treasuryAccount, _this.treasuryAccount) || other.treasuryAccount == _this.treasuryAccount)&&(identical(other.refundableAmount, _this.refundableAmount) || other.refundableAmount == _this.refundableAmount)&&const DeepCollectionEquality().equals(other.refunds, _this.refunds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseOrderAdditionalCost;
  return Object.hash(runtimeType,_this.id,_this.name,_this.amount,_this.currencyCode,_this.stockArrivalId,_this.treasuryAccountId,_this.treasuryAccount,_this.refundableAmount,const DeepCollectionEquality().hash(_this.refunds));
}

@override
String toString() {
  final _this = this as PurchaseOrderAdditionalCost;
  return 'PurchaseOrderAdditionalCost(id: ${_this.id}, name: ${_this.name}, amount: ${_this.amount}, currencyCode: ${_this.currencyCode}, stockArrivalId: ${_this.stockArrivalId}, treasuryAccountId: ${_this.treasuryAccountId}, treasuryAccount: ${_this.treasuryAccount}, refundableAmount: ${_this.refundableAmount}, refunds: ${_this.refunds})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderAdditionalCostCopyWith<$Res>  {
  factory $PurchaseOrderAdditionalCostCopyWith(PurchaseOrderAdditionalCost value, $Res Function(PurchaseOrderAdditionalCost) _then) = _$PurchaseOrderAdditionalCostCopyWithImpl;
@useResult
$Res call({
 int id, String name, String amount,@JsonKey(name: 'currency') String currencyCode,@JsonKey(name: 'stock_arrival_id') int? stockArrivalId,@JsonKey(name: 'treasury_account_id') int? treasuryAccountId,@JsonKey(name: 'treasury_account') PaymentAccountRef? treasuryAccount,@JsonKey(name: 'refundable_amount') String? refundableAmount, List<PurchaseOrderCostRefund> refunds
});


$PaymentAccountRefCopyWith<$Res>? get treasuryAccount;

}
/// @nodoc
class _$PurchaseOrderAdditionalCostCopyWithImpl<$Res>
    implements $PurchaseOrderAdditionalCostCopyWith<$Res> {
  _$PurchaseOrderAdditionalCostCopyWithImpl(this._self, this._then);

  final PurchaseOrderAdditionalCost _self;
  final $Res Function(PurchaseOrderAdditionalCost) _then;

/// Create a copy of PurchaseOrderAdditionalCost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? amount = null,Object? currencyCode = null,Object? stockArrivalId = freezed,Object? treasuryAccountId = freezed,Object? treasuryAccount = freezed,Object? refundableAmount = freezed,Object? refunds = null,}) {
  return _then(PurchaseOrderAdditionalCost(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,stockArrivalId: freezed == stockArrivalId ? _self.stockArrivalId : stockArrivalId // ignore: cast_nullable_to_non_nullable
as int?,treasuryAccountId: freezed == treasuryAccountId ? _self.treasuryAccountId : treasuryAccountId // ignore: cast_nullable_to_non_nullable
as int?,treasuryAccount: freezed == treasuryAccount ? _self.treasuryAccount : treasuryAccount // ignore: cast_nullable_to_non_nullable
as PaymentAccountRef?,refundableAmount: freezed == refundableAmount ? _self.refundableAmount : refundableAmount // ignore: cast_nullable_to_non_nullable
as String?,refunds: null == refunds ? _self.refunds : refunds // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderCostRefund>,
  ));
}
/// Create a copy of PurchaseOrderAdditionalCost
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentAccountRefCopyWith<$Res>? get treasuryAccount {
    if (_self.treasuryAccount == null) {
    return null;
  }

  return $PaymentAccountRefCopyWith<$Res>(_self.treasuryAccount!, (value) {
    return _then(_self.copyWith(treasuryAccount: value));
  });
}
}


/// Adds pattern-matching-related methods to [PurchaseOrderAdditionalCost].
extension PurchaseOrderAdditionalCostPatterns on PurchaseOrderAdditionalCost {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrderAdditionalCost value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrderAdditionalCost() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrderAdditionalCost value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderAdditionalCost():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrderAdditionalCost value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderAdditionalCost() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String amount, @JsonKey(name: 'currency')  String currencyCode, @JsonKey(name: 'stock_arrival_id')  int? stockArrivalId, @JsonKey(name: 'treasury_account_id')  int? treasuryAccountId, @JsonKey(name: 'treasury_account')  PaymentAccountRef? treasuryAccount, @JsonKey(name: 'refundable_amount')  String? refundableAmount,  List<PurchaseOrderCostRefund> refunds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrderAdditionalCost() when $default != null:
return $default(_that.id,_that.name,_that.amount,_that.currencyCode,_that.stockArrivalId,_that.treasuryAccountId,_that.treasuryAccount,_that.refundableAmount,_that.refunds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String amount, @JsonKey(name: 'currency')  String currencyCode, @JsonKey(name: 'stock_arrival_id')  int? stockArrivalId, @JsonKey(name: 'treasury_account_id')  int? treasuryAccountId, @JsonKey(name: 'treasury_account')  PaymentAccountRef? treasuryAccount, @JsonKey(name: 'refundable_amount')  String? refundableAmount,  List<PurchaseOrderCostRefund> refunds)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderAdditionalCost():
return $default(_that.id,_that.name,_that.amount,_that.currencyCode,_that.stockArrivalId,_that.treasuryAccountId,_that.treasuryAccount,_that.refundableAmount,_that.refunds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String amount, @JsonKey(name: 'currency')  String currencyCode, @JsonKey(name: 'stock_arrival_id')  int? stockArrivalId, @JsonKey(name: 'treasury_account_id')  int? treasuryAccountId, @JsonKey(name: 'treasury_account')  PaymentAccountRef? treasuryAccount, @JsonKey(name: 'refundable_amount')  String? refundableAmount,  List<PurchaseOrderCostRefund> refunds)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderAdditionalCost() when $default != null:
return $default(_that.id,_that.name,_that.amount,_that.currencyCode,_that.stockArrivalId,_that.treasuryAccountId,_that.treasuryAccount,_that.refundableAmount,_that.refunds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseOrderAdditionalCost extends PurchaseOrderAdditionalCost {
  const _PurchaseOrderAdditionalCost({required this.id, required this.name, required this.amount, @JsonKey(name: 'currency') this.currencyCode = 'LYD', @JsonKey(name: 'stock_arrival_id') this.stockArrivalId, @JsonKey(name: 'treasury_account_id') this.treasuryAccountId, @JsonKey(name: 'treasury_account') this.treasuryAccount, @JsonKey(name: 'refundable_amount') this.refundableAmount,  List<PurchaseOrderCostRefund> refunds = const <PurchaseOrderCostRefund>[]}): _refunds = refunds,super._();
  factory _PurchaseOrderAdditionalCost.fromJson(Map<String, dynamic> json) => _$PurchaseOrderAdditionalCostFromJson(json);

@override final  int id;
@override final  String name;
/// A string like every other money field here: `'10.00'` as the server stored it.
@override final  String amount;
/// `LYD` or `USD` — the order's on the vendor's bill, the drawer's when paid from one
/// (USD-ACCOUNTS.md §٧). [amount] is in it. Read it through [currency].
@override@JsonKey(name: 'currency') final  String currencyCode;
/// The receipt it was typed on; null on a cost planned when the order was raised.
@override@JsonKey(name: 'stock_arrival_id') final  int? stockArrivalId;
/// Who was paid. Null is the vendor's bill; otherwise the drawer that paid it, or the
/// «التزام» it is owed to ([treasuryAccount]'s `kind` is `payable`).
@override@JsonKey(name: 'treasury_account_id') final  int? treasuryAccountId;
@override@JsonKey(name: 'treasury_account') final  PaymentAccountRef? treasuryAccount;
/// What can still come back. The server reads it off the treasury, so a deal's share of the
/// cost is never in it. Absent everywhere but one order's own screen.
@override@JsonKey(name: 'refundable_amount') final  String? refundableAmount;
/// Every refund on this cost, newest first — the ones taken back too.
 final  List<PurchaseOrderCostRefund> _refunds;
/// Every refund on this cost, newest first — the ones taken back too.
@override@JsonKey() List<PurchaseOrderCostRefund> get refunds {
  if (_refunds is EqualUnmodifiableListView) return _refunds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_refunds);
}


/// Create a copy of PurchaseOrderAdditionalCost
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderAdditionalCostCopyWith<_PurchaseOrderAdditionalCost> get copyWith => __$PurchaseOrderAdditionalCostCopyWithImpl<_PurchaseOrderAdditionalCost>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderAdditionalCostToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderAdditionalCost&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.stockArrivalId, stockArrivalId) || other.stockArrivalId == stockArrivalId)&&(identical(other.treasuryAccountId, treasuryAccountId) || other.treasuryAccountId == treasuryAccountId)&&(identical(other.treasuryAccount, treasuryAccount) || other.treasuryAccount == treasuryAccount)&&(identical(other.refundableAmount, refundableAmount) || other.refundableAmount == refundableAmount)&&const DeepCollectionEquality().equals(other.refunds, _refunds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,amount,currencyCode,stockArrivalId,treasuryAccountId,treasuryAccount,refundableAmount,const DeepCollectionEquality().hash(_refunds));
}

@override
String toString() {
    return 'PurchaseOrderAdditionalCost(id: $id, name: $name, amount: $amount, currencyCode: $currencyCode, stockArrivalId: $stockArrivalId, treasuryAccountId: $treasuryAccountId, treasuryAccount: $treasuryAccount, refundableAmount: $refundableAmount, refunds: $refunds)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderAdditionalCostCopyWith<$Res> implements $PurchaseOrderAdditionalCostCopyWith<$Res> {
  factory _$PurchaseOrderAdditionalCostCopyWith(_PurchaseOrderAdditionalCost value, $Res Function(_PurchaseOrderAdditionalCost) _then) = __$PurchaseOrderAdditionalCostCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String amount,@JsonKey(name: 'currency') String currencyCode,@JsonKey(name: 'stock_arrival_id') int? stockArrivalId,@JsonKey(name: 'treasury_account_id') int? treasuryAccountId,@JsonKey(name: 'treasury_account') PaymentAccountRef? treasuryAccount,@JsonKey(name: 'refundable_amount') String? refundableAmount, List<PurchaseOrderCostRefund> refunds
});


@override $PaymentAccountRefCopyWith<$Res>? get treasuryAccount;

}
/// @nodoc
class __$PurchaseOrderAdditionalCostCopyWithImpl<$Res>
    implements _$PurchaseOrderAdditionalCostCopyWith<$Res> {
  __$PurchaseOrderAdditionalCostCopyWithImpl(this._self, this._then);

  final _PurchaseOrderAdditionalCost _self;
  final $Res Function(_PurchaseOrderAdditionalCost) _then;

/// Create a copy of PurchaseOrderAdditionalCost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? amount = null,Object? currencyCode = null,Object? stockArrivalId = freezed,Object? treasuryAccountId = freezed,Object? treasuryAccount = freezed,Object? refundableAmount = freezed,Object? refunds = null,}) {
  return _then(_PurchaseOrderAdditionalCost(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,stockArrivalId: freezed == stockArrivalId ? _self.stockArrivalId : stockArrivalId // ignore: cast_nullable_to_non_nullable
as int?,treasuryAccountId: freezed == treasuryAccountId ? _self.treasuryAccountId : treasuryAccountId // ignore: cast_nullable_to_non_nullable
as int?,treasuryAccount: freezed == treasuryAccount ? _self.treasuryAccount : treasuryAccount // ignore: cast_nullable_to_non_nullable
as PaymentAccountRef?,refundableAmount: freezed == refundableAmount ? _self.refundableAmount : refundableAmount // ignore: cast_nullable_to_non_nullable
as String?,refunds: null == refunds ? _self._refunds : refunds // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderCostRefund>,
  ));
}

/// Create a copy of PurchaseOrderAdditionalCost
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PaymentAccountRefCopyWith<$Res>? get treasuryAccount {
    if (_self.treasuryAccount == null) {
    return null;
  }

  return $PaymentAccountRefCopyWith<$Res>(_self.treasuryAccount!, (value) {
    return _then(_self.copyWith(treasuryAccount: value));
  });
}
}


/// @nodoc
mixin _$PurchaseOrderCostRefund {

 int get id; String get amount; String get reason;@JsonKey(name: 'recorded_by_name') String? get recordedByName;@JsonKey(name: 'created_at') DateTime? get createdAt;@JsonKey(name: 'is_reversed') bool get isReversed;@JsonKey(name: 'reversal_reason') String? get reversalReason;
/// Create a copy of PurchaseOrderCostRefund
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderCostRefundCopyWith<PurchaseOrderCostRefund> get copyWith => _$PurchaseOrderCostRefundCopyWithImpl<PurchaseOrderCostRefund>(this as PurchaseOrderCostRefund, _$identity);

  /// Serializes this PurchaseOrderCostRefund to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrderCostRefund;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderCostRefund&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.recordedByName, _this.recordedByName) || other.recordedByName == _this.recordedByName)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.isReversed, _this.isReversed) || other.isReversed == _this.isReversed)&&(identical(other.reversalReason, _this.reversalReason) || other.reversalReason == _this.reversalReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseOrderCostRefund;
  return Object.hash(runtimeType,_this.id,_this.amount,_this.reason,_this.recordedByName,_this.createdAt,_this.isReversed,_this.reversalReason);
}

@override
String toString() {
  final _this = this as PurchaseOrderCostRefund;
  return 'PurchaseOrderCostRefund(id: ${_this.id}, amount: ${_this.amount}, reason: ${_this.reason}, recordedByName: ${_this.recordedByName}, createdAt: ${_this.createdAt}, isReversed: ${_this.isReversed}, reversalReason: ${_this.reversalReason})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderCostRefundCopyWith<$Res>  {
  factory $PurchaseOrderCostRefundCopyWith(PurchaseOrderCostRefund value, $Res Function(PurchaseOrderCostRefund) _then) = _$PurchaseOrderCostRefundCopyWithImpl;
@useResult
$Res call({
 int id, String amount, String reason,@JsonKey(name: 'recorded_by_name') String? recordedByName,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'is_reversed') bool isReversed,@JsonKey(name: 'reversal_reason') String? reversalReason
});




}
/// @nodoc
class _$PurchaseOrderCostRefundCopyWithImpl<$Res>
    implements $PurchaseOrderCostRefundCopyWith<$Res> {
  _$PurchaseOrderCostRefundCopyWithImpl(this._self, this._then);

  final PurchaseOrderCostRefund _self;
  final $Res Function(PurchaseOrderCostRefund) _then;

/// Create a copy of PurchaseOrderCostRefund
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? amount = null,Object? reason = null,Object? recordedByName = freezed,Object? createdAt = freezed,Object? isReversed = null,Object? reversalReason = freezed,}) {
  return _then(PurchaseOrderCostRefund(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,recordedByName: freezed == recordedByName ? _self.recordedByName : recordedByName // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,reversalReason: freezed == reversalReason ? _self.reversalReason : reversalReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchaseOrderCostRefund].
extension PurchaseOrderCostRefundPatterns on PurchaseOrderCostRefund {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrderCostRefund value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrderCostRefund() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrderCostRefund value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderCostRefund():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrderCostRefund value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderCostRefund() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String amount,  String reason, @JsonKey(name: 'recorded_by_name')  String? recordedByName, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'is_reversed')  bool isReversed, @JsonKey(name: 'reversal_reason')  String? reversalReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrderCostRefund() when $default != null:
return $default(_that.id,_that.amount,_that.reason,_that.recordedByName,_that.createdAt,_that.isReversed,_that.reversalReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String amount,  String reason, @JsonKey(name: 'recorded_by_name')  String? recordedByName, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'is_reversed')  bool isReversed, @JsonKey(name: 'reversal_reason')  String? reversalReason)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderCostRefund():
return $default(_that.id,_that.amount,_that.reason,_that.recordedByName,_that.createdAt,_that.isReversed,_that.reversalReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String amount,  String reason, @JsonKey(name: 'recorded_by_name')  String? recordedByName, @JsonKey(name: 'created_at')  DateTime? createdAt, @JsonKey(name: 'is_reversed')  bool isReversed, @JsonKey(name: 'reversal_reason')  String? reversalReason)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderCostRefund() when $default != null:
return $default(_that.id,_that.amount,_that.reason,_that.recordedByName,_that.createdAt,_that.isReversed,_that.reversalReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseOrderCostRefund extends PurchaseOrderCostRefund {
  const _PurchaseOrderCostRefund({required this.id, required this.amount, required this.reason, @JsonKey(name: 'recorded_by_name') this.recordedByName, @JsonKey(name: 'created_at') this.createdAt, @JsonKey(name: 'is_reversed') this.isReversed = false, @JsonKey(name: 'reversal_reason') this.reversalReason}): super._();
  factory _PurchaseOrderCostRefund.fromJson(Map<String, dynamic> json) => _$PurchaseOrderCostRefundFromJson(json);

@override final  int id;
@override final  String amount;
@override final  String reason;
@override@JsonKey(name: 'recorded_by_name') final  String? recordedByName;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;
@override@JsonKey(name: 'is_reversed') final  bool isReversed;
@override@JsonKey(name: 'reversal_reason') final  String? reversalReason;

/// Create a copy of PurchaseOrderCostRefund
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderCostRefundCopyWith<_PurchaseOrderCostRefund> get copyWith => __$PurchaseOrderCostRefundCopyWithImpl<_PurchaseOrderCostRefund>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderCostRefundToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderCostRefund&&(identical(other.id, id) || other.id == id)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.recordedByName, recordedByName) || other.recordedByName == recordedByName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.isReversed, isReversed) || other.isReversed == isReversed)&&(identical(other.reversalReason, reversalReason) || other.reversalReason == reversalReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,amount,reason,recordedByName,createdAt,isReversed,reversalReason);
}

@override
String toString() {
    return 'PurchaseOrderCostRefund(id: $id, amount: $amount, reason: $reason, recordedByName: $recordedByName, createdAt: $createdAt, isReversed: $isReversed, reversalReason: $reversalReason)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderCostRefundCopyWith<$Res> implements $PurchaseOrderCostRefundCopyWith<$Res> {
  factory _$PurchaseOrderCostRefundCopyWith(_PurchaseOrderCostRefund value, $Res Function(_PurchaseOrderCostRefund) _then) = __$PurchaseOrderCostRefundCopyWithImpl;
@override @useResult
$Res call({
 int id, String amount, String reason,@JsonKey(name: 'recorded_by_name') String? recordedByName,@JsonKey(name: 'created_at') DateTime? createdAt,@JsonKey(name: 'is_reversed') bool isReversed,@JsonKey(name: 'reversal_reason') String? reversalReason
});




}
/// @nodoc
class __$PurchaseOrderCostRefundCopyWithImpl<$Res>
    implements _$PurchaseOrderCostRefundCopyWith<$Res> {
  __$PurchaseOrderCostRefundCopyWithImpl(this._self, this._then);

  final _PurchaseOrderCostRefund _self;
  final $Res Function(_PurchaseOrderCostRefund) _then;

/// Create a copy of PurchaseOrderCostRefund
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? amount = null,Object? reason = null,Object? recordedByName = freezed,Object? createdAt = freezed,Object? isReversed = null,Object? reversalReason = freezed,}) {
  return _then(_PurchaseOrderCostRefund(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,recordedByName: freezed == recordedByName ? _self.recordedByName : recordedByName // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,reversalReason: freezed == reversalReason ? _self.reversalReason : reversalReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$PurchaseOrderReturn {

 int get id; ArrivalRef? get warehouse;/// `item_price`, `with_cost_share` or `custom`.
@JsonKey(name: 'refund_mode') String get refundMode;@JsonKey(name: 'refund_mode_label') String? get refundModeLabel;/// In the order's currency.
@JsonKey(name: 'refund_amount') String get refundAmount;/// Dinars: what left the shelf at layer cost, and what the return lost against it.
@JsonKey(name: 'stock_value') String get stockValue;@JsonKey(name: 'lost_value') String get lostValue;/// The part of it on the fund's goods, and who took it; null when the return held none.
@JsonKey(name: 'fund_lost_value') String? get fundLostValue;@JsonKey(name: 'loss_borne_by_label') String? get lossBorneByLabel; String? get rate; String get reason;@JsonKey(name: 'returned_at') DateTime? get returnedAt;@JsonKey(name: 'recorded_by_name') String? get recordedByName;@JsonKey(name: 'is_reversed') bool get isReversed;@JsonKey(name: 'reversal_reason') String? get reversalReason; List<PurchaseOrderReturnLine> get items;
/// Create a copy of PurchaseOrderReturn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderReturnCopyWith<PurchaseOrderReturn> get copyWith => _$PurchaseOrderReturnCopyWithImpl<PurchaseOrderReturn>(this as PurchaseOrderReturn, _$identity);

  /// Serializes this PurchaseOrderReturn to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrderReturn;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderReturn&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.warehouse, _this.warehouse) || other.warehouse == _this.warehouse)&&(identical(other.refundMode, _this.refundMode) || other.refundMode == _this.refundMode)&&(identical(other.refundModeLabel, _this.refundModeLabel) || other.refundModeLabel == _this.refundModeLabel)&&(identical(other.refundAmount, _this.refundAmount) || other.refundAmount == _this.refundAmount)&&(identical(other.stockValue, _this.stockValue) || other.stockValue == _this.stockValue)&&(identical(other.lostValue, _this.lostValue) || other.lostValue == _this.lostValue)&&(identical(other.fundLostValue, _this.fundLostValue) || other.fundLostValue == _this.fundLostValue)&&(identical(other.lossBorneByLabel, _this.lossBorneByLabel) || other.lossBorneByLabel == _this.lossBorneByLabel)&&(identical(other.rate, _this.rate) || other.rate == _this.rate)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.returnedAt, _this.returnedAt) || other.returnedAt == _this.returnedAt)&&(identical(other.recordedByName, _this.recordedByName) || other.recordedByName == _this.recordedByName)&&(identical(other.isReversed, _this.isReversed) || other.isReversed == _this.isReversed)&&(identical(other.reversalReason, _this.reversalReason) || other.reversalReason == _this.reversalReason)&&const DeepCollectionEquality().equals(other.items, _this.items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseOrderReturn;
  return Object.hash(runtimeType,_this.id,_this.warehouse,_this.refundMode,_this.refundModeLabel,_this.refundAmount,_this.stockValue,_this.lostValue,_this.fundLostValue,_this.lossBorneByLabel,_this.rate,_this.reason,_this.returnedAt,_this.recordedByName,_this.isReversed,_this.reversalReason,const DeepCollectionEquality().hash(_this.items));
}

@override
String toString() {
  final _this = this as PurchaseOrderReturn;
  return 'PurchaseOrderReturn(id: ${_this.id}, warehouse: ${_this.warehouse}, refundMode: ${_this.refundMode}, refundModeLabel: ${_this.refundModeLabel}, refundAmount: ${_this.refundAmount}, stockValue: ${_this.stockValue}, lostValue: ${_this.lostValue}, fundLostValue: ${_this.fundLostValue}, lossBorneByLabel: ${_this.lossBorneByLabel}, rate: ${_this.rate}, reason: ${_this.reason}, returnedAt: ${_this.returnedAt}, recordedByName: ${_this.recordedByName}, isReversed: ${_this.isReversed}, reversalReason: ${_this.reversalReason}, items: ${_this.items})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderReturnCopyWith<$Res>  {
  factory $PurchaseOrderReturnCopyWith(PurchaseOrderReturn value, $Res Function(PurchaseOrderReturn) _then) = _$PurchaseOrderReturnCopyWithImpl;
@useResult
$Res call({
 int id, ArrivalRef? warehouse,@JsonKey(name: 'refund_mode') String refundMode,@JsonKey(name: 'refund_mode_label') String? refundModeLabel,@JsonKey(name: 'refund_amount') String refundAmount,@JsonKey(name: 'stock_value') String stockValue,@JsonKey(name: 'lost_value') String lostValue,@JsonKey(name: 'fund_lost_value') String? fundLostValue,@JsonKey(name: 'loss_borne_by_label') String? lossBorneByLabel, String? rate, String reason,@JsonKey(name: 'returned_at') DateTime? returnedAt,@JsonKey(name: 'recorded_by_name') String? recordedByName,@JsonKey(name: 'is_reversed') bool isReversed,@JsonKey(name: 'reversal_reason') String? reversalReason, List<PurchaseOrderReturnLine> items
});


$ArrivalRefCopyWith<$Res>? get warehouse;

}
/// @nodoc
class _$PurchaseOrderReturnCopyWithImpl<$Res>
    implements $PurchaseOrderReturnCopyWith<$Res> {
  _$PurchaseOrderReturnCopyWithImpl(this._self, this._then);

  final PurchaseOrderReturn _self;
  final $Res Function(PurchaseOrderReturn) _then;

/// Create a copy of PurchaseOrderReturn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? warehouse = freezed,Object? refundMode = null,Object? refundModeLabel = freezed,Object? refundAmount = null,Object? stockValue = null,Object? lostValue = null,Object? fundLostValue = freezed,Object? lossBorneByLabel = freezed,Object? rate = freezed,Object? reason = null,Object? returnedAt = freezed,Object? recordedByName = freezed,Object? isReversed = null,Object? reversalReason = freezed,Object? items = null,}) {
  return _then(PurchaseOrderReturn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,warehouse: freezed == warehouse ? _self.warehouse : warehouse // ignore: cast_nullable_to_non_nullable
as ArrivalRef?,refundMode: null == refundMode ? _self.refundMode : refundMode // ignore: cast_nullable_to_non_nullable
as String,refundModeLabel: freezed == refundModeLabel ? _self.refundModeLabel : refundModeLabel // ignore: cast_nullable_to_non_nullable
as String?,refundAmount: null == refundAmount ? _self.refundAmount : refundAmount // ignore: cast_nullable_to_non_nullable
as String,stockValue: null == stockValue ? _self.stockValue : stockValue // ignore: cast_nullable_to_non_nullable
as String,lostValue: null == lostValue ? _self.lostValue : lostValue // ignore: cast_nullable_to_non_nullable
as String,fundLostValue: freezed == fundLostValue ? _self.fundLostValue : fundLostValue // ignore: cast_nullable_to_non_nullable
as String?,lossBorneByLabel: freezed == lossBorneByLabel ? _self.lossBorneByLabel : lossBorneByLabel // ignore: cast_nullable_to_non_nullable
as String?,rate: freezed == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as String?,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,returnedAt: freezed == returnedAt ? _self.returnedAt : returnedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,recordedByName: freezed == recordedByName ? _self.recordedByName : recordedByName // ignore: cast_nullable_to_non_nullable
as String?,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,reversalReason: freezed == reversalReason ? _self.reversalReason : reversalReason // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderReturnLine>,
  ));
}
/// Create a copy of PurchaseOrderReturn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ArrivalRefCopyWith<$Res>? get warehouse {
    if (_self.warehouse == null) {
    return null;
  }

  return $ArrivalRefCopyWith<$Res>(_self.warehouse!, (value) {
    return _then(_self.copyWith(warehouse: value));
  });
}
}


/// Adds pattern-matching-related methods to [PurchaseOrderReturn].
extension PurchaseOrderReturnPatterns on PurchaseOrderReturn {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrderReturn value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrderReturn() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrderReturn value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderReturn():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrderReturn value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderReturn() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  ArrivalRef? warehouse, @JsonKey(name: 'refund_mode')  String refundMode, @JsonKey(name: 'refund_mode_label')  String? refundModeLabel, @JsonKey(name: 'refund_amount')  String refundAmount, @JsonKey(name: 'stock_value')  String stockValue, @JsonKey(name: 'lost_value')  String lostValue, @JsonKey(name: 'fund_lost_value')  String? fundLostValue, @JsonKey(name: 'loss_borne_by_label')  String? lossBorneByLabel,  String? rate,  String reason, @JsonKey(name: 'returned_at')  DateTime? returnedAt, @JsonKey(name: 'recorded_by_name')  String? recordedByName, @JsonKey(name: 'is_reversed')  bool isReversed, @JsonKey(name: 'reversal_reason')  String? reversalReason,  List<PurchaseOrderReturnLine> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrderReturn() when $default != null:
return $default(_that.id,_that.warehouse,_that.refundMode,_that.refundModeLabel,_that.refundAmount,_that.stockValue,_that.lostValue,_that.fundLostValue,_that.lossBorneByLabel,_that.rate,_that.reason,_that.returnedAt,_that.recordedByName,_that.isReversed,_that.reversalReason,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  ArrivalRef? warehouse, @JsonKey(name: 'refund_mode')  String refundMode, @JsonKey(name: 'refund_mode_label')  String? refundModeLabel, @JsonKey(name: 'refund_amount')  String refundAmount, @JsonKey(name: 'stock_value')  String stockValue, @JsonKey(name: 'lost_value')  String lostValue, @JsonKey(name: 'fund_lost_value')  String? fundLostValue, @JsonKey(name: 'loss_borne_by_label')  String? lossBorneByLabel,  String? rate,  String reason, @JsonKey(name: 'returned_at')  DateTime? returnedAt, @JsonKey(name: 'recorded_by_name')  String? recordedByName, @JsonKey(name: 'is_reversed')  bool isReversed, @JsonKey(name: 'reversal_reason')  String? reversalReason,  List<PurchaseOrderReturnLine> items)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderReturn():
return $default(_that.id,_that.warehouse,_that.refundMode,_that.refundModeLabel,_that.refundAmount,_that.stockValue,_that.lostValue,_that.fundLostValue,_that.lossBorneByLabel,_that.rate,_that.reason,_that.returnedAt,_that.recordedByName,_that.isReversed,_that.reversalReason,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  ArrivalRef? warehouse, @JsonKey(name: 'refund_mode')  String refundMode, @JsonKey(name: 'refund_mode_label')  String? refundModeLabel, @JsonKey(name: 'refund_amount')  String refundAmount, @JsonKey(name: 'stock_value')  String stockValue, @JsonKey(name: 'lost_value')  String lostValue, @JsonKey(name: 'fund_lost_value')  String? fundLostValue, @JsonKey(name: 'loss_borne_by_label')  String? lossBorneByLabel,  String? rate,  String reason, @JsonKey(name: 'returned_at')  DateTime? returnedAt, @JsonKey(name: 'recorded_by_name')  String? recordedByName, @JsonKey(name: 'is_reversed')  bool isReversed, @JsonKey(name: 'reversal_reason')  String? reversalReason,  List<PurchaseOrderReturnLine> items)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderReturn() when $default != null:
return $default(_that.id,_that.warehouse,_that.refundMode,_that.refundModeLabel,_that.refundAmount,_that.stockValue,_that.lostValue,_that.fundLostValue,_that.lossBorneByLabel,_that.rate,_that.reason,_that.returnedAt,_that.recordedByName,_that.isReversed,_that.reversalReason,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseOrderReturn extends PurchaseOrderReturn {
  const _PurchaseOrderReturn({required this.id, this.warehouse, @JsonKey(name: 'refund_mode') required this.refundMode, @JsonKey(name: 'refund_mode_label') this.refundModeLabel, @JsonKey(name: 'refund_amount') required this.refundAmount, @JsonKey(name: 'stock_value') this.stockValue = '0.00', @JsonKey(name: 'lost_value') this.lostValue = '0.00', @JsonKey(name: 'fund_lost_value') this.fundLostValue, @JsonKey(name: 'loss_borne_by_label') this.lossBorneByLabel, this.rate, required this.reason, @JsonKey(name: 'returned_at') this.returnedAt, @JsonKey(name: 'recorded_by_name') this.recordedByName, @JsonKey(name: 'is_reversed') this.isReversed = false, @JsonKey(name: 'reversal_reason') this.reversalReason,  List<PurchaseOrderReturnLine> items = const <PurchaseOrderReturnLine>[]}): _items = items,super._();
  factory _PurchaseOrderReturn.fromJson(Map<String, dynamic> json) => _$PurchaseOrderReturnFromJson(json);

@override final  int id;
@override final  ArrivalRef? warehouse;
/// `item_price`, `with_cost_share` or `custom`.
@override@JsonKey(name: 'refund_mode') final  String refundMode;
@override@JsonKey(name: 'refund_mode_label') final  String? refundModeLabel;
/// In the order's currency.
@override@JsonKey(name: 'refund_amount') final  String refundAmount;
/// Dinars: what left the shelf at layer cost, and what the return lost against it.
@override@JsonKey(name: 'stock_value') final  String stockValue;
@override@JsonKey(name: 'lost_value') final  String lostValue;
/// The part of it on the fund's goods, and who took it; null when the return held none.
@override@JsonKey(name: 'fund_lost_value') final  String? fundLostValue;
@override@JsonKey(name: 'loss_borne_by_label') final  String? lossBorneByLabel;
@override final  String? rate;
@override final  String reason;
@override@JsonKey(name: 'returned_at') final  DateTime? returnedAt;
@override@JsonKey(name: 'recorded_by_name') final  String? recordedByName;
@override@JsonKey(name: 'is_reversed') final  bool isReversed;
@override@JsonKey(name: 'reversal_reason') final  String? reversalReason;
 final  List<PurchaseOrderReturnLine> _items;
@override@JsonKey() List<PurchaseOrderReturnLine> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of PurchaseOrderReturn
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderReturnCopyWith<_PurchaseOrderReturn> get copyWith => __$PurchaseOrderReturnCopyWithImpl<_PurchaseOrderReturn>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderReturnToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderReturn&&(identical(other.id, id) || other.id == id)&&(identical(other.warehouse, warehouse) || other.warehouse == warehouse)&&(identical(other.refundMode, refundMode) || other.refundMode == refundMode)&&(identical(other.refundModeLabel, refundModeLabel) || other.refundModeLabel == refundModeLabel)&&(identical(other.refundAmount, refundAmount) || other.refundAmount == refundAmount)&&(identical(other.stockValue, stockValue) || other.stockValue == stockValue)&&(identical(other.lostValue, lostValue) || other.lostValue == lostValue)&&(identical(other.fundLostValue, fundLostValue) || other.fundLostValue == fundLostValue)&&(identical(other.lossBorneByLabel, lossBorneByLabel) || other.lossBorneByLabel == lossBorneByLabel)&&(identical(other.rate, rate) || other.rate == rate)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.returnedAt, returnedAt) || other.returnedAt == returnedAt)&&(identical(other.recordedByName, recordedByName) || other.recordedByName == recordedByName)&&(identical(other.isReversed, isReversed) || other.isReversed == isReversed)&&(identical(other.reversalReason, reversalReason) || other.reversalReason == reversalReason)&&const DeepCollectionEquality().equals(other.items, _items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,warehouse,refundMode,refundModeLabel,refundAmount,stockValue,lostValue,fundLostValue,lossBorneByLabel,rate,reason,returnedAt,recordedByName,isReversed,reversalReason,const DeepCollectionEquality().hash(_items));
}

@override
String toString() {
    return 'PurchaseOrderReturn(id: $id, warehouse: $warehouse, refundMode: $refundMode, refundModeLabel: $refundModeLabel, refundAmount: $refundAmount, stockValue: $stockValue, lostValue: $lostValue, fundLostValue: $fundLostValue, lossBorneByLabel: $lossBorneByLabel, rate: $rate, reason: $reason, returnedAt: $returnedAt, recordedByName: $recordedByName, isReversed: $isReversed, reversalReason: $reversalReason, items: $items)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderReturnCopyWith<$Res> implements $PurchaseOrderReturnCopyWith<$Res> {
  factory _$PurchaseOrderReturnCopyWith(_PurchaseOrderReturn value, $Res Function(_PurchaseOrderReturn) _then) = __$PurchaseOrderReturnCopyWithImpl;
@override @useResult
$Res call({
 int id, ArrivalRef? warehouse,@JsonKey(name: 'refund_mode') String refundMode,@JsonKey(name: 'refund_mode_label') String? refundModeLabel,@JsonKey(name: 'refund_amount') String refundAmount,@JsonKey(name: 'stock_value') String stockValue,@JsonKey(name: 'lost_value') String lostValue,@JsonKey(name: 'fund_lost_value') String? fundLostValue,@JsonKey(name: 'loss_borne_by_label') String? lossBorneByLabel, String? rate, String reason,@JsonKey(name: 'returned_at') DateTime? returnedAt,@JsonKey(name: 'recorded_by_name') String? recordedByName,@JsonKey(name: 'is_reversed') bool isReversed,@JsonKey(name: 'reversal_reason') String? reversalReason, List<PurchaseOrderReturnLine> items
});


@override $ArrivalRefCopyWith<$Res>? get warehouse;

}
/// @nodoc
class __$PurchaseOrderReturnCopyWithImpl<$Res>
    implements _$PurchaseOrderReturnCopyWith<$Res> {
  __$PurchaseOrderReturnCopyWithImpl(this._self, this._then);

  final _PurchaseOrderReturn _self;
  final $Res Function(_PurchaseOrderReturn) _then;

/// Create a copy of PurchaseOrderReturn
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? warehouse = freezed,Object? refundMode = null,Object? refundModeLabel = freezed,Object? refundAmount = null,Object? stockValue = null,Object? lostValue = null,Object? fundLostValue = freezed,Object? lossBorneByLabel = freezed,Object? rate = freezed,Object? reason = null,Object? returnedAt = freezed,Object? recordedByName = freezed,Object? isReversed = null,Object? reversalReason = freezed,Object? items = null,}) {
  return _then(_PurchaseOrderReturn(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,warehouse: freezed == warehouse ? _self.warehouse : warehouse // ignore: cast_nullable_to_non_nullable
as ArrivalRef?,refundMode: null == refundMode ? _self.refundMode : refundMode // ignore: cast_nullable_to_non_nullable
as String,refundModeLabel: freezed == refundModeLabel ? _self.refundModeLabel : refundModeLabel // ignore: cast_nullable_to_non_nullable
as String?,refundAmount: null == refundAmount ? _self.refundAmount : refundAmount // ignore: cast_nullable_to_non_nullable
as String,stockValue: null == stockValue ? _self.stockValue : stockValue // ignore: cast_nullable_to_non_nullable
as String,lostValue: null == lostValue ? _self.lostValue : lostValue // ignore: cast_nullable_to_non_nullable
as String,fundLostValue: freezed == fundLostValue ? _self.fundLostValue : fundLostValue // ignore: cast_nullable_to_non_nullable
as String?,lossBorneByLabel: freezed == lossBorneByLabel ? _self.lossBorneByLabel : lossBorneByLabel // ignore: cast_nullable_to_non_nullable
as String?,rate: freezed == rate ? _self.rate : rate // ignore: cast_nullable_to_non_nullable
as String?,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,returnedAt: freezed == returnedAt ? _self.returnedAt : returnedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,recordedByName: freezed == recordedByName ? _self.recordedByName : recordedByName // ignore: cast_nullable_to_non_nullable
as String?,isReversed: null == isReversed ? _self.isReversed : isReversed // ignore: cast_nullable_to_non_nullable
as bool,reversalReason: freezed == reversalReason ? _self.reversalReason : reversalReason // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderReturnLine>,
  ));
}

/// Create a copy of PurchaseOrderReturn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ArrivalRefCopyWith<$Res>? get warehouse {
    if (_self.warehouse == null) {
    return null;
  }

  return $ArrivalRefCopyWith<$Res>(_self.warehouse!, (value) {
    return _then(_self.copyWith(warehouse: value));
  });
}
}


/// @nodoc
mixin _$PurchaseOrderReturnLine {

@JsonKey(name: 'purchase_order_item_id') int get purchaseOrderItemId;@JsonKey(name: 'stock_item_id') int get stockItemId;@JsonKey(name: 'stock_item_name') String? get stockItemName; String get quantity;@JsonKey(name: 'refund_amount') String get refundAmount;
/// Create a copy of PurchaseOrderReturnLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderReturnLineCopyWith<PurchaseOrderReturnLine> get copyWith => _$PurchaseOrderReturnLineCopyWithImpl<PurchaseOrderReturnLine>(this as PurchaseOrderReturnLine, _$identity);

  /// Serializes this PurchaseOrderReturnLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrderReturnLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderReturnLine&&(identical(other.purchaseOrderItemId, _this.purchaseOrderItemId) || other.purchaseOrderItemId == _this.purchaseOrderItemId)&&(identical(other.stockItemId, _this.stockItemId) || other.stockItemId == _this.stockItemId)&&(identical(other.stockItemName, _this.stockItemName) || other.stockItemName == _this.stockItemName)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.refundAmount, _this.refundAmount) || other.refundAmount == _this.refundAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseOrderReturnLine;
  return Object.hash(runtimeType,_this.purchaseOrderItemId,_this.stockItemId,_this.stockItemName,_this.quantity,_this.refundAmount);
}

@override
String toString() {
  final _this = this as PurchaseOrderReturnLine;
  return 'PurchaseOrderReturnLine(purchaseOrderItemId: ${_this.purchaseOrderItemId}, stockItemId: ${_this.stockItemId}, stockItemName: ${_this.stockItemName}, quantity: ${_this.quantity}, refundAmount: ${_this.refundAmount})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderReturnLineCopyWith<$Res>  {
  factory $PurchaseOrderReturnLineCopyWith(PurchaseOrderReturnLine value, $Res Function(PurchaseOrderReturnLine) _then) = _$PurchaseOrderReturnLineCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'purchase_order_item_id') int purchaseOrderItemId,@JsonKey(name: 'stock_item_id') int stockItemId,@JsonKey(name: 'stock_item_name') String? stockItemName, String quantity,@JsonKey(name: 'refund_amount') String refundAmount
});




}
/// @nodoc
class _$PurchaseOrderReturnLineCopyWithImpl<$Res>
    implements $PurchaseOrderReturnLineCopyWith<$Res> {
  _$PurchaseOrderReturnLineCopyWithImpl(this._self, this._then);

  final PurchaseOrderReturnLine _self;
  final $Res Function(PurchaseOrderReturnLine) _then;

/// Create a copy of PurchaseOrderReturnLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? purchaseOrderItemId = null,Object? stockItemId = null,Object? stockItemName = freezed,Object? quantity = null,Object? refundAmount = null,}) {
  return _then(PurchaseOrderReturnLine(
purchaseOrderItemId: null == purchaseOrderItemId ? _self.purchaseOrderItemId : purchaseOrderItemId // ignore: cast_nullable_to_non_nullable
as int,stockItemId: null == stockItemId ? _self.stockItemId : stockItemId // ignore: cast_nullable_to_non_nullable
as int,stockItemName: freezed == stockItemName ? _self.stockItemName : stockItemName // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,refundAmount: null == refundAmount ? _self.refundAmount : refundAmount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchaseOrderReturnLine].
extension PurchaseOrderReturnLinePatterns on PurchaseOrderReturnLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrderReturnLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrderReturnLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrderReturnLine value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderReturnLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrderReturnLine value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderReturnLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'purchase_order_item_id')  int purchaseOrderItemId, @JsonKey(name: 'stock_item_id')  int stockItemId, @JsonKey(name: 'stock_item_name')  String? stockItemName,  String quantity, @JsonKey(name: 'refund_amount')  String refundAmount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrderReturnLine() when $default != null:
return $default(_that.purchaseOrderItemId,_that.stockItemId,_that.stockItemName,_that.quantity,_that.refundAmount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'purchase_order_item_id')  int purchaseOrderItemId, @JsonKey(name: 'stock_item_id')  int stockItemId, @JsonKey(name: 'stock_item_name')  String? stockItemName,  String quantity, @JsonKey(name: 'refund_amount')  String refundAmount)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderReturnLine():
return $default(_that.purchaseOrderItemId,_that.stockItemId,_that.stockItemName,_that.quantity,_that.refundAmount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'purchase_order_item_id')  int purchaseOrderItemId, @JsonKey(name: 'stock_item_id')  int stockItemId, @JsonKey(name: 'stock_item_name')  String? stockItemName,  String quantity, @JsonKey(name: 'refund_amount')  String refundAmount)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderReturnLine() when $default != null:
return $default(_that.purchaseOrderItemId,_that.stockItemId,_that.stockItemName,_that.quantity,_that.refundAmount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseOrderReturnLine implements PurchaseOrderReturnLine {
  const _PurchaseOrderReturnLine({@JsonKey(name: 'purchase_order_item_id') required this.purchaseOrderItemId, @JsonKey(name: 'stock_item_id') required this.stockItemId, @JsonKey(name: 'stock_item_name') this.stockItemName, required this.quantity, @JsonKey(name: 'refund_amount') required this.refundAmount});
  factory _PurchaseOrderReturnLine.fromJson(Map<String, dynamic> json) => _$PurchaseOrderReturnLineFromJson(json);

@override@JsonKey(name: 'purchase_order_item_id') final  int purchaseOrderItemId;
@override@JsonKey(name: 'stock_item_id') final  int stockItemId;
@override@JsonKey(name: 'stock_item_name') final  String? stockItemName;
@override final  String quantity;
@override@JsonKey(name: 'refund_amount') final  String refundAmount;

/// Create a copy of PurchaseOrderReturnLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderReturnLineCopyWith<_PurchaseOrderReturnLine> get copyWith => __$PurchaseOrderReturnLineCopyWithImpl<_PurchaseOrderReturnLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderReturnLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderReturnLine&&(identical(other.purchaseOrderItemId, purchaseOrderItemId) || other.purchaseOrderItemId == purchaseOrderItemId)&&(identical(other.stockItemId, stockItemId) || other.stockItemId == stockItemId)&&(identical(other.stockItemName, stockItemName) || other.stockItemName == stockItemName)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.refundAmount, refundAmount) || other.refundAmount == refundAmount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,purchaseOrderItemId,stockItemId,stockItemName,quantity,refundAmount);
}

@override
String toString() {
    return 'PurchaseOrderReturnLine(purchaseOrderItemId: $purchaseOrderItemId, stockItemId: $stockItemId, stockItemName: $stockItemName, quantity: $quantity, refundAmount: $refundAmount)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderReturnLineCopyWith<$Res> implements $PurchaseOrderReturnLineCopyWith<$Res> {
  factory _$PurchaseOrderReturnLineCopyWith(_PurchaseOrderReturnLine value, $Res Function(_PurchaseOrderReturnLine) _then) = __$PurchaseOrderReturnLineCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'purchase_order_item_id') int purchaseOrderItemId,@JsonKey(name: 'stock_item_id') int stockItemId,@JsonKey(name: 'stock_item_name') String? stockItemName, String quantity,@JsonKey(name: 'refund_amount') String refundAmount
});




}
/// @nodoc
class __$PurchaseOrderReturnLineCopyWithImpl<$Res>
    implements _$PurchaseOrderReturnLineCopyWith<$Res> {
  __$PurchaseOrderReturnLineCopyWithImpl(this._self, this._then);

  final _PurchaseOrderReturnLine _self;
  final $Res Function(_PurchaseOrderReturnLine) _then;

/// Create a copy of PurchaseOrderReturnLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? purchaseOrderItemId = null,Object? stockItemId = null,Object? stockItemName = freezed,Object? quantity = null,Object? refundAmount = null,}) {
  return _then(_PurchaseOrderReturnLine(
purchaseOrderItemId: null == purchaseOrderItemId ? _self.purchaseOrderItemId : purchaseOrderItemId // ignore: cast_nullable_to_non_nullable
as int,stockItemId: null == stockItemId ? _self.stockItemId : stockItemId // ignore: cast_nullable_to_non_nullable
as int,stockItemName: freezed == stockItemName ? _self.stockItemName : stockItemName // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as String,refundAmount: null == refundAmount ? _self.refundAmount : refundAmount // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PurchaseOrderItem {

 int get id;@JsonKey(name: 'stock_item_id') int get stockItemId;/// The shelf itself, in the six fields the server flattens it into — **borrowed from the
/// warehouse model rather than copied**, because a purchase-order line, an arrival line and a
/// balance row all meet the identical shape, and three classes holding it would be three
/// things to keep in step. It carries no `product_name` and no `image_url`, deliberately:
/// two products draw on one pile.
///
/// Nullable because it is `whenLoaded`, though every purchase order the API publishes carries
/// it — `PurchaseOrderListQuery` and the show endpoint both eager-load `items.stockItem`. A
/// missing key draws a fallback rather than failing the page.
@JsonKey(name: 'stock_item') StockItemRef? get stockItem;/// Strings, like every quantity in this app: `'10.000'` as the server stored it. Parsing
/// one to show it is how a decimal quietly becomes `10.0`.
@JsonKey(name: 'quantity_ordered') String get quantityOrdered;@JsonKey(name: 'quantity_received') String get quantityReceived;/// Computed by the server, never here — a client that subtracted would be a second opinion
/// about arithmetic every screen reads as «is anything still coming».
///
/// **Floored at zero.** A line the supplier overshipped owes nothing; what came over the
/// order is [quantityOverReceived], not a negative remainder.
@JsonKey(name: 'quantity_remaining') String get quantityRemaining;/// What arrived beyond what was ordered — `'0.000'` on the ordinary line.
///
/// **Suppliers overship, and the goods are on the shelf either way.** A run of bags comes
/// off the machine heavy and the whole lot turns up, so the receipt is booked in whole and
/// the surplus is named here rather than refused at the door. Sent by the server like every
/// other quantity on this line, and defaulted for a response older than the field.
@JsonKey(name: 'quantity_over_received') String get quantityOverReceived;/// What the vendor charged for this line, and that divided by the quantity.
///
/// **[baseTotalCost] is the one that was typed**; the server derives [baseUnitCost] from it,
/// never the other way around. Null only on a line written before cost tracking existed.
/// **Zero is a real answer** — a free replacement from the vendor costs nothing and is not
/// the same as nobody having said.
@JsonKey(name: 'base_total_cost') String? get baseTotalCost;@JsonKey(name: 'base_unit_cost') String? get baseUnitCost;/// This line's share of the order's delivery, unloading and customs, worked out by the
/// server in proportion to what the line is worth.
@JsonKey(name: 'allocated_additional_cost') String? get allocatedAdditionalCost;/// The landed cost — [baseTotalCost] plus [allocatedAdditionalCost].
///
/// **This is what the goods actually cost us**, and what every screen leads with. Null on a
/// line the allocator never ran over, where the base figures are all there is.
@JsonKey(name: 'final_unit_cost') String? get finalUnitCost;@JsonKey(name: 'final_total_cost') String? get finalTotalCost;/// Null until received. The line's share of the costs typed on the receive screen, and the
/// unit cost its stock actually entered at — over what **arrived**, so it can differ from
/// [finalUnitCost] on a short or an over shipment.
@JsonKey(name: 'arrival_additional_cost') String? get arrivalAdditionalCost;@JsonKey(name: 'landed_unit_cost') String? get landedUnitCost;/// Handed back to the vendor and not taken back since. `'0'` where the server sends none.
@JsonKey(name: 'quantity_returned') String get quantityReturned;/// What this line is counted in, snapshotted from the **stock item** when the line was
/// written — `CreatePurchaseOrder` force-fills it from `stockItem->unit` and never trusts a
/// unit sent by a client, so a request cannot post one the shelf disagrees with.
///
/// Null on a line older than the column, and everything built from it then says nothing
/// rather than guessing — see [PurchaseLineUnit].
 String? get unit;@JsonKey(name: 'unit_label') String? get unitLabel;
/// Create a copy of PurchaseOrderItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderItemCopyWith<PurchaseOrderItem> get copyWith => _$PurchaseOrderItemCopyWithImpl<PurchaseOrderItem>(this as PurchaseOrderItem, _$identity);

  /// Serializes this PurchaseOrderItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrderItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.stockItemId, _this.stockItemId) || other.stockItemId == _this.stockItemId)&&(identical(other.stockItem, _this.stockItem) || other.stockItem == _this.stockItem)&&(identical(other.quantityOrdered, _this.quantityOrdered) || other.quantityOrdered == _this.quantityOrdered)&&(identical(other.quantityReceived, _this.quantityReceived) || other.quantityReceived == _this.quantityReceived)&&(identical(other.quantityRemaining, _this.quantityRemaining) || other.quantityRemaining == _this.quantityRemaining)&&(identical(other.quantityOverReceived, _this.quantityOverReceived) || other.quantityOverReceived == _this.quantityOverReceived)&&(identical(other.baseTotalCost, _this.baseTotalCost) || other.baseTotalCost == _this.baseTotalCost)&&(identical(other.baseUnitCost, _this.baseUnitCost) || other.baseUnitCost == _this.baseUnitCost)&&(identical(other.allocatedAdditionalCost, _this.allocatedAdditionalCost) || other.allocatedAdditionalCost == _this.allocatedAdditionalCost)&&(identical(other.finalUnitCost, _this.finalUnitCost) || other.finalUnitCost == _this.finalUnitCost)&&(identical(other.finalTotalCost, _this.finalTotalCost) || other.finalTotalCost == _this.finalTotalCost)&&(identical(other.arrivalAdditionalCost, _this.arrivalAdditionalCost) || other.arrivalAdditionalCost == _this.arrivalAdditionalCost)&&(identical(other.landedUnitCost, _this.landedUnitCost) || other.landedUnitCost == _this.landedUnitCost)&&(identical(other.quantityReturned, _this.quantityReturned) || other.quantityReturned == _this.quantityReturned)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.unitLabel, _this.unitLabel) || other.unitLabel == _this.unitLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseOrderItem;
  return Object.hash(runtimeType,_this.id,_this.stockItemId,_this.stockItem,_this.quantityOrdered,_this.quantityReceived,_this.quantityRemaining,_this.quantityOverReceived,_this.baseTotalCost,_this.baseUnitCost,_this.allocatedAdditionalCost,_this.finalUnitCost,_this.finalTotalCost,_this.arrivalAdditionalCost,_this.landedUnitCost,_this.quantityReturned,_this.unit,_this.unitLabel);
}

@override
String toString() {
  final _this = this as PurchaseOrderItem;
  return 'PurchaseOrderItem(id: ${_this.id}, stockItemId: ${_this.stockItemId}, stockItem: ${_this.stockItem}, quantityOrdered: ${_this.quantityOrdered}, quantityReceived: ${_this.quantityReceived}, quantityRemaining: ${_this.quantityRemaining}, quantityOverReceived: ${_this.quantityOverReceived}, baseTotalCost: ${_this.baseTotalCost}, baseUnitCost: ${_this.baseUnitCost}, allocatedAdditionalCost: ${_this.allocatedAdditionalCost}, finalUnitCost: ${_this.finalUnitCost}, finalTotalCost: ${_this.finalTotalCost}, arrivalAdditionalCost: ${_this.arrivalAdditionalCost}, landedUnitCost: ${_this.landedUnitCost}, quantityReturned: ${_this.quantityReturned}, unit: ${_this.unit}, unitLabel: ${_this.unitLabel})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderItemCopyWith<$Res>  {
  factory $PurchaseOrderItemCopyWith(PurchaseOrderItem value, $Res Function(PurchaseOrderItem) _then) = _$PurchaseOrderItemCopyWithImpl;
@useResult
$Res call({
 int id,@JsonKey(name: 'stock_item_id') int stockItemId,@JsonKey(name: 'stock_item') StockItemRef? stockItem,@JsonKey(name: 'quantity_ordered') String quantityOrdered,@JsonKey(name: 'quantity_received') String quantityReceived,@JsonKey(name: 'quantity_remaining') String quantityRemaining,@JsonKey(name: 'quantity_over_received') String quantityOverReceived,@JsonKey(name: 'base_total_cost') String? baseTotalCost,@JsonKey(name: 'base_unit_cost') String? baseUnitCost,@JsonKey(name: 'allocated_additional_cost') String? allocatedAdditionalCost,@JsonKey(name: 'final_unit_cost') String? finalUnitCost,@JsonKey(name: 'final_total_cost') String? finalTotalCost,@JsonKey(name: 'arrival_additional_cost') String? arrivalAdditionalCost,@JsonKey(name: 'landed_unit_cost') String? landedUnitCost,@JsonKey(name: 'quantity_returned') String quantityReturned, String? unit,@JsonKey(name: 'unit_label') String? unitLabel
});


$StockItemRefCopyWith<$Res>? get stockItem;

}
/// @nodoc
class _$PurchaseOrderItemCopyWithImpl<$Res>
    implements $PurchaseOrderItemCopyWith<$Res> {
  _$PurchaseOrderItemCopyWithImpl(this._self, this._then);

  final PurchaseOrderItem _self;
  final $Res Function(PurchaseOrderItem) _then;

/// Create a copy of PurchaseOrderItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? stockItemId = null,Object? stockItem = freezed,Object? quantityOrdered = null,Object? quantityReceived = null,Object? quantityRemaining = null,Object? quantityOverReceived = null,Object? baseTotalCost = freezed,Object? baseUnitCost = freezed,Object? allocatedAdditionalCost = freezed,Object? finalUnitCost = freezed,Object? finalTotalCost = freezed,Object? arrivalAdditionalCost = freezed,Object? landedUnitCost = freezed,Object? quantityReturned = null,Object? unit = freezed,Object? unitLabel = freezed,}) {
  return _then(PurchaseOrderItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,stockItemId: null == stockItemId ? _self.stockItemId : stockItemId // ignore: cast_nullable_to_non_nullable
as int,stockItem: freezed == stockItem ? _self.stockItem : stockItem // ignore: cast_nullable_to_non_nullable
as StockItemRef?,quantityOrdered: null == quantityOrdered ? _self.quantityOrdered : quantityOrdered // ignore: cast_nullable_to_non_nullable
as String,quantityReceived: null == quantityReceived ? _self.quantityReceived : quantityReceived // ignore: cast_nullable_to_non_nullable
as String,quantityRemaining: null == quantityRemaining ? _self.quantityRemaining : quantityRemaining // ignore: cast_nullable_to_non_nullable
as String,quantityOverReceived: null == quantityOverReceived ? _self.quantityOverReceived : quantityOverReceived // ignore: cast_nullable_to_non_nullable
as String,baseTotalCost: freezed == baseTotalCost ? _self.baseTotalCost : baseTotalCost // ignore: cast_nullable_to_non_nullable
as String?,baseUnitCost: freezed == baseUnitCost ? _self.baseUnitCost : baseUnitCost // ignore: cast_nullable_to_non_nullable
as String?,allocatedAdditionalCost: freezed == allocatedAdditionalCost ? _self.allocatedAdditionalCost : allocatedAdditionalCost // ignore: cast_nullable_to_non_nullable
as String?,finalUnitCost: freezed == finalUnitCost ? _self.finalUnitCost : finalUnitCost // ignore: cast_nullable_to_non_nullable
as String?,finalTotalCost: freezed == finalTotalCost ? _self.finalTotalCost : finalTotalCost // ignore: cast_nullable_to_non_nullable
as String?,arrivalAdditionalCost: freezed == arrivalAdditionalCost ? _self.arrivalAdditionalCost : arrivalAdditionalCost // ignore: cast_nullable_to_non_nullable
as String?,landedUnitCost: freezed == landedUnitCost ? _self.landedUnitCost : landedUnitCost // ignore: cast_nullable_to_non_nullable
as String?,quantityReturned: null == quantityReturned ? _self.quantityReturned : quantityReturned // ignore: cast_nullable_to_non_nullable
as String,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,unitLabel: freezed == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of PurchaseOrderItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StockItemRefCopyWith<$Res>? get stockItem {
    if (_self.stockItem == null) {
    return null;
  }

  return $StockItemRefCopyWith<$Res>(_self.stockItem!, (value) {
    return _then(_self.copyWith(stockItem: value));
  });
}
}


/// Adds pattern-matching-related methods to [PurchaseOrderItem].
extension PurchaseOrderItemPatterns on PurchaseOrderItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrderItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrderItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrderItem value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrderItem value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'stock_item_id')  int stockItemId, @JsonKey(name: 'stock_item')  StockItemRef? stockItem, @JsonKey(name: 'quantity_ordered')  String quantityOrdered, @JsonKey(name: 'quantity_received')  String quantityReceived, @JsonKey(name: 'quantity_remaining')  String quantityRemaining, @JsonKey(name: 'quantity_over_received')  String quantityOverReceived, @JsonKey(name: 'base_total_cost')  String? baseTotalCost, @JsonKey(name: 'base_unit_cost')  String? baseUnitCost, @JsonKey(name: 'allocated_additional_cost')  String? allocatedAdditionalCost, @JsonKey(name: 'final_unit_cost')  String? finalUnitCost, @JsonKey(name: 'final_total_cost')  String? finalTotalCost, @JsonKey(name: 'arrival_additional_cost')  String? arrivalAdditionalCost, @JsonKey(name: 'landed_unit_cost')  String? landedUnitCost, @JsonKey(name: 'quantity_returned')  String quantityReturned,  String? unit, @JsonKey(name: 'unit_label')  String? unitLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrderItem() when $default != null:
return $default(_that.id,_that.stockItemId,_that.stockItem,_that.quantityOrdered,_that.quantityReceived,_that.quantityRemaining,_that.quantityOverReceived,_that.baseTotalCost,_that.baseUnitCost,_that.allocatedAdditionalCost,_that.finalUnitCost,_that.finalTotalCost,_that.arrivalAdditionalCost,_that.landedUnitCost,_that.quantityReturned,_that.unit,_that.unitLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id, @JsonKey(name: 'stock_item_id')  int stockItemId, @JsonKey(name: 'stock_item')  StockItemRef? stockItem, @JsonKey(name: 'quantity_ordered')  String quantityOrdered, @JsonKey(name: 'quantity_received')  String quantityReceived, @JsonKey(name: 'quantity_remaining')  String quantityRemaining, @JsonKey(name: 'quantity_over_received')  String quantityOverReceived, @JsonKey(name: 'base_total_cost')  String? baseTotalCost, @JsonKey(name: 'base_unit_cost')  String? baseUnitCost, @JsonKey(name: 'allocated_additional_cost')  String? allocatedAdditionalCost, @JsonKey(name: 'final_unit_cost')  String? finalUnitCost, @JsonKey(name: 'final_total_cost')  String? finalTotalCost, @JsonKey(name: 'arrival_additional_cost')  String? arrivalAdditionalCost, @JsonKey(name: 'landed_unit_cost')  String? landedUnitCost, @JsonKey(name: 'quantity_returned')  String quantityReturned,  String? unit, @JsonKey(name: 'unit_label')  String? unitLabel)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderItem():
return $default(_that.id,_that.stockItemId,_that.stockItem,_that.quantityOrdered,_that.quantityReceived,_that.quantityRemaining,_that.quantityOverReceived,_that.baseTotalCost,_that.baseUnitCost,_that.allocatedAdditionalCost,_that.finalUnitCost,_that.finalTotalCost,_that.arrivalAdditionalCost,_that.landedUnitCost,_that.quantityReturned,_that.unit,_that.unitLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id, @JsonKey(name: 'stock_item_id')  int stockItemId, @JsonKey(name: 'stock_item')  StockItemRef? stockItem, @JsonKey(name: 'quantity_ordered')  String quantityOrdered, @JsonKey(name: 'quantity_received')  String quantityReceived, @JsonKey(name: 'quantity_remaining')  String quantityRemaining, @JsonKey(name: 'quantity_over_received')  String quantityOverReceived, @JsonKey(name: 'base_total_cost')  String? baseTotalCost, @JsonKey(name: 'base_unit_cost')  String? baseUnitCost, @JsonKey(name: 'allocated_additional_cost')  String? allocatedAdditionalCost, @JsonKey(name: 'final_unit_cost')  String? finalUnitCost, @JsonKey(name: 'final_total_cost')  String? finalTotalCost, @JsonKey(name: 'arrival_additional_cost')  String? arrivalAdditionalCost, @JsonKey(name: 'landed_unit_cost')  String? landedUnitCost, @JsonKey(name: 'quantity_returned')  String quantityReturned,  String? unit, @JsonKey(name: 'unit_label')  String? unitLabel)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderItem() when $default != null:
return $default(_that.id,_that.stockItemId,_that.stockItem,_that.quantityOrdered,_that.quantityReceived,_that.quantityRemaining,_that.quantityOverReceived,_that.baseTotalCost,_that.baseUnitCost,_that.allocatedAdditionalCost,_that.finalUnitCost,_that.finalTotalCost,_that.arrivalAdditionalCost,_that.landedUnitCost,_that.quantityReturned,_that.unit,_that.unitLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseOrderItem extends PurchaseOrderItem {
  const _PurchaseOrderItem({required this.id, @JsonKey(name: 'stock_item_id') required this.stockItemId, @JsonKey(name: 'stock_item') this.stockItem, @JsonKey(name: 'quantity_ordered') required this.quantityOrdered, @JsonKey(name: 'quantity_received') required this.quantityReceived, @JsonKey(name: 'quantity_remaining') required this.quantityRemaining, @JsonKey(name: 'quantity_over_received') this.quantityOverReceived = '0.000', @JsonKey(name: 'base_total_cost') this.baseTotalCost, @JsonKey(name: 'base_unit_cost') this.baseUnitCost, @JsonKey(name: 'allocated_additional_cost') this.allocatedAdditionalCost, @JsonKey(name: 'final_unit_cost') this.finalUnitCost, @JsonKey(name: 'final_total_cost') this.finalTotalCost, @JsonKey(name: 'arrival_additional_cost') this.arrivalAdditionalCost, @JsonKey(name: 'landed_unit_cost') this.landedUnitCost, @JsonKey(name: 'quantity_returned') this.quantityReturned = '0', this.unit, @JsonKey(name: 'unit_label') this.unitLabel}): super._();
  factory _PurchaseOrderItem.fromJson(Map<String, dynamic> json) => _$PurchaseOrderItemFromJson(json);

@override final  int id;
@override@JsonKey(name: 'stock_item_id') final  int stockItemId;
/// The shelf itself, in the six fields the server flattens it into — **borrowed from the
/// warehouse model rather than copied**, because a purchase-order line, an arrival line and a
/// balance row all meet the identical shape, and three classes holding it would be three
/// things to keep in step. It carries no `product_name` and no `image_url`, deliberately:
/// two products draw on one pile.
///
/// Nullable because it is `whenLoaded`, though every purchase order the API publishes carries
/// it — `PurchaseOrderListQuery` and the show endpoint both eager-load `items.stockItem`. A
/// missing key draws a fallback rather than failing the page.
@override@JsonKey(name: 'stock_item') final  StockItemRef? stockItem;
/// Strings, like every quantity in this app: `'10.000'` as the server stored it. Parsing
/// one to show it is how a decimal quietly becomes `10.0`.
@override@JsonKey(name: 'quantity_ordered') final  String quantityOrdered;
@override@JsonKey(name: 'quantity_received') final  String quantityReceived;
/// Computed by the server, never here — a client that subtracted would be a second opinion
/// about arithmetic every screen reads as «is anything still coming».
///
/// **Floored at zero.** A line the supplier overshipped owes nothing; what came over the
/// order is [quantityOverReceived], not a negative remainder.
@override@JsonKey(name: 'quantity_remaining') final  String quantityRemaining;
/// What arrived beyond what was ordered — `'0.000'` on the ordinary line.
///
/// **Suppliers overship, and the goods are on the shelf either way.** A run of bags comes
/// off the machine heavy and the whole lot turns up, so the receipt is booked in whole and
/// the surplus is named here rather than refused at the door. Sent by the server like every
/// other quantity on this line, and defaulted for a response older than the field.
@override@JsonKey(name: 'quantity_over_received') final  String quantityOverReceived;
/// What the vendor charged for this line, and that divided by the quantity.
///
/// **[baseTotalCost] is the one that was typed**; the server derives [baseUnitCost] from it,
/// never the other way around. Null only on a line written before cost tracking existed.
/// **Zero is a real answer** — a free replacement from the vendor costs nothing and is not
/// the same as nobody having said.
@override@JsonKey(name: 'base_total_cost') final  String? baseTotalCost;
@override@JsonKey(name: 'base_unit_cost') final  String? baseUnitCost;
/// This line's share of the order's delivery, unloading and customs, worked out by the
/// server in proportion to what the line is worth.
@override@JsonKey(name: 'allocated_additional_cost') final  String? allocatedAdditionalCost;
/// The landed cost — [baseTotalCost] plus [allocatedAdditionalCost].
///
/// **This is what the goods actually cost us**, and what every screen leads with. Null on a
/// line the allocator never ran over, where the base figures are all there is.
@override@JsonKey(name: 'final_unit_cost') final  String? finalUnitCost;
@override@JsonKey(name: 'final_total_cost') final  String? finalTotalCost;
/// Null until received. The line's share of the costs typed on the receive screen, and the
/// unit cost its stock actually entered at — over what **arrived**, so it can differ from
/// [finalUnitCost] on a short or an over shipment.
@override@JsonKey(name: 'arrival_additional_cost') final  String? arrivalAdditionalCost;
@override@JsonKey(name: 'landed_unit_cost') final  String? landedUnitCost;
/// Handed back to the vendor and not taken back since. `'0'` where the server sends none.
@override@JsonKey(name: 'quantity_returned') final  String quantityReturned;
/// What this line is counted in, snapshotted from the **stock item** when the line was
/// written — `CreatePurchaseOrder` force-fills it from `stockItem->unit` and never trusts a
/// unit sent by a client, so a request cannot post one the shelf disagrees with.
///
/// Null on a line older than the column, and everything built from it then says nothing
/// rather than guessing — see [PurchaseLineUnit].
@override final  String? unit;
@override@JsonKey(name: 'unit_label') final  String? unitLabel;

/// Create a copy of PurchaseOrderItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderItemCopyWith<_PurchaseOrderItem> get copyWith => __$PurchaseOrderItemCopyWithImpl<_PurchaseOrderItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderItem&&(identical(other.id, id) || other.id == id)&&(identical(other.stockItemId, stockItemId) || other.stockItemId == stockItemId)&&(identical(other.stockItem, stockItem) || other.stockItem == stockItem)&&(identical(other.quantityOrdered, quantityOrdered) || other.quantityOrdered == quantityOrdered)&&(identical(other.quantityReceived, quantityReceived) || other.quantityReceived == quantityReceived)&&(identical(other.quantityRemaining, quantityRemaining) || other.quantityRemaining == quantityRemaining)&&(identical(other.quantityOverReceived, quantityOverReceived) || other.quantityOverReceived == quantityOverReceived)&&(identical(other.baseTotalCost, baseTotalCost) || other.baseTotalCost == baseTotalCost)&&(identical(other.baseUnitCost, baseUnitCost) || other.baseUnitCost == baseUnitCost)&&(identical(other.allocatedAdditionalCost, allocatedAdditionalCost) || other.allocatedAdditionalCost == allocatedAdditionalCost)&&(identical(other.finalUnitCost, finalUnitCost) || other.finalUnitCost == finalUnitCost)&&(identical(other.finalTotalCost, finalTotalCost) || other.finalTotalCost == finalTotalCost)&&(identical(other.arrivalAdditionalCost, arrivalAdditionalCost) || other.arrivalAdditionalCost == arrivalAdditionalCost)&&(identical(other.landedUnitCost, landedUnitCost) || other.landedUnitCost == landedUnitCost)&&(identical(other.quantityReturned, quantityReturned) || other.quantityReturned == quantityReturned)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitLabel, unitLabel) || other.unitLabel == unitLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,stockItemId,stockItem,quantityOrdered,quantityReceived,quantityRemaining,quantityOverReceived,baseTotalCost,baseUnitCost,allocatedAdditionalCost,finalUnitCost,finalTotalCost,arrivalAdditionalCost,landedUnitCost,quantityReturned,unit,unitLabel);
}

@override
String toString() {
    return 'PurchaseOrderItem(id: $id, stockItemId: $stockItemId, stockItem: $stockItem, quantityOrdered: $quantityOrdered, quantityReceived: $quantityReceived, quantityRemaining: $quantityRemaining, quantityOverReceived: $quantityOverReceived, baseTotalCost: $baseTotalCost, baseUnitCost: $baseUnitCost, allocatedAdditionalCost: $allocatedAdditionalCost, finalUnitCost: $finalUnitCost, finalTotalCost: $finalTotalCost, arrivalAdditionalCost: $arrivalAdditionalCost, landedUnitCost: $landedUnitCost, quantityReturned: $quantityReturned, unit: $unit, unitLabel: $unitLabel)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderItemCopyWith<$Res> implements $PurchaseOrderItemCopyWith<$Res> {
  factory _$PurchaseOrderItemCopyWith(_PurchaseOrderItem value, $Res Function(_PurchaseOrderItem) _then) = __$PurchaseOrderItemCopyWithImpl;
@override @useResult
$Res call({
 int id,@JsonKey(name: 'stock_item_id') int stockItemId,@JsonKey(name: 'stock_item') StockItemRef? stockItem,@JsonKey(name: 'quantity_ordered') String quantityOrdered,@JsonKey(name: 'quantity_received') String quantityReceived,@JsonKey(name: 'quantity_remaining') String quantityRemaining,@JsonKey(name: 'quantity_over_received') String quantityOverReceived,@JsonKey(name: 'base_total_cost') String? baseTotalCost,@JsonKey(name: 'base_unit_cost') String? baseUnitCost,@JsonKey(name: 'allocated_additional_cost') String? allocatedAdditionalCost,@JsonKey(name: 'final_unit_cost') String? finalUnitCost,@JsonKey(name: 'final_total_cost') String? finalTotalCost,@JsonKey(name: 'arrival_additional_cost') String? arrivalAdditionalCost,@JsonKey(name: 'landed_unit_cost') String? landedUnitCost,@JsonKey(name: 'quantity_returned') String quantityReturned, String? unit,@JsonKey(name: 'unit_label') String? unitLabel
});


@override $StockItemRefCopyWith<$Res>? get stockItem;

}
/// @nodoc
class __$PurchaseOrderItemCopyWithImpl<$Res>
    implements _$PurchaseOrderItemCopyWith<$Res> {
  __$PurchaseOrderItemCopyWithImpl(this._self, this._then);

  final _PurchaseOrderItem _self;
  final $Res Function(_PurchaseOrderItem) _then;

/// Create a copy of PurchaseOrderItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? stockItemId = null,Object? stockItem = freezed,Object? quantityOrdered = null,Object? quantityReceived = null,Object? quantityRemaining = null,Object? quantityOverReceived = null,Object? baseTotalCost = freezed,Object? baseUnitCost = freezed,Object? allocatedAdditionalCost = freezed,Object? finalUnitCost = freezed,Object? finalTotalCost = freezed,Object? arrivalAdditionalCost = freezed,Object? landedUnitCost = freezed,Object? quantityReturned = null,Object? unit = freezed,Object? unitLabel = freezed,}) {
  return _then(_PurchaseOrderItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,stockItemId: null == stockItemId ? _self.stockItemId : stockItemId // ignore: cast_nullable_to_non_nullable
as int,stockItem: freezed == stockItem ? _self.stockItem : stockItem // ignore: cast_nullable_to_non_nullable
as StockItemRef?,quantityOrdered: null == quantityOrdered ? _self.quantityOrdered : quantityOrdered // ignore: cast_nullable_to_non_nullable
as String,quantityReceived: null == quantityReceived ? _self.quantityReceived : quantityReceived // ignore: cast_nullable_to_non_nullable
as String,quantityRemaining: null == quantityRemaining ? _self.quantityRemaining : quantityRemaining // ignore: cast_nullable_to_non_nullable
as String,quantityOverReceived: null == quantityOverReceived ? _self.quantityOverReceived : quantityOverReceived // ignore: cast_nullable_to_non_nullable
as String,baseTotalCost: freezed == baseTotalCost ? _self.baseTotalCost : baseTotalCost // ignore: cast_nullable_to_non_nullable
as String?,baseUnitCost: freezed == baseUnitCost ? _self.baseUnitCost : baseUnitCost // ignore: cast_nullable_to_non_nullable
as String?,allocatedAdditionalCost: freezed == allocatedAdditionalCost ? _self.allocatedAdditionalCost : allocatedAdditionalCost // ignore: cast_nullable_to_non_nullable
as String?,finalUnitCost: freezed == finalUnitCost ? _self.finalUnitCost : finalUnitCost // ignore: cast_nullable_to_non_nullable
as String?,finalTotalCost: freezed == finalTotalCost ? _self.finalTotalCost : finalTotalCost // ignore: cast_nullable_to_non_nullable
as String?,arrivalAdditionalCost: freezed == arrivalAdditionalCost ? _self.arrivalAdditionalCost : arrivalAdditionalCost // ignore: cast_nullable_to_non_nullable
as String?,landedUnitCost: freezed == landedUnitCost ? _self.landedUnitCost : landedUnitCost // ignore: cast_nullable_to_non_nullable
as String?,quantityReturned: null == quantityReturned ? _self.quantityReturned : quantityReturned // ignore: cast_nullable_to_non_nullable
as String,unit: freezed == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String?,unitLabel: freezed == unitLabel ? _self.unitLabel : unitLabel // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of PurchaseOrderItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StockItemRefCopyWith<$Res>? get stockItem {
    if (_self.stockItem == null) {
    return null;
  }

  return $StockItemRefCopyWith<$Res>(_self.stockItem!, (value) {
    return _then(_self.copyWith(stockItem: value));
  });
}
}


/// @nodoc
mixin _$PurchaseOrderFunding {

@JsonKey(name: 'deal_id') int get dealId; String get code;/// **الصندوقُ ليس شراكةً على هذا اللوري.** لا ممولين يُعدّون ولا نسبٌ جُمّدت — دفع الثمنَ
/// كلَّه من خزينته — فبطاقتُه تقول ما اشتراه وتفتح لوحةَ الصندوق، لا صفحةَ صفقة.
@JsonKey(name: 'is_fund') bool get isFund; String get status;@JsonKey(name: 'status_label') String get statusLabel;/// The investors' share of *this* deal's profit — the company keeps the rest.
@JsonKey(name: 'investor_profit_share_percent') String get investorProfitSharePercent;/// The order's lines this deal paid for. A deal that took the whole lorry names them all.
@JsonKey(name: 'stock_item_ids') List<int> get stockItemIds; List<PurchaseOrderFunder> get investors;
/// Create a copy of PurchaseOrderFunding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderFundingCopyWith<PurchaseOrderFunding> get copyWith => _$PurchaseOrderFundingCopyWithImpl<PurchaseOrderFunding>(this as PurchaseOrderFunding, _$identity);

  /// Serializes this PurchaseOrderFunding to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrderFunding;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderFunding&&(identical(other.dealId, _this.dealId) || other.dealId == _this.dealId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.isFund, _this.isFund) || other.isFund == _this.isFund)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.statusLabel, _this.statusLabel) || other.statusLabel == _this.statusLabel)&&(identical(other.investorProfitSharePercent, _this.investorProfitSharePercent) || other.investorProfitSharePercent == _this.investorProfitSharePercent)&&const DeepCollectionEquality().equals(other.stockItemIds, _this.stockItemIds)&&const DeepCollectionEquality().equals(other.investors, _this.investors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseOrderFunding;
  return Object.hash(runtimeType,_this.dealId,_this.code,_this.isFund,_this.status,_this.statusLabel,_this.investorProfitSharePercent,const DeepCollectionEquality().hash(_this.stockItemIds),const DeepCollectionEquality().hash(_this.investors));
}

@override
String toString() {
  final _this = this as PurchaseOrderFunding;
  return 'PurchaseOrderFunding(dealId: ${_this.dealId}, code: ${_this.code}, isFund: ${_this.isFund}, status: ${_this.status}, statusLabel: ${_this.statusLabel}, investorProfitSharePercent: ${_this.investorProfitSharePercent}, stockItemIds: ${_this.stockItemIds}, investors: ${_this.investors})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderFundingCopyWith<$Res>  {
  factory $PurchaseOrderFundingCopyWith(PurchaseOrderFunding value, $Res Function(PurchaseOrderFunding) _then) = _$PurchaseOrderFundingCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'deal_id') int dealId, String code,@JsonKey(name: 'is_fund') bool isFund, String status,@JsonKey(name: 'status_label') String statusLabel,@JsonKey(name: 'investor_profit_share_percent') String investorProfitSharePercent,@JsonKey(name: 'stock_item_ids') List<int> stockItemIds, List<PurchaseOrderFunder> investors
});




}
/// @nodoc
class _$PurchaseOrderFundingCopyWithImpl<$Res>
    implements $PurchaseOrderFundingCopyWith<$Res> {
  _$PurchaseOrderFundingCopyWithImpl(this._self, this._then);

  final PurchaseOrderFunding _self;
  final $Res Function(PurchaseOrderFunding) _then;

/// Create a copy of PurchaseOrderFunding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dealId = null,Object? code = null,Object? isFund = null,Object? status = null,Object? statusLabel = null,Object? investorProfitSharePercent = null,Object? stockItemIds = null,Object? investors = null,}) {
  return _then(PurchaseOrderFunding(
dealId: null == dealId ? _self.dealId : dealId // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,isFund: null == isFund ? _self.isFund : isFund // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,investorProfitSharePercent: null == investorProfitSharePercent ? _self.investorProfitSharePercent : investorProfitSharePercent // ignore: cast_nullable_to_non_nullable
as String,stockItemIds: null == stockItemIds ? _self.stockItemIds : stockItemIds // ignore: cast_nullable_to_non_nullable
as List<int>,investors: null == investors ? _self.investors : investors // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderFunder>,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchaseOrderFunding].
extension PurchaseOrderFundingPatterns on PurchaseOrderFunding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrderFunding value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrderFunding() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrderFunding value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderFunding():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrderFunding value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderFunding() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'deal_id')  int dealId,  String code, @JsonKey(name: 'is_fund')  bool isFund,  String status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'investor_profit_share_percent')  String investorProfitSharePercent, @JsonKey(name: 'stock_item_ids')  List<int> stockItemIds,  List<PurchaseOrderFunder> investors)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrderFunding() when $default != null:
return $default(_that.dealId,_that.code,_that.isFund,_that.status,_that.statusLabel,_that.investorProfitSharePercent,_that.stockItemIds,_that.investors);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'deal_id')  int dealId,  String code, @JsonKey(name: 'is_fund')  bool isFund,  String status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'investor_profit_share_percent')  String investorProfitSharePercent, @JsonKey(name: 'stock_item_ids')  List<int> stockItemIds,  List<PurchaseOrderFunder> investors)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderFunding():
return $default(_that.dealId,_that.code,_that.isFund,_that.status,_that.statusLabel,_that.investorProfitSharePercent,_that.stockItemIds,_that.investors);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'deal_id')  int dealId,  String code, @JsonKey(name: 'is_fund')  bool isFund,  String status, @JsonKey(name: 'status_label')  String statusLabel, @JsonKey(name: 'investor_profit_share_percent')  String investorProfitSharePercent, @JsonKey(name: 'stock_item_ids')  List<int> stockItemIds,  List<PurchaseOrderFunder> investors)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderFunding() when $default != null:
return $default(_that.dealId,_that.code,_that.isFund,_that.status,_that.statusLabel,_that.investorProfitSharePercent,_that.stockItemIds,_that.investors);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseOrderFunding extends PurchaseOrderFunding {
  const _PurchaseOrderFunding({@JsonKey(name: 'deal_id') required this.dealId, required this.code, @JsonKey(name: 'is_fund') this.isFund = false, required this.status, @JsonKey(name: 'status_label') required this.statusLabel, @JsonKey(name: 'investor_profit_share_percent') required this.investorProfitSharePercent, @JsonKey(name: 'stock_item_ids')  List<int> stockItemIds = const <int>[],  List<PurchaseOrderFunder> investors = const <PurchaseOrderFunder>[]}): _stockItemIds = stockItemIds,_investors = investors,super._();
  factory _PurchaseOrderFunding.fromJson(Map<String, dynamic> json) => _$PurchaseOrderFundingFromJson(json);

@override@JsonKey(name: 'deal_id') final  int dealId;
@override final  String code;
/// **الصندوقُ ليس شراكةً على هذا اللوري.** لا ممولين يُعدّون ولا نسبٌ جُمّدت — دفع الثمنَ
/// كلَّه من خزينته — فبطاقتُه تقول ما اشتراه وتفتح لوحةَ الصندوق، لا صفحةَ صفقة.
@override@JsonKey(name: 'is_fund') final  bool isFund;
@override final  String status;
@override@JsonKey(name: 'status_label') final  String statusLabel;
/// The investors' share of *this* deal's profit — the company keeps the rest.
@override@JsonKey(name: 'investor_profit_share_percent') final  String investorProfitSharePercent;
/// The order's lines this deal paid for. A deal that took the whole lorry names them all.
 final  List<int> _stockItemIds;
/// The order's lines this deal paid for. A deal that took the whole lorry names them all.
@override@JsonKey(name: 'stock_item_ids') List<int> get stockItemIds {
  if (_stockItemIds is EqualUnmodifiableListView) return _stockItemIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stockItemIds);
}

 final  List<PurchaseOrderFunder> _investors;
@override@JsonKey() List<PurchaseOrderFunder> get investors {
  if (_investors is EqualUnmodifiableListView) return _investors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_investors);
}


/// Create a copy of PurchaseOrderFunding
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderFundingCopyWith<_PurchaseOrderFunding> get copyWith => __$PurchaseOrderFundingCopyWithImpl<_PurchaseOrderFunding>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderFundingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderFunding&&(identical(other.dealId, dealId) || other.dealId == dealId)&&(identical(other.code, code) || other.code == code)&&(identical(other.isFund, isFund) || other.isFund == isFund)&&(identical(other.status, status) || other.status == status)&&(identical(other.statusLabel, statusLabel) || other.statusLabel == statusLabel)&&(identical(other.investorProfitSharePercent, investorProfitSharePercent) || other.investorProfitSharePercent == investorProfitSharePercent)&&const DeepCollectionEquality().equals(other.stockItemIds, _stockItemIds)&&const DeepCollectionEquality().equals(other.investors, _investors));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dealId,code,isFund,status,statusLabel,investorProfitSharePercent,const DeepCollectionEquality().hash(_stockItemIds),const DeepCollectionEquality().hash(_investors));
}

@override
String toString() {
    return 'PurchaseOrderFunding(dealId: $dealId, code: $code, isFund: $isFund, status: $status, statusLabel: $statusLabel, investorProfitSharePercent: $investorProfitSharePercent, stockItemIds: $stockItemIds, investors: $investors)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderFundingCopyWith<$Res> implements $PurchaseOrderFundingCopyWith<$Res> {
  factory _$PurchaseOrderFundingCopyWith(_PurchaseOrderFunding value, $Res Function(_PurchaseOrderFunding) _then) = __$PurchaseOrderFundingCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'deal_id') int dealId, String code,@JsonKey(name: 'is_fund') bool isFund, String status,@JsonKey(name: 'status_label') String statusLabel,@JsonKey(name: 'investor_profit_share_percent') String investorProfitSharePercent,@JsonKey(name: 'stock_item_ids') List<int> stockItemIds, List<PurchaseOrderFunder> investors
});




}
/// @nodoc
class __$PurchaseOrderFundingCopyWithImpl<$Res>
    implements _$PurchaseOrderFundingCopyWith<$Res> {
  __$PurchaseOrderFundingCopyWithImpl(this._self, this._then);

  final _PurchaseOrderFunding _self;
  final $Res Function(_PurchaseOrderFunding) _then;

/// Create a copy of PurchaseOrderFunding
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dealId = null,Object? code = null,Object? isFund = null,Object? status = null,Object? statusLabel = null,Object? investorProfitSharePercent = null,Object? stockItemIds = null,Object? investors = null,}) {
  return _then(_PurchaseOrderFunding(
dealId: null == dealId ? _self.dealId : dealId // ignore: cast_nullable_to_non_nullable
as int,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,isFund: null == isFund ? _self.isFund : isFund // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,statusLabel: null == statusLabel ? _self.statusLabel : statusLabel // ignore: cast_nullable_to_non_nullable
as String,investorProfitSharePercent: null == investorProfitSharePercent ? _self.investorProfitSharePercent : investorProfitSharePercent // ignore: cast_nullable_to_non_nullable
as String,stockItemIds: null == stockItemIds ? _self._stockItemIds : stockItemIds // ignore: cast_nullable_to_non_nullable
as List<int>,investors: null == investors ? _self._investors : investors // ignore: cast_nullable_to_non_nullable
as List<PurchaseOrderFunder>,
  ));
}


}


/// @nodoc
mixin _$PurchaseOrderFunder {

@JsonKey(name: 'investor_id') int get investorId; String get name;@JsonKey(name: 'committed_amount') String get committedAmount;@JsonKey(name: 'share_percent') String get sharePercent;
/// Create a copy of PurchaseOrderFunder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseOrderFunderCopyWith<PurchaseOrderFunder> get copyWith => _$PurchaseOrderFunderCopyWithImpl<PurchaseOrderFunder>(this as PurchaseOrderFunder, _$identity);

  /// Serializes this PurchaseOrderFunder to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PurchaseOrderFunder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseOrderFunder&&(identical(other.investorId, _this.investorId) || other.investorId == _this.investorId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.committedAmount, _this.committedAmount) || other.committedAmount == _this.committedAmount)&&(identical(other.sharePercent, _this.sharePercent) || other.sharePercent == _this.sharePercent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PurchaseOrderFunder;
  return Object.hash(runtimeType,_this.investorId,_this.name,_this.committedAmount,_this.sharePercent);
}

@override
String toString() {
  final _this = this as PurchaseOrderFunder;
  return 'PurchaseOrderFunder(investorId: ${_this.investorId}, name: ${_this.name}, committedAmount: ${_this.committedAmount}, sharePercent: ${_this.sharePercent})';
}


}

/// @nodoc
abstract mixin class $PurchaseOrderFunderCopyWith<$Res>  {
  factory $PurchaseOrderFunderCopyWith(PurchaseOrderFunder value, $Res Function(PurchaseOrderFunder) _then) = _$PurchaseOrderFunderCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'investor_id') int investorId, String name,@JsonKey(name: 'committed_amount') String committedAmount,@JsonKey(name: 'share_percent') String sharePercent
});




}
/// @nodoc
class _$PurchaseOrderFunderCopyWithImpl<$Res>
    implements $PurchaseOrderFunderCopyWith<$Res> {
  _$PurchaseOrderFunderCopyWithImpl(this._self, this._then);

  final PurchaseOrderFunder _self;
  final $Res Function(PurchaseOrderFunder) _then;

/// Create a copy of PurchaseOrderFunder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? investorId = null,Object? name = null,Object? committedAmount = null,Object? sharePercent = null,}) {
  return _then(PurchaseOrderFunder(
investorId: null == investorId ? _self.investorId : investorId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,committedAmount: null == committedAmount ? _self.committedAmount : committedAmount // ignore: cast_nullable_to_non_nullable
as String,sharePercent: null == sharePercent ? _self.sharePercent : sharePercent // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PurchaseOrderFunder].
extension PurchaseOrderFunderPatterns on PurchaseOrderFunder {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PurchaseOrderFunder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PurchaseOrderFunder() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PurchaseOrderFunder value)  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderFunder():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PurchaseOrderFunder value)?  $default,){
final _that = this;
switch (_that) {
case _PurchaseOrderFunder() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'investor_id')  int investorId,  String name, @JsonKey(name: 'committed_amount')  String committedAmount, @JsonKey(name: 'share_percent')  String sharePercent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PurchaseOrderFunder() when $default != null:
return $default(_that.investorId,_that.name,_that.committedAmount,_that.sharePercent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'investor_id')  int investorId,  String name, @JsonKey(name: 'committed_amount')  String committedAmount, @JsonKey(name: 'share_percent')  String sharePercent)  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderFunder():
return $default(_that.investorId,_that.name,_that.committedAmount,_that.sharePercent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'investor_id')  int investorId,  String name, @JsonKey(name: 'committed_amount')  String committedAmount, @JsonKey(name: 'share_percent')  String sharePercent)?  $default,) {final _that = this;
switch (_that) {
case _PurchaseOrderFunder() when $default != null:
return $default(_that.investorId,_that.name,_that.committedAmount,_that.sharePercent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PurchaseOrderFunder extends PurchaseOrderFunder {
  const _PurchaseOrderFunder({@JsonKey(name: 'investor_id') required this.investorId, required this.name, @JsonKey(name: 'committed_amount') required this.committedAmount, @JsonKey(name: 'share_percent') required this.sharePercent}): super._();
  factory _PurchaseOrderFunder.fromJson(Map<String, dynamic> json) => _$PurchaseOrderFunderFromJson(json);

@override@JsonKey(name: 'investor_id') final  int investorId;
@override final  String name;
@override@JsonKey(name: 'committed_amount') final  String committedAmount;
@override@JsonKey(name: 'share_percent') final  String sharePercent;

/// Create a copy of PurchaseOrderFunder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseOrderFunderCopyWith<_PurchaseOrderFunder> get copyWith => __$PurchaseOrderFunderCopyWithImpl<_PurchaseOrderFunder>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseOrderFunderToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PurchaseOrderFunder&&(identical(other.investorId, investorId) || other.investorId == investorId)&&(identical(other.name, name) || other.name == name)&&(identical(other.committedAmount, committedAmount) || other.committedAmount == committedAmount)&&(identical(other.sharePercent, sharePercent) || other.sharePercent == sharePercent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,investorId,name,committedAmount,sharePercent);
}

@override
String toString() {
    return 'PurchaseOrderFunder(investorId: $investorId, name: $name, committedAmount: $committedAmount, sharePercent: $sharePercent)';
}


}

/// @nodoc
abstract mixin class _$PurchaseOrderFunderCopyWith<$Res> implements $PurchaseOrderFunderCopyWith<$Res> {
  factory _$PurchaseOrderFunderCopyWith(_PurchaseOrderFunder value, $Res Function(_PurchaseOrderFunder) _then) = __$PurchaseOrderFunderCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'investor_id') int investorId, String name,@JsonKey(name: 'committed_amount') String committedAmount,@JsonKey(name: 'share_percent') String sharePercent
});




}
/// @nodoc
class __$PurchaseOrderFunderCopyWithImpl<$Res>
    implements _$PurchaseOrderFunderCopyWith<$Res> {
  __$PurchaseOrderFunderCopyWithImpl(this._self, this._then);

  final _PurchaseOrderFunder _self;
  final $Res Function(_PurchaseOrderFunder) _then;

/// Create a copy of PurchaseOrderFunder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? investorId = null,Object? name = null,Object? committedAmount = null,Object? sharePercent = null,}) {
  return _then(_PurchaseOrderFunder(
investorId: null == investorId ? _self.investorId : investorId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,committedAmount: null == committedAmount ? _self.committedAmount : committedAmount // ignore: cast_nullable_to_non_nullable
as String,sharePercent: null == sharePercent ? _self.sharePercent : sharePercent // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
