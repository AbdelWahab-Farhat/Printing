import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/features/reports/models/discounted_order.dart';
import 'package:dayaa/features/reports/usecases/get_discounted_orders.dart';

/// «الطلبيات المخصومة» — the orders behind the profit report's discount line, for the period
/// the report was showing when it was opened.
///
/// The period is fixed for the life of the screen: it is the report's, and changing it here
/// would show discounts that no longer add up to the line the reader tapped. There is no search;
/// the [search] term [PagedCubit] offers is ignored.
class DiscountedOrdersCubit extends PagedCubit<DiscountedOrder> {
  DiscountedOrdersCubit({
    required GetDiscountedOrders getOrders,
    required this.from,
    required this.to,
  }) : _getOrders = getOrders;

  final GetDiscountedOrders _getOrders;

  final String from;
  final String to;

  @override
  Object identityOf(DiscountedOrder item) => item.id;

  @override
  Future<Either<Failure, Paginated<DiscountedOrder>>> fetchPage({
    String? search,
    required int page,
  }) => _getOrders(from: from, to: to, page: page);
}

typedef DiscountedOrdersState = PagedState<DiscountedOrder>;
