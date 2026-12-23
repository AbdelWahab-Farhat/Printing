import 'package:dayaa/features/customers/models/customer.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_bundle.freezed.dart';
part 'order_bundle.g.dart';

/// A bundle: several orders for one customer that travel together («مجموعة طلبيات»).
///
/// **Its numbers are the sum of its orders, computed by the server.** The totals arrive as
/// strings for the same reason every money field does, and [statusCounts] is a map keyed by the
/// status wire value — `{}` for an empty bundle, never absent.
///
/// [customer] and [orders] are present only when the endpoint loaded them: the list sends the
/// customer but not the orders, the detail sends both.
@freezed
abstract class OrderBundle with _$OrderBundle {
  const factory OrderBundle({
    required int id,

    /// `G12` — the bundle's number, said out loud like an order's.
    required String code,
    @JsonKey(name: 'customer_id') required int customerId,
    Customer? customer,
    String? notes,
    @JsonKey(name: 'created_at') DateTime? createdAt,
    @JsonKey(name: 'orders_count') required int ordersCount,
    @JsonKey(name: 'status_counts') @Default(<String, int>{}) Map<String, int> statusCounts,
    required OrderBundleTotals totals,

    /// Null only from a server older than this field.
    BundleReadiness? readiness,
    @Default(<Order>[]) List<Order> orders,
  }) = _OrderBundle;

  factory OrderBundle.fromJson(Map<String, dynamic> json) => _$OrderBundleFromJson(json);
}

/// The money across a bundle's orders, as decimal strings.
@freezed
abstract class OrderBundleTotals with _$OrderBundleTotals {
  const factory OrderBundleTotals({
    @JsonKey(name: 'grand_total') required String grandTotal,
    @JsonKey(name: 'paid_amount') required String paidAmount,
    @JsonKey(name: 'remaining_amount') required String remainingAmount,
  }) = _OrderBundleTotals;

  factory OrderBundleTotals.fromJson(Map<String, dynamic> json) =>
      _$OrderBundleTotalsFromJson(json);
}

/// What an order says about the bundle it sits in — enough for a chip, not the bundle.
@freezed
abstract class OrderBundleRef with _$OrderBundleRef {
  const factory OrderBundleRef({
    required int id,
    required String code,
    @JsonKey(name: 'orders_count') required int ordersCount,

    /// Null only from a server older than this field.
    BundleReadiness? readiness,
  }) = _OrderBundleRef;

  factory OrderBundleRef.fromJson(Map<String, dynamic> json) => _$OrderBundleRefFromJson(json);
}
