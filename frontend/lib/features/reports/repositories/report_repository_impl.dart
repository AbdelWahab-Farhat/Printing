import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/api_endpoints.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/network/safe_request.dart';
import 'package:dayaa/features/reports/models/discounted_order.dart';
import 'package:dayaa/features/reports/models/profit_and_loss_summary.dart';
import 'package:dayaa/features/reports/models/sales_statistics.dart';
import 'package:dayaa/features/reports/repositories/report_repository.dart';
import 'package:dio/dio.dart';

/// Fulfils [ReportRepository] over HTTP.
class ReportRepositoryImpl implements ReportRepository {
  const ReportRepositoryImpl(this._dio);

  final Dio _dio;

  /// [safeRequest] rather than [safePaginatedRequest]: the endpoint answers one object and sends
  /// no `meta`, so asking for page numbers would report «الرد لا يحتوي على بيانات الصفحات» for a
  /// response that is perfectly correct.
  ///
  /// The two days go on the wire exactly as the picker produced them — plain `YYYY-MM-DD`, no
  /// time and no offset. **Where a day begins is the server's business**, and sending anything
  /// with a time on it would have the window silently start at midnight anyway, with the echo
  /// saying nothing about what was dropped.
  @override
  Future<Either<Failure, ProfitAndLossSummary>> profitAndLoss({
    required String from,
    required String to,
  }) {
    return safeRequest<ProfitAndLossSummary>(
      () => _dio.get(
        ReportEndpoints.profitAndLoss,
        queryParameters: <String, dynamic>{'from': from, 'to': to},
      ),
      parse: (data) => ProfitAndLossSummary.fromJson(data as Map<String, dynamic>),
    );
  }

  /// A list, so [safePaginatedRequest]: this endpoint does send `meta`.
  @override
  Future<Either<Failure, Paginated<DiscountedOrder>>> discountedOrders({
    required String from,
    required String to,
    required int page,
  }) {
    return safePaginatedRequest<DiscountedOrder>(
      () => _dio.get(
        ReportEndpoints.discountedOrders,
        queryParameters: <String, dynamic>{'from': from, 'to': to, 'page': page},
      ),
      parseItem: DiscountedOrder.fromJson,
    );
  }

  /// The same call shape as [profitAndLoss] against a different path, for the same reasons — one
  /// object, no `meta`, and the two days on the wire exactly as the picker or the preset produced
  /// them.
  @override
  Future<Either<Failure, SalesStatistics>> salesStatistics({
    required String from,
    required String to,
  }) {
    return safeRequest<SalesStatistics>(
      () => _dio.get(
        ReportEndpoints.salesStatistics,
        queryParameters: <String, dynamic>{'from': from, 'to': to},
      ),
      parse: (data) => SalesStatistics.fromJson(data as Map<String, dynamic>),
    );
  }
}
