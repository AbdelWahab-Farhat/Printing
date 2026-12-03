import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/carrier/models/nawris_geography.dart';
import 'package:dayaa/features/carrier/repositories/carrier_repository.dart';
import 'package:dayaa/features/orders/models/order.dart';

/// The geography sync's past runs, newest first.
class GetNawrisGeographyRuns {
  const GetNawrisGeographyRuns(this._repository);

  final CarrierRepository _repository;

  Future<Either<Failure, Paginated<NawrisGeographyRun>>> call({required int page}) =>
      _repository.geographyRuns(page: page);
}

/// One run with its report. This is the call the screen polls while a run is going.
class GetNawrisGeographyRun {
  const GetNawrisGeographyRun(this._repository);

  final CarrierRepository _repository;

  Future<Either<Failure, NawrisGeographyRun>> call(int id) => _repository.geographyRun(id);
}

/// Starts a sync; the answer is the run, still running. A [dryRun] writes nothing.
class SyncNawrisGeography {
  const SyncNawrisGeography(this._repository);

  final CarrierRepository _repository;

  Future<Either<Failure, NawrisGeographyRun>> call({required bool dryRun}) =>
      _repository.syncGeography(dryRun: dryRun);
}

/// The changes, by [status]: `pending`, `applied` or `decided`.
class GetNawrisGeographyChanges {
  const GetNawrisGeographyChanges(this._repository);

  final CarrierRepository _repository;

  Future<Either<Failure, Paginated<NawrisGeographyChange>>> call({
    required String status,
    required int page,
    int? perPage,
  }) => _repository.geographyChanges(status: status, page: page, perPage: perPage);
}

/// Approves a pending change. [name] only matters for a new area: the name of the region to create.
class ApproveNawrisGeographyChange {
  const ApproveNawrisGeographyChange(this._repository);

  final CarrierRepository _repository;

  Future<Either<Failure, NawrisGeographyChange>> call(int id, {String? name}) {
    final trimmed = name?.trim() ?? '';

    return _repository.approveGeographyChange(id, name: trimmed.isEmpty ? null : trimmed);
  }
}

/// Rejects a pending change.
class RejectNawrisGeographyChange {
  const RejectNawrisGeographyChange(this._repository);

  final CarrierRepository _repository;

  Future<Either<Failure, NawrisGeographyChange>> call(int id) =>
      _repository.rejectGeographyChange(id);
}

/// Rejects every pending new-area suggestion of one city. Answers how many it rejected.
class RejectNawrisNewAreas {
  const RejectNawrisNewAreas(this._repository);

  final CarrierRepository _repository;

  Future<Either<Failure, int>> call(int cityId) => _repository.rejectNewAreas(cityId);
}

/// The orders not yet sent that use the city or region a change is about.
class GetNawrisGeographyChangeOrders {
  const GetNawrisGeographyChangeOrders(this._repository);

  final CarrierRepository _repository;

  Future<Either<Failure, Paginated<Order>>> call(int id, {required int page}) =>
      _repository.geographyChangeOrders(id, page: page);
}
