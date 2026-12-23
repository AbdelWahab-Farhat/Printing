import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/order_bundles/models/new_order_bundle.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/repositories/order_bundle_repository.dart';

/// One page of bundles.
class GetOrderBundles {
  const GetOrderBundles(this._repository);

  final OrderBundleRepository _repository;

  Future<Either<Failure, Paginated<OrderBundle>>> call({
    String? search,
    int? customerId,
    bool? hasOpenOrders,
    String? state,
    int page = 1,
  }) => _repository.getBundles(
    search: search,
    customerId: customerId,
    hasOpenOrders: hasOpenOrders,
    state: state,
    page: page,
  );
}

/// One bundle with its orders.
class GetOrderBundle {
  const GetOrderBundle(this._repository);

  final OrderBundleRepository _repository;

  Future<Either<Failure, OrderBundle>> call(int id) => _repository.getBundle(id);
}

/// Creates a bundle with its orders.
class CreateOrderBundle {
  const CreateOrderBundle(this._repository);

  final OrderBundleRepository _repository;

  Future<Either<Failure, OrderBundle>> call(NewOrderBundle bundle) => _repository.create(bundle);
}

/// Takes new orders into an existing bundle.
class AddOrdersToBundle {
  const AddOrdersToBundle(this._repository);

  final OrderBundleRepository _repository;

  Future<Either<Failure, OrderBundle>> call(int bundleId, NewOrderBundle bundle) =>
      _repository.addOrders(bundleId, bundle);
}

/// Moves existing orders into a bundle.
class AttachOrdersToBundle {
  const AttachOrdersToBundle(this._repository);

  final OrderBundleRepository _repository;

  Future<Either<Failure, OrderBundle>> call(
    int bundleId,
    List<int> orderIds, {
    bool confirmBundleResend = false,
  }) => _repository.attach(bundleId, orderIds, confirmBundleResend: confirmBundleResend);
}

/// Takes one order out of its bundle.
class DetachOrderFromBundle {
  const DetachOrderFromBundle(this._repository);

  final OrderBundleRepository _repository;

  Future<Either<Failure, OrderBundle>> call(int bundleId, int orderId) =>
      _repository.detach(bundleId, orderId);
}

/// Edits the bundle's note.
class UpdateOrderBundleNotes {
  const UpdateOrderBundleNotes(this._repository);

  final OrderBundleRepository _repository;

  Future<Either<Failure, OrderBundle>> call(int bundleId, String? notes) =>
      _repository.updateNotes(bundleId, notes);
}

/// Deletes an empty bundle.
class DeleteOrderBundle {
  const DeleteOrderBundle(this._repository);

  final OrderBundleRepository _repository;

  Future<Either<Failure, String>> call(int bundleId) => _repository.delete(bundleId);
}
