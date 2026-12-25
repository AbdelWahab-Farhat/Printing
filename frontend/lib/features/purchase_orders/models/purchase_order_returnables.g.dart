// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_order_returnables.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PurchaseOrderReturnables _$PurchaseOrderReturnablesFromJson(
  Map<String, dynamic> json,
) => _PurchaseOrderReturnables(
  currency: json['currency'] as String? ?? 'LYD',
  refundCap: json['refund_cap'] as String? ?? '0.00',
  unbilledValue: json['unbilled_value'] as String? ?? '0.00',
  remaining: json['remaining'] as String?,
  warehouses:
      (json['warehouses'] as List<dynamic>?)
          ?.map((e) => ReturnableWarehouse.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ReturnableWarehouse>[],
);

Map<String, dynamic> _$PurchaseOrderReturnablesToJson(
  _PurchaseOrderReturnables instance,
) => <String, dynamic>{
  'currency': instance.currency,
  'refund_cap': instance.refundCap,
  'unbilled_value': instance.unbilledValue,
  'remaining': instance.remaining,
  'warehouses': instance.warehouses.map((e) => e.toJson()).toList(),
};

_ReturnableWarehouse _$ReturnableWarehouseFromJson(Map<String, dynamic> json) =>
    _ReturnableWarehouse(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      lines:
          (json['lines'] as List<dynamic>?)
              ?.map((e) => ReturnableLine.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ReturnableLine>[],
    );

Map<String, dynamic> _$ReturnableWarehouseToJson(
  _ReturnableWarehouse instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'lines': instance.lines.map((e) => e.toJson()).toList(),
};

_ReturnableLine _$ReturnableLineFromJson(Map<String, dynamic> json) =>
    _ReturnableLine(
      purchaseOrderItemId: (json['purchase_order_item_id'] as num).toInt(),
      stockItemId: (json['stock_item_id'] as num).toInt(),
      returnableQuantity: json['returnable_quantity'] as String,
      unbilledQuantity: json['unbilled_quantity'] as String? ?? '0.000',
      unitPrice: json['unit_price'] as String,
      unitCostShare: json['unit_cost_share'] as String,
      isFunded: json['is_funded'] as bool? ?? false,
      isFundLine: json['is_fund_line'] as bool? ?? false,
    );

Map<String, dynamic> _$ReturnableLineToJson(_ReturnableLine instance) =>
    <String, dynamic>{
      'purchase_order_item_id': instance.purchaseOrderItemId,
      'stock_item_id': instance.stockItemId,
      'returnable_quantity': instance.returnableQuantity,
      'unbilled_quantity': instance.unbilledQuantity,
      'unit_price': instance.unitPrice,
      'unit_cost_share': instance.unitCostShare,
      'is_funded': instance.isFunded,
      'is_fund_line': instance.isFundLine,
    };
