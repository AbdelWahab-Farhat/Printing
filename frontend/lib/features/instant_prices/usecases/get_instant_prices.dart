import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/repositories/instant_price_repository.dart';

/// The home screen's instant-sale prices.
class GetInstantPrices {
  const GetInstantPrices(this._repository);

  final InstantPriceRepository _repository;

  Future<Either<Failure, InstantPriceBoard>> call({int? branchId}) =>
      _repository.board(branchId: branchId);

  /// The last prices this phone was given, for when the server cannot be reached.
  InstantPriceBoard? lastSaved() => _repository.lastSaved();
}
