// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nawris_geography.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NawrisGeographyFinding _$NawrisGeographyFindingFromJson(
  Map<String, dynamic> json,
) => _NawrisGeographyFinding(
  kind: json['kind'] as String,
  cityId: (json['city_id'] as num?)?.toInt(),
  cityName: json['city_name'] as String?,
  regionId: (json['region_id'] as num?)?.toInt(),
  regionName: json['region_name'] as String?,
  oldName: json['old_name'] as String?,
  newName: json['new_name'] as String?,
  affectedOrders: (json['affected_orders'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$NawrisGeographyFindingToJson(
  _NawrisGeographyFinding instance,
) => <String, dynamic>{
  'kind': instance.kind,
  'city_id': instance.cityId,
  'city_name': instance.cityName,
  'region_id': instance.regionId,
  'region_name': instance.regionName,
  'old_name': instance.oldName,
  'new_name': instance.newName,
  'affected_orders': instance.affectedOrders,
};

_NawrisGeographyReport _$NawrisGeographyReportFromJson(
  Map<String, dynamic> json,
) => _NawrisGeographyReport(
  findings:
      (json['findings'] as List<dynamic>?)
          ?.map(
            (e) => NawrisGeographyFinding.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <NawrisGeographyFinding>[],
  unmatchedCities:
      (json['unmatched_cities'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  unmatchedRegions:
      (json['unmatched_regions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  skippedCities:
      (json['skipped_cities'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  applied: (json['applied'] as num?)?.toInt() ?? 0,
  pending: (json['pending'] as num?)?.toInt() ?? 0,
  superseded: (json['superseded'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$NawrisGeographyReportToJson(
  _NawrisGeographyReport instance,
) => <String, dynamic>{
  'findings': instance.findings.map((e) => e.toJson()).toList(),
  'unmatched_cities': instance.unmatchedCities,
  'unmatched_regions': instance.unmatchedRegions,
  'skipped_cities': instance.skippedCities,
  'applied': instance.applied,
  'pending': instance.pending,
  'superseded': instance.superseded,
};

_NawrisGeographyRun _$NawrisGeographyRunFromJson(Map<String, dynamic> json) =>
    _NawrisGeographyRun(
      id: (json['id'] as num).toInt(),
      trigger: json['trigger'] as String,
      dryRun: json['dry_run'] as bool? ?? false,
      status: json['status'] as String,
      startedAt: DateTime.parse(json['started_at'] as String),
      finishedAt: json['finished_at'] == null
          ? null
          : DateTime.parse(json['finished_at'] as String),
      error: json['error'] as String?,
      report: json['report'] == null
          ? null
          : NawrisGeographyReport.fromJson(
              json['report'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$NawrisGeographyRunToJson(_NawrisGeographyRun instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trigger': instance.trigger,
      'dry_run': instance.dryRun,
      'status': instance.status,
      'started_at': instance.startedAt.toIso8601String(),
      'finished_at': instance.finishedAt?.toIso8601String(),
      'error': instance.error,
      'report': instance.report?.toJson(),
    };

_NawrisGeographyChange _$NawrisGeographyChangeFromJson(
  Map<String, dynamic> json,
) => _NawrisGeographyChange(
  id: (json['id'] as num).toInt(),
  kind: json['kind'] as String,
  kindLabel: json['kind_label'] as String,
  status: json['status'] as String,
  city: json['city'] == null
      ? null
      : NamedRef.fromJson(json['city'] as Map<String, dynamic>),
  region: json['region'] == null
      ? null
      : NamedRef.fromJson(json['region'] as Map<String, dynamic>),
  oldName: json['old_name'] as String?,
  newName: json['new_name'] as String?,
  affectedOrders: (json['affected_orders'] as num?)?.toInt() ?? 0,
  detectedAt: DateTime.parse(json['detected_at'] as String),
  decidedBy: json['decided_by'] == null
      ? null
      : NamedRef.fromJson(json['decided_by'] as Map<String, dynamic>),
  decidedAt: json['decided_at'] == null
      ? null
      : DateTime.parse(json['decided_at'] as String),
);

Map<String, dynamic> _$NawrisGeographyChangeToJson(
  _NawrisGeographyChange instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind': instance.kind,
  'kind_label': instance.kindLabel,
  'status': instance.status,
  'city': instance.city?.toJson(),
  'region': instance.region?.toJson(),
  'old_name': instance.oldName,
  'new_name': instance.newName,
  'affected_orders': instance.affectedOrders,
  'detected_at': instance.detectedAt.toIso8601String(),
  'decided_by': instance.decidedBy?.toJson(),
  'decided_at': instance.decidedAt?.toIso8601String(),
};
