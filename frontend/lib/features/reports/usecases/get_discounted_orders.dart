import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/reports/models/discounted_order.dart';
import 'package:dayaa/features/reports/repositories/report_repository.dart';

/// The orders behind the profit report's discount line, one page at a time.
///
/// Like [GetProfitAndLoss], it normalises nothing: both days come from the report's own pickers.
class GetDiscountedOrders {
  const GetDiscountedOrders(this._repository);

  final ReportRepository _repository;

  Future<Either<Failure, Paginated<DiscountedOrder>>> call({
    required String from,
    required String to,
    required int page,
  }) => _repository.discountedOrders(from: from, to: to, page: page);
}
