import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/features/order_bundles/models/bundle_filter.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/usecases/order_bundles.dart';

/// The bundles list: a search box, one filter by readiness, and pages.
///
/// The debounce, the stale-reply guard and the rule that a failed later page keeps what is on
/// screen all come from [PagedCubit]. What is left is which question is asked: the search term,
/// the customer this list is narrowed to (if any), and which [BundleFilter] is on.
class OrderBundlesCubit extends PagedCubit<OrderBundle> {
  OrderBundlesCubit({required GetOrderBundles getBundles, this.customerId})
    : _getBundles = getBundles;

  final GetOrderBundles _getBundles;

  /// Narrows the list to one customer's bundles. Null lists everyone's.
  final int? customerId;

  /// Which bundles are listed. Open ones first: a bundle whose orders are all done is history,
  /// and the list is a work queue first.
  BundleFilter get filter => _filter;
  BundleFilter _filter = BundleFilter.open;

  @override
  Object identityOf(OrderBundle item) => item.id;

  @override
  Future<Either<Failure, Paginated<OrderBundle>>> fetchPage({String? search, required int page}) {
    return _getBundles(search: search, customerId: customerId, state: _filter.wire, page: page);
  }

  /// Asks again from page one under [filter], keeping the search term.
  Future<void> showFilter(BundleFilter filter) async {
    if (filter == _filter) return;

    _filter = filter;
    await refresh();
  }

  /// Back from the page of bundle [id], which hands over what it was showing: the row takes the
  /// new reading, or leaves when [bundle] is null (deleted) or no longer [belongs]. No request,
  /// so the list keeps its place.
  void takeBack(int id, OrderBundle? bundle) {
    if (bundle == null) {
      removeById(id);
    } else {
      replace(bundle);
    }
  }

  /// The server's own rule for its `state` parameter, on the state it already worked out.
  ///
  /// A state this build does not know, or none from an older server, is no reason to hide a row.
  @override
  bool belongs(OrderBundle item) => switch (item.readiness?.state) {
    null || BundleState.unknown => true,
    BundleState.notReady || BundleState.partiallyReady => _filter != BundleFilter.ready,
    BundleState.ready => _filter != BundleFilter.notReady,
    BundleState.empty ||
    BundleState.allCancelled ||
    BundleState.delivered => _filter == BundleFilter.all,
  };
}

/// The state this screen switches on — `PagedState<OrderBundle>` under a name that reads as a
/// bundles screen.
typedef OrderBundlesState = PagedState<OrderBundle>;
typedef OrderBundlesInitial = PagedInitial<OrderBundle>;
typedef OrderBundlesLoading = PagedLoading<OrderBundle>;
typedef OrderBundlesLoaded = PagedLoaded<OrderBundle>;
typedef OrderBundlesFailure = PagedFailure<OrderBundle>;
