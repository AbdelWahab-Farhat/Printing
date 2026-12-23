import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/features/order_bundles/models/bundle_hand_back.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/presentation/viewmodel/bundle_tag_sync.dart';
import 'package:flutter/widgets.dart';

/// Opens the bundle [order] is in and gives [list] back what its page was holding, so the tags on
/// screen follow and the list keeps its place.
///
/// When the page was left before it knew the outcome of its last move, what it held is no answer:
/// the list reads itself again instead.
Future<void> openBundleOf(BuildContext context, Order order, BundleTagSync list) async {
  final bundleId = order.bundle!.id;
  final back = await context.pushForResult<BundleHandBack>(Routes.orderBundle(bundleId));

  if (back == null || list.isClosed) return;

  if (back.stale) {
    await list.refresh();
  } else {
    list.takeBackBundle(bundleId, back.bundle);
  }
}
