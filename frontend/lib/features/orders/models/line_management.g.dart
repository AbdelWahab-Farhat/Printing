// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'line_management.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LineManagement _$LineManagementFromJson(Map<String, dynamic> json) =>
    _LineManagement(
      available: json['available'] as bool? ?? false,
      reason: json['reason'] as String?,
      version: json['version'] as String? ?? '',
      lines:
          (json['lines'] as List<dynamic>?)
              ?.map((e) => ManagedLine.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ManagedLine>[],
      notices:
          (json['notices'] as List<dynamic>?)
              ?.map((e) => TransitionField.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TransitionField>[],
    );

Map<String, dynamic> _$LineManagementToJson(_LineManagement instance) =>
    <String, dynamic>{
      'available': instance.available,
      'reason': instance.reason,
      'version': instance.version,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
      'notices': instance.notices.map((e) => e.toJson()).toList(),
    };

_ManagedLine _$ManagedLineFromJson(Map<String, dynamic> json) => _ManagedLine(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  unitPrice: json['unit_price'] as String?,
  lineTotal: json['line_total'] as String?,
  fields:
      (json['fields'] as List<dynamic>?)
          ?.map((e) => TransitionField.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <TransitionField>[],
);

Map<String, dynamic> _$ManagedLineToJson(_ManagedLine instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'unit_price': instance.unitPrice,
      'line_total': instance.lineTotal,
      'fields': instance.fields.map((e) => e.toJson()).toList(),
    };

_OrderLineEdit _$OrderLineEditFromJson(Map<String, dynamic> json) =>
    _OrderLineEdit(
      id: (json['id'] as num).toInt(),
      orderItemId: (json['order_item_id'] as num).toInt(),
      title: json['title'] as String?,
      userName: json['user_name'] as String?,
      orderStatusLabel: json['order_status_label'] as String?,
      quantityBefore: json['quantity_before'] as String,
      quantityAfter: json['quantity_after'] as String,
      stockQuantityBefore: json['stock_quantity_before'] as String?,
      stockQuantityAfter: json['stock_quantity_after'] as String?,
      unitPriceBefore: json['unit_price_before'] as String?,
      unitPriceAfter: json['unit_price_after'] as String?,
      lineTotalBefore: json['line_total_before'] as String?,
      lineTotalAfter: json['line_total_after'] as String?,
      grandTotalBefore: json['grand_total_before'] as String,
      grandTotalAfter: json['grand_total_after'] as String,
      createdAt: json['created_at'] as String?,
    );

Map<String, dynamic> _$OrderLineEditToJson(_OrderLineEdit instance) =>
    <String, dynamic>{
      'id': instance.id,
      'order_item_id': instance.orderItemId,
      'title': instance.title,
      'user_name': instance.userName,
      'order_status_label': instance.orderStatusLabel,
      'quantity_before': instance.quantityBefore,
      'quantity_after': instance.quantityAfter,
      'stock_quantity_before': instance.stockQuantityBefore,
      'stock_quantity_after': instance.stockQuantityAfter,
      'unit_price_before': instance.unitPriceBefore,
      'unit_price_after': instance.unitPriceAfter,
      'line_total_before': instance.lineTotalBefore,
      'line_total_after': instance.lineTotalAfter,
      'grand_total_before': instance.grandTotalBefore,
      'grand_total_after': instance.grandTotalAfter,
      'created_at': instance.createdAt,
    };

_LineEditPreview _$LineEditPreviewFromJson(Map<String, dynamic> json) =>
    _LineEditPreview(
      grandTotalBefore: json['grand_total_before'] as String,
      grandTotalAfter: json['grand_total_after'] as String,
      lines:
          (json['lines'] as List<dynamic>?)
              ?.map(
                (e) => LineEditPreviewLine.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const <LineEditPreviewLine>[],
    );

Map<String, dynamic> _$LineEditPreviewToJson(_LineEditPreview instance) =>
    <String, dynamic>{
      'grand_total_before': instance.grandTotalBefore,
      'grand_total_after': instance.grandTotalAfter,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
    };

_LineEditPreviewLine _$LineEditPreviewLineFromJson(Map<String, dynamic> json) =>
    _LineEditPreviewLine(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      unit: json['unit'] as String?,
      stockUnit: json['stock_unit'] as String?,
      quantityBefore: json['quantity_before'] as String,
      quantityAfter: json['quantity_after'] as String,
      stockQuantityBefore: json['stock_quantity_before'] as String?,
      stockQuantityAfter: json['stock_quantity_after'] as String?,
      lineTotalBefore: json['line_total_before'] as String?,
      lineTotalAfter: json['line_total_after'] as String?,
    );

Map<String, dynamic> _$LineEditPreviewLineToJson(
  _LineEditPreviewLine instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'unit': instance.unit,
  'stock_unit': instance.stockUnit,
  'quantity_before': instance.quantityBefore,
  'quantity_after': instance.quantityAfter,
  'stock_quantity_before': instance.stockQuantityBefore,
  'stock_quantity_after': instance.stockQuantityAfter,
  'line_total_before': instance.lineTotalBefore,
  'line_total_after': instance.lineTotalAfter,
};
