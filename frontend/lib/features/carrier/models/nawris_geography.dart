import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'nawris_geography.freezed.dart';
part 'nawris_geography.g.dart';

/// One difference the sync found, as the run's report lists it.
///
/// Mirrors the `findings` entries `SyncNawrisGeography::report()` builds. [kind] stays a string:
/// the set of kinds is the server's, and a kind added later must not break the screen.
@freezed
abstract class NawrisGeographyFinding with _$NawrisGeographyFinding {
  const factory NawrisGeographyFinding({
    required String kind,
    @JsonKey(name: 'city_id') int? cityId,
    @JsonKey(name: 'city_name') String? cityName,
    @JsonKey(name: 'region_id') int? regionId,
    @JsonKey(name: 'region_name') String? regionName,
    @JsonKey(name: 'old_name') String? oldName,
    @JsonKey(name: 'new_name') String? newName,

    /// Orders still waiting to be sent that use the city or region; 0 for kinds that do not count.
    @JsonKey(name: 'affected_orders') @Default(0) int affectedOrders,
  }) = _NawrisGeographyFinding;

  factory NawrisGeographyFinding.fromJson(Map<String, dynamic> json) =>
      _$NawrisGeographyFindingFromJson(json);
}

/// What one run found. Present only on the single-run answer.
@freezed
abstract class NawrisGeographyReport with _$NawrisGeographyReport {
  const factory NawrisGeographyReport({
    @Default(<NawrisGeographyFinding>[]) List<NawrisGeographyFinding> findings,

    /// Our cities that have no match on their list.
    @JsonKey(name: 'unmatched_cities') @Default(<String>[]) List<String> unmatchedCities,

    /// Regions with no match, written "city — region".
    @JsonKey(name: 'unmatched_regions') @Default(<String>[]) List<String> unmatchedRegions,

    /// Cities skipped because their area list came back empty.
    @JsonKey(name: 'skipped_cities') @Default(<String>[]) List<String> skippedCities,
    @Default(0) int applied,
    @Default(0) int pending,

    /// Proposals replaced by a newer finding in this run.
    @Default(0) int superseded,
  }) = _NawrisGeographyReport;

  factory NawrisGeographyReport.fromJson(Map<String, dynamic> json) =>
      _$NawrisGeographyReportFromJson(json);
}

/// One pass of the geography sync.
@freezed
abstract class NawrisGeographyRun with _$NawrisGeographyRun {
  const factory NawrisGeographyRun({
    required int id,
    required String trigger,
    @JsonKey(name: 'dry_run') @Default(false) bool dryRun,
    required String status,
    @JsonKey(name: 'started_at') required DateTime startedAt,
    @JsonKey(name: 'finished_at') DateTime? finishedAt,
    String? error,

    /// Null in the list and while the run is still going.
    NawrisGeographyReport? report,
  }) = _NawrisGeographyRun;

  const NawrisGeographyRun._();

  factory NawrisGeographyRun.fromJson(Map<String, dynamic> json) =>
      _$NawrisGeographyRunFromJson(json);

  bool get isRunning => status == 'running';
}

/// A difference between Nawris's lists and ours, applied or waiting for a decision.
@freezed
abstract class NawrisGeographyChange with _$NawrisGeographyChange {
  const factory NawrisGeographyChange({
    required int id,
    required String kind,
    @JsonKey(name: 'kind_label') required String kindLabel,
    required String status,
    NamedRef? city,
    NamedRef? region,
    @JsonKey(name: 'old_name') String? oldName,
    @JsonKey(name: 'new_name') String? newName,
    @JsonKey(name: 'affected_orders') @Default(0) int affectedOrders,
    @JsonKey(name: 'detected_at') required DateTime detectedAt,
    @JsonKey(name: 'decided_by') NamedRef? decidedBy,
    @JsonKey(name: 'decided_at') DateTime? decidedAt,
  }) = _NawrisGeographyChange;

  factory NawrisGeographyChange.fromJson(Map<String, dynamic> json) =>
      _$NawrisGeographyChangeFromJson(json);
}
