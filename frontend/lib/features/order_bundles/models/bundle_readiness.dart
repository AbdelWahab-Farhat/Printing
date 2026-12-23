import 'package:freezed_annotation/freezed_annotation.dart';

part 'bundle_readiness.freezed.dart';
part 'bundle_readiness.g.dart';

/// Where a bundle stands, as the server works it out from its orders.
enum BundleState {
  @JsonValue('empty')
  empty,
  @JsonValue('all_cancelled')
  allCancelled,
  @JsonValue('not_ready')
  notReady,
  @JsonValue('partially_ready')
  partiallyReady,
  @JsonValue('ready')
  ready,
  @JsonValue('delivered')
  delivered,

  /// A state a newer server knows and this build does not: drawn grey, with the figures.
  unknown,
}

/// How many of a bundle's orders are ready. The rule lives on the server; the app only says it.
@freezed
abstract class BundleReadiness with _$BundleReadiness {
  const factory BundleReadiness({
    @JsonKey(unknownEnumValue: BundleState.unknown) required BundleState state,
    @JsonKey(name: 'ready_count') required int readyCount,

    /// The orders that count, cancelled ones left out: the number after the slash.
    @JsonKey(name: 'active_count') required int activeCount,
    @JsonKey(name: 'delivered_count') required int deliveredCount,
  }) = _BundleReadiness;

  const BundleReadiness._();

  factory BundleReadiness.fromJson(Map<String, dynamic> json) => _$BundleReadinessFromJson(json);

  String get label => switch (state) {
    BundleState.empty => 'لا توجد طلبيات',
    BundleState.allCancelled => 'كل الطلبيات ملغاة',
    BundleState.delivered => 'مكتملة التسليم',
    BundleState.notReady ||
    BundleState.partiallyReady ||
    BundleState.ready ||
    BundleState.unknown => '$readyCount/$activeCount جاهزة',
  };
}
