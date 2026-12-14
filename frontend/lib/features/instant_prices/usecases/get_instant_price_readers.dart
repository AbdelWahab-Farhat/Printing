import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/repositories/instant_price_repository.dart';

/// Who has read a product's latest instant-sale price change.
class GetInstantPriceReaders {
  const GetInstantPriceReaders(this._repository);

  final InstantPriceRepository _repository;

  Future<Either<Failure, InstantPriceReadership>> call(int productId) =>
      _repository.readers(productId);
}
