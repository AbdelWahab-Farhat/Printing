import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/api_endpoints.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/network/safe_request.dart';
import 'package:dayaa/features/order_bundles/models/new_order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';
import 'package:dio/dio.dart';

/// Fulfils [OrderBundleRepository] over HTTP.
class OrderBundleRepositoryImpl implements OrderBundleRepository {
  const OrderBundleRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Either<Failure, Paginated<OrderBundle>>> getBundles({
    String? search,
    int? customerId,
    bool? hasOpenOrders,
    String? state,
    int page = 1,
  }) {
    return safePaginatedRequest<OrderBundle>(
      () => _dio.get(
        OrderBundleEndpoints.index,
        queryParameters: <String, dynamic>{
          'page': page,
          // Omitted rather than sent as null: a null in a query string becomes the literal
          // "null" and the API would filter on it.
          if (search != null && search.isNotEmpty) 'search': search,
          'customer_id': ?customerId,
          if (hasOpenOrders != null) 'has_open_orders': hasOpenOrders ? 1 : 0,
          'state': ?state,
        },
      ),
      parseItem: OrderBundle.fromJson,
    );
  }

  @override
  Future<Either<Failure, OrderBundle>> getBundle(int id) {
    return _bundle(() => _dio.get(OrderBundleEndpoints.show(id)));
  }

  @override
  Future<Either<Failure, OrderBundle>> create(NewOrderBundle bundle) {
    return _bundle(() => _dio.post(OrderBundleEndpoints.index, data: bundle.toJson()));
  }

  @override
  Future<Either<Failure, OrderBundle>> addOrders(int bundleId, NewOrderBundle bundle) {
    return _bundle(
      () => _dio.post(
        OrderBundleEndpoints.orders(bundleId),
        // The customer is the bundle's own, the token belongs to creating one, and the bundle
        // note is edited through [updateNotes]: they are stripped here whatever the caller set.
        data: bundle.copyWith(customerId: null, clientToken: null, notes: null).toJson(),
      ),
    );
  }

  @override
  Future<Either<Failure, OrderBundle>> attach(
    int bundleId,
    List<int> orderIds, {
    bool confirmBundleResend = false,
  }) {
    return _bundle(
      () => _dio.post(
        OrderBundleEndpoints.attach(bundleId),
        data: <String, dynamic>{
          'order_ids': orderIds,
          if (confirmBundleResend) 'confirm_bundle_resend': true,
        },
      ),
    );
  }

  @override
  Future<Either<Failure, OrderBundle>> detach(int bundleId, int orderId) {
    return _bundle(() => _dio.delete(OrderBundleEndpoints.detach(bundleId, orderId)));
  }

  @override
  Future<Either<Failure, OrderBundle>> updateNotes(int bundleId, String? notes) {
    return _bundle(
      () =>
          _dio.patch(OrderBundleEndpoints.show(bundleId), data: <String, dynamic>{'notes': notes}),
    );
  }

  @override
  Future<Either<Failure, String>> delete(int bundleId) {
    return safeCommand(() => _dio.delete(OrderBundleEndpoints.show(bundleId)));
  }

  Future<Either<Failure, OrderBundle>> _bundle(Future<Response<dynamic>> Function() send) {
    return safeRequest<OrderBundle>(
      send,
      parse: (data) => OrderBundle.fromJson(data as Map<String, dynamic>),
    );
  }
}
