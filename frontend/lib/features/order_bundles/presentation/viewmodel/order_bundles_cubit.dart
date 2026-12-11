import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';

/// The bundles list: a search box, an «open only» switch, and pages.
///
/// The debounce, the stale-reply guard and the rule that a failed later page keeps what is on
/// screen all come from [PagedCubit]. What is left is which question is asked: the search term,
/// the customer this list is narrowed to (if any), and whether only bundles with orders still
/// open are listed.
class OrderBundlesCubit extends PagedCubit<OrderBundle> {
  OrderBundlesCubit({required GetOrderBundles getBundles, this.customerId})
    : _getBundles = getBundles;

  final GetOrderBundles _getBundles;

  /// Narrows the list to one customer's bundles. Null lists everyone's.
  final int? customerId;

  /// Whether only bundles that still have an open order are listed. On by default: a bundle
  /// whose orders are all done is history, and the list is a work queue first.
  bool get openOnly => _openOnly;
  bool _openOnly = true;

  @override
  Object identityOf(OrderBundle item) => item.id;

  @override
  Future<Either<Failure, Paginated<OrderBundle>>> fetchPage({String? search, required int page}) {
    return _getBundles(
      search: search,
      customerId: customerId,
      // Off means "all", which the endpoint reads as the parameter being absent.
      hasOpenOrders: _openOnly ? true : null,
      page: page,
    );
  }

  /// Flips the switch and asks again from page one, keeping the search term.
  Future<void> toggleOpenOnly() {
    _openOnly = !_openOnly;

    return refresh();
  }
}

/// The state this screen switches on — `PagedState<OrderBundle>` under a name that reads as a
/// bundles screen.
typedef OrderBundlesState = PagedState<OrderBundle>;
typedef OrderBundlesInitial = PagedInitial<OrderBundle>;
typedef OrderBundlesLoading = PagedLoading<OrderBundle>;
typedef OrderBundlesLoaded = PagedLoaded<OrderBundle>;
typedef OrderBundlesFailure = PagedFailure<OrderBundle>;
