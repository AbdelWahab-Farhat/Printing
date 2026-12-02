// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'instant_prices.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InstantPriceBoard _$InstantPriceBoardFromJson(Map<String, dynamic> json) => _InstantPriceBoard(
  products:
      (json['products'] as List<dynamic>?)
          ?.map((e) => InstantPriceProduct.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <InstantPriceProduct>[],
  branch: json['branch'] == null ? null : NamedRef.fromJson(json['branch'] as Map<String, dynamic>),
  warehouse: json['warehouse'] == null
      ? null
      : NamedRef.fromJson(json['warehouse'] as Map<String, dynamic>),
);

Map<String, dynamic> _$InstantPriceBoardToJson(_InstantPriceBoard instance) => <String, dynamic>{
  'products': instance.products.map((e) => e.toJson()).toList(),
  'branch': instance.branch?.toJson(),
  'warehouse': instance.warehouse?.toJson(),
};

_NamedRef _$NamedRefFromJson(Map<String, dynamic> json) =>
    _NamedRef(id: (json['id'] as num).toInt(), name: json['name'] as String?);

Map<String, dynamic> _$NamedRefToJson(_NamedRef instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
};

_PriceRange _$PriceRangeFromJson(Map<String, dynamic> json) =>
    _PriceRange(min: json['min'] as String, max: json['max'] as String);

Map<String, dynamic> _$PriceRangeToJson(_PriceRange instance) => <String, dynamic>{
  'min': instance.min,
  'max': instance.max,
};

_InstantPriceProduct _$InstantPriceProductFromJson(Map<String, dynamic> json) =>
    _InstantPriceProduct(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      unit: json['unit'] as String,
      unitLabel: json['unit_label'] as String,
      revisionId: (json['revision_id'] as num).toInt(),
      isNew: json['is_new'] as bool? ?? false,
      price: PriceRange.fromJson(json['price'] as Map<String, dynamic>),
      previous: json['previous'] == null
          ? null
          : PriceRange.fromJson(json['previous'] as Map<String, dynamic>),
      alert: json['alert'] as String?,
      needsAcknowledgement: json['needs_acknowledgement'] as bool? ?? false,
      sizes:
          (json['sizes'] as List<dynamic>?)
              ?.map((e) => InstantPriceSize.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <InstantPriceSize>[],
    );

Map<String, dynamic> _$InstantPriceProductToJson(_InstantPriceProduct instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'unit': instance.unit,
      'unit_label': instance.unitLabel,
      'revision_id': instance.revisionId,
      'is_new': instance.isNew,
      'price': instance.price.toJson(),
      'previous': instance.previous?.toJson(),
      'alert': instance.alert,
      'needs_acknowledgement': instance.needsAcknowledgement,
      'sizes': instance.sizes.map((e) => e.toJson()).toList(),
    };

_InstantPriceSize _$InstantPriceSizeFromJson(Map<String, dynamic> json) => _InstantPriceSize(
  id: (json['id'] as num).toInt(),
  label: json['label'] as String,
  widthCm: (json['width_cm'] as num?)?.toInt(),
  heightCm: (json['height_cm'] as num?)?.toInt(),
  price: json['price'] as String,
  tiered: json['tiered'] as bool? ?? false,
  previousPrice: json['previous_price'] as String?,
  isNew: json['is_new'] as bool? ?? false,
  availableQuantity: json['available_quantity'] as String?,
  isAvailable: json['is_available'] as bool?,
);

Map<String, dynamic> _$InstantPriceSizeToJson(_InstantPriceSize instance) => <String, dynamic>{
  'id': instance.id,
  'label': instance.label,
  'width_cm': instance.widthCm,
  'height_cm': instance.heightCm,
  'price': instance.price,
  'tiered': instance.tiered,
  'previous_price': instance.previousPrice,
  'is_new': instance.isNew,
  'available_quantity': instance.availableQuantity,
  'is_available': instance.isAvailable,
};

_InstantPriceAcknowledgement _$InstantPriceAcknowledgementFromJson(Map<String, dynamic> json) =>
    _InstantPriceAcknowledgement(
      productId: (json['product_id'] as num).toInt(),
      revisionId: (json['revision_id'] as num).toInt(),
      acknowledgedAt: json['acknowledged_at'] as String?,
    );

Map<String, dynamic> _$InstantPriceAcknowledgementToJson(_InstantPriceAcknowledgement instance) =>
    <String, dynamic>{
      'product_id': instance.productId,
      'revision_id': instance.revisionId,
      'acknowledged_at': instance.acknowledgedAt,
    };

_InstantPriceReadership _$InstantPriceReadershipFromJson(Map<String, dynamic> json) =>
    _InstantPriceReadership(
      revision: json['revision'] == null
          ? null
          : InstantPriceChangeInfo.fromJson(json['revision'] as Map<String, dynamic>),
      counts: json['counts'] == null
          ? const ReadershipCounts()
          : ReadershipCounts.fromJson(json['counts'] as Map<String, dynamic>),
      employees:
          (json['employees'] as List<dynamic>?)
              ?.map((e) => InstantPriceReader.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <InstantPriceReader>[],
    );

Map<String, dynamic> _$InstantPriceReadershipToJson(_InstantPriceReadership instance) =>
    <String, dynamic>{
      'revision': instance.revision?.toJson(),
      'counts': instance.counts.toJson(),
      'employees': instance.employees.map((e) => e.toJson()).toList(),
    };

_InstantPriceChangeInfo _$InstantPriceChangeInfoFromJson(Map<String, dynamic> json) =>
    _InstantPriceChangeInfo(
      id: (json['id'] as num).toInt(),
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
      changedBy: json['changed_by'] == null
          ? null
          : NamedRef.fromJson(json['changed_by'] as Map<String, dynamic>),
      price: PriceRange.fromJson(json['price'] as Map<String, dynamic>),
      previous: json['previous'] == null
          ? null
          : PriceRange.fromJson(json['previous'] as Map<String, dynamic>),
      summary: json['summary'] as String?,
    );

Map<String, dynamic> _$InstantPriceChangeInfoToJson(_InstantPriceChangeInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'created_at': instance.createdAt?.toIso8601String(),
      'changed_by': instance.changedBy?.toJson(),
      'price': instance.price.toJson(),
      'previous': instance.previous?.toJson(),
      'summary': instance.summary,
    };

_ReadershipCounts _$ReadershipCountsFromJson(Map<String, dynamic> json) => _ReadershipCounts(
  seen: (json['seen'] as num?)?.toInt() ?? 0,
  notSeen: (json['not_seen'] as num?)?.toInt() ?? 0,
  notRequired: (json['not_required'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$ReadershipCountsToJson(_ReadershipCounts instance) => <String, dynamic>{
  'seen': instance.seen,
  'not_seen': instance.notSeen,
  'not_required': instance.notRequired,
};

_InstantPriceReader _$InstantPriceReaderFromJson(Map<String, dynamic> json) => _InstantPriceReader(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  status: json['status'] as String,
  seenAt: json['seen_at'] == null ? null : DateTime.parse(json['seen_at'] as String),
);

Map<String, dynamic> _$InstantPriceReaderToJson(_InstantPriceReader instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'status': instance.status,
  'seen_at': instance.seenAt?.toIso8601String(),
};
