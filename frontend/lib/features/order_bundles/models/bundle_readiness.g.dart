// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bundle_readiness.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BundleReadiness _$BundleReadinessFromJson(Map<String, dynamic> json) =>
    _BundleReadiness(
      state: $enumDecode(
        _$BundleStateEnumMap,
        json['state'],
        unknownValue: BundleState.unknown,
      ),
      readyCount: (json['ready_count'] as num).toInt(),
      activeCount: (json['active_count'] as num).toInt(),
      deliveredCount: (json['delivered_count'] as num).toInt(),
    );

Map<String, dynamic> _$BundleReadinessToJson(_BundleReadiness instance) =>
    <String, dynamic>{
      'state': _$BundleStateEnumMap[instance.state]!,
      'ready_count': instance.readyCount,
      'active_count': instance.activeCount,
      'delivered_count': instance.deliveredCount,
    };

const _$BundleStateEnumMap = {
  BundleState.empty: 'empty',
  BundleState.allCancelled: 'all_cancelled',
  BundleState.notReady: 'not_ready',
  BundleState.partiallyReady: 'partially_ready',
  BundleState.ready: 'ready',
  BundleState.delivered: 'delivered',
  BundleState.unknown: 'unknown',
};
