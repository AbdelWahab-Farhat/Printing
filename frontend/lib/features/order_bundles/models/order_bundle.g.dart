// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_bundle.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderBundle _$OrderBundleFromJson(Map<String, dynamic> json) => _OrderBundle(
  id: (json['id'] as num).toInt(),
  code: json['code'] as String,
  customerId: (json['customer_id'] as num).toInt(),
  customer: json['customer'] == null
      ? null
      : Customer.fromJson(json['customer'] as Map<String, dynamic>),
  notes: json['notes'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  ordersCount: (json['orders_count'] as num).toInt(),
  statusCounts:
      (json['status_counts'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const <String, int>{},
  totals: OrderBundleTotals.fromJson(json['totals'] as Map<String, dynamic>),
  readiness: json['readiness'] == null
      ? null
      : BundleReadiness.fromJson(json['readiness'] as Map<String, dynamic>),
  orders:
      (json['orders'] as List<dynamic>?)
          ?.map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Order>[],
);

Map<String, dynamic> _$OrderBundleToJson(_OrderBundle instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'customer_id': instance.customerId,
      'customer': instance.customer?.toJson(),
      'notes': instance.notes,
      'created_at': instance.createdAt?.toIso8601String(),
      'orders_count': instance.ordersCount,
      'status_counts': instance.statusCounts,
      'totals': instance.totals.toJson(),
      'readiness': instance.readiness?.toJson(),
      'orders': instance.orders.map((e) => e.toJson()).toList(),
    };

_OrderBundleTotals _$OrderBundleTotalsFromJson(Map<String, dynamic> json) =>
    _OrderBundleTotals(
      grandTotal: json['grand_total'] as String,
      paidAmount: json['paid_amount'] as String,
      remainingAmount: json['remaining_amount'] as String,
    );

Map<String, dynamic> _$OrderBundleTotalsToJson(_OrderBundleTotals instance) =>
    <String, dynamic>{
      'grand_total': instance.grandTotal,
      'paid_amount': instance.paidAmount,
      'remaining_amount': instance.remainingAmount,
    };

_OrderBundleRef _$OrderBundleRefFromJson(Map<String, dynamic> json) =>
    _OrderBundleRef(
      id: (json['id'] as num).toInt(),
      code: json['code'] as String,
      ordersCount: (json['orders_count'] as num).toInt(),
      readiness: json['readiness'] == null
          ? null
          : BundleReadiness.fromJson(json['readiness'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$OrderBundleRefToJson(_OrderBundleRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'orders_count': instance.ordersCount,
      'readiness': instance.readiness?.toJson(),
    };
