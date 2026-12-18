import 'package:dayaa/features/order_bundles/models/bundle_sync.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:flutter/foundation.dart';

/// What `PUT /orders/{id}` answered: the order as it now stands, and what the edit did to the
/// rest of its bundle ([bundleSync] is null when the order is in none or nothing followed).
@immutable
class EditedOrder {
  const EditedOrder({required this.order, this.bundleSync});

  final Order order;
  final BundleSync? bundleSync;
}
