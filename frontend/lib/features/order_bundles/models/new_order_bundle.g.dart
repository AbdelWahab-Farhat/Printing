// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'new_order_bundle.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NewOrderBundle _$NewOrderBundleFromJson(Map<String, dynamic> json) =>
    _NewOrderBundle(
      customerId: (json['customer_id'] as num?)?.toInt(),
      cityId: (json['city_id'] as num?)?.toInt(),
      regionId: (json['region_id'] as num?)?.toInt(),
      customerShopId: (json['customer_shop_id'] as num?)?.toInt(),
      recipientName: json['recipient_name'] as String?,
      recipientPhone: json['recipient_phone'] as String?,
      addressDetails: json['address_details'] as String?,
      deliveryPaidBy: json['delivery_paid_by'] as String?,
      notes: json['notes'] as String?,
      clientToken: json['client_token'] as String?,
      orders:
          (json['orders'] as List<dynamic>?)
              ?.map((e) => BundledOrder.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <BundledOrder>[],
    );

Map<String, dynamic> _$NewOrderBundleToJson(_NewOrderBundle instance) =>
    <String, dynamic>{
      'customer_id': ?instance.customerId,
      'city_id': ?instance.cityId,
      'region_id': ?instance.regionId,
      'customer_shop_id': ?instance.customerShopId,
      'recipient_name': ?instance.recipientName,
      'recipient_phone': ?instance.recipientPhone,
      'address_details': ?instance.addressDetails,
      'delivery_paid_by': ?instance.deliveryPaidBy,
      'notes': ?instance.notes,
      'client_token': ?instance.clientToken,
      'orders': instance.orders.map((e) => e.toJson()).toList(),
    };

_BundledOrder _$BundledOrderFromJson(Map<String, dynamic> json) =>
    _BundledOrder(
      designSource: json['design_source'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => NewOrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      designFee: json['design_fee'] as String?,
      designIds: (json['design_ids'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList(),
      designColors: (json['design_colors'] as List<dynamic>?)
          ?.map((e) => e as Map<String, dynamic>)
          .toList(),
      discount: json['discount'] as String?,
      additionalCost: json['additional_cost'] as String?,
      additionalCostReason: $enumDecodeNullable(
        _$AdditionalCostReasonEnumMap,
        json['additional_cost_reason'],
      ),
      additionalCostNote: json['additional_cost_note'] as String?,
      vendorId: (json['vendor_id'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      isUrgent: json['is_urgent'] as bool?,
    );

Map<String, dynamic> _$BundledOrderToJson(_BundledOrder instance) =>
    <String, dynamic>{
      'design_source': instance.designSource,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'design_fee': ?instance.designFee,
      'design_ids': ?instance.designIds,
      'design_colors': ?instance.designColors,
      'discount': ?instance.discount,
      'additional_cost': ?instance.additionalCost,
      'additional_cost_reason':
          ?_$AdditionalCostReasonEnumMap[instance.additionalCostReason],
      'additional_cost_note': ?instance.additionalCostNote,
      'vendor_id': ?instance.vendorId,
      'notes': ?instance.notes,
      'is_urgent': ?instance.isUrgent,
    };

const _$AdditionalCostReasonEnumMap = {
  AdditionalCostReason.specialPackaging: 'special_packaging',
  AdditionalCostReason.extraService: 'extra_service',
  AdditionalCostReason.modification: 'modification',
  AdditionalCostReason.transport: 'transport',
  AdditionalCostReason.other: 'other',
  AdditionalCostReason.unknown: 'unknown',
};
