import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:dayaa/features/instant_prices/repositories/instant_price_repository.dart';

/// «تم الاطلاع على السعر الجديد».
class AcknowledgeInstantPrices {
  const AcknowledgeInstantPrices(this._repository);

  final InstantPriceRepository _repository;

  Future<Either<Failure, InstantPriceAcknowledgement>> call(InstantPriceProduct product) =>
      _repository.acknowledge(productId: product.id, revisionId: product.revisionId);
}
