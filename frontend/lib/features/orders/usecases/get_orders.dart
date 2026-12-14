// dartz exports an `Order` of its own (its ordering typeclass, which this app never
// uses). Hidden rather than prefixed, so the model keeps the name the domain calls it.
import 'package:dartz/dartz.dart' hide Order;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/orders_sort.dart';
import 'package:dayaa/features/orders/repositories/order_repository.dart';

/// One page of the orders list.
class GetOrders {
  const GetOrders(this._repository);

  final OrderRepository _repository;

  Future<Either<Failure, Paginated<Order>>> call({
    String? search,
    List<String> statuses = const <String>[],
    List<String> paymentStatuses = const <String>[],
    bool? isUrgent,
    bool? isCompensation,
    bool? readyMessageSent,
    bool? returnMessageSent,
    OrdersSort sort = OrdersSort.fallback,
    int? customerId,
    String? from,
    String? to,
    int page = 1,
    int perPage = 20,
    String? orderType,
    bool? isLate,
    bool? hasShortage,
  }) {
    return _repository.orders(
      search: search,
      statuses: statuses,
      paymentStatuses: paymentStatuses,
      isUrgent: isUrgent,
      isCompensation: isCompensation,
      readyMessageSent: readyMessageSent,
      returnMessageSent: returnMessageSent,
      sort: sort,
      customerId: customerId,
      from: from,
      to: to,
      page: page,
      perPage: perPage,
      orderType: orderType,
      isLate: isLate,
      hasShortage: hasShortage,
    );
  }
}
