import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/orders/models/order.dart';

/// Keeps the bundle tags of an orders list telling one story.
///
/// Every order of a bundle carries that bundle's figures, so a change to one order makes the tags
/// of the others stale. [PagedCubit.replace] knows only the row that came back; these know the
/// rest of its bundle too.
mixin BundleTagSync on PagedCubit<Order> {
  /// Back from an order's screen: the row takes the new reading, and every loaded row of the same
  /// bundle takes the figures it brought, whether or not the order itself stays on this list.
  ///
  /// **Reads the list again only when an answer is missing**: the order left a bundle whose new
  /// figures nobody sent, or its bundle gained or lost an order that may be on this list.
  Future<void> takeBack(Order updated) async {
    final before = _bundleOnScreen(updated.id);
    final after = updated.bundle;

    patchAll((row) {
      if (row.id == updated.id) return updated;

      return after != null && row.bundle?.id == after.id ? row.copyWith(bundle: after) : row;
    });

    if (before != null && (before.id != after?.id || before.ordersCount != after?.ordersCount)) {
      await refresh();
    }
  }

  /// Back from the bundle page: its orders replace their rows, and a row that is no longer among
  /// them loses its tag. Null means the bundle was deleted, which leaves its orders as they were.
  void takeBackBundle(int bundleId, OrderBundle? bundle) {
    final fresh = {for (final order in bundle?.orders ?? const <Order>[]) order.id: order};

    patchAll(
      (row) => fresh[row.id] ?? (row.bundle?.id == bundleId ? row.copyWith(bundle: null) : row),
    );
  }

  OrderBundleRef? _bundleOnScreen(int orderId) {
    final current = state;
    if (current is! PagedLoaded<Order>) return null;

    for (final row in current.page.items) {
      if (row.id == orderId) return row.bundle;
    }

    return null;
  }
}
