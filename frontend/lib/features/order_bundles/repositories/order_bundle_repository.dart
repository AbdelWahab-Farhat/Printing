// dartz exports an `Order` of its own; nothing here needs it.
import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/order_bundles/models/new_order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';

/// What the app can ask of the server about bundles.
abstract interface class OrderBundleRepository {
  Future<Either<Failure, Paginated<OrderBundle>>> getBundles({
    String? search,
    int? customerId,
    bool? hasOpenOrders,
    int page = 1,
  });

  /// One bundle with its customer and its orders.
  Future<Either<Failure, OrderBundle>> getBundle(int id);

  /// Creates a bundle together with its orders.
  Future<Either<Failure, OrderBundle>> create(NewOrderBundle bundle);

  /// Takes more orders into a bundle that exists. Customer and token are not sent.
  Future<Either<Failure, OrderBundle>> addOrders(int bundleId, NewOrderBundle bundle);

  /// Moves orders that already exist into the bundle.
  Future<Either<Failure, OrderBundle>> attach(int bundleId, List<int> orderIds);

  Future<Either<Failure, OrderBundle>> detach(int bundleId, int orderId);

  /// Replaces the bundle's note; null clears it.
  Future<Either<Failure, OrderBundle>> updateNotes(int bundleId, String? notes);

  /// Deletes an empty bundle. Answers with the server's message.
  Future<Either<Failure, String>> delete(int bundleId);
}
