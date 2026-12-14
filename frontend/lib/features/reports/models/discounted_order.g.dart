// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discounted_order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DiscountedOrder _$DiscountedOrderFromJson(Map<String, dynamic> json) =>
    _DiscountedOrder(
      id: (json['id'] as num).toInt(),
      customerName: json['customer_name'] as String?,
      recognizedOn: json['recognized_on'] as String?,
      gross: json['gross'] as String,
      discount: json['discount'] as String,
      grandTotal: json['grand_total'] as String,
      discountShare: json['discount_share'] as String?,
    );

Map<String, dynamic> _$DiscountedOrderToJson(_DiscountedOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'customer_name': instance.customerName,
      'recognized_on': instance.recognizedOn,
      'gross': instance.gross,
      'discount': instance.discount,
      'grand_total': instance.grandTotal,
      'discount_share': instance.discountShare,
    };
