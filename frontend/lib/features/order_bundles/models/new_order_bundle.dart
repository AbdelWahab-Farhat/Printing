import 'package:dayaa/features/orders/models/additional_cost_reason.dart';
import 'package:dayaa/features/orders/models/new_order.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'new_order_bundle.freezed.dart';
part 'new_order_bundle.g.dart';

/// Several orders about to be taken together: what they share, and one [BundledOrder] each.
///
/// The destination, the recipient and the delivery payer are said once here and apply to every
/// order, which is the point of a bundle. [customerId] and [clientToken] belong to creating a
/// bundle and are left null when orders are added to one that exists.
///
/// **`fromJson` is generated and never called**, for the reason given on [NewOrder].
@freezed
abstract class NewOrderBundle with _$NewOrderBundle {
  const factory NewOrderBundle({
    @JsonKey(name: 'customer_id', includeIfNull: false) int? customerId,
    @JsonKey(name: 'city_id', includeIfNull: false) int? cityId,
    @JsonKey(name: 'region_id', includeIfNull: false) int? regionId,
    @JsonKey(name: 'customer_shop_id', includeIfNull: false) int? customerShopId,
    @JsonKey(name: 'recipient_name', includeIfNull: false) String? recipientName,
    @JsonKey(name: 'recipient_phone', includeIfNull: false) String? recipientPhone,
    @JsonKey(name: 'address_details', includeIfNull: false) String? addressDetails,
    @JsonKey(name: 'delivery_paid_by', includeIfNull: false) String? deliveryPaidBy,

    /// The bundle's own note. Not accepted when adding to an existing bundle.
    @JsonKey(includeIfNull: false) String? notes,
    @JsonKey(name: 'client_token', includeIfNull: false) String? clientToken,
    @Default(<BundledOrder>[]) List<BundledOrder> orders,
  }) = _NewOrderBundle;

  factory NewOrderBundle.fromJson(Map<String, dynamic> json) => _$NewOrderBundleFromJson(json);
}

/// One order inside a [NewOrderBundle]: the per-order fields of [NewOrder], and nothing shared.
///
/// **No compensation fields and no tracking number, on purpose.** The server refuses the
/// compensation keys in a bundle even when false, so a model that could carry them could send
/// them. Every nullable key is omitted when absent, the rule [NewOrder] follows.
@freezed
abstract class BundledOrder with _$BundledOrder {
  const factory BundledOrder({
    @JsonKey(name: 'design_source') required String designSource,
    required List<NewOrderItem> items,
    @JsonKey(name: 'design_fee', includeIfNull: false) String? designFee,
    @JsonKey(name: 'design_ids', includeIfNull: false) List<int>? designIds,
    @JsonKey(name: 'design_colors', includeIfNull: false) List<Map<String, dynamic>>? designColors,
    @JsonKey(includeIfNull: false) String? discount,
    @JsonKey(name: 'additional_cost', includeIfNull: false) String? additionalCost,
    @JsonKey(name: 'additional_cost_reason', includeIfNull: false)
    AdditionalCostReason? additionalCostReason,
    @JsonKey(name: 'additional_cost_note', includeIfNull: false) String? additionalCostNote,
    @JsonKey(name: 'vendor_id', includeIfNull: false) int? vendorId,
    @JsonKey(includeIfNull: false) String? notes,
    @JsonKey(name: 'is_urgent', includeIfNull: false) bool? isUrgent,
  }) = _BundledOrder;

  factory BundledOrder.fromJson(Map<String, dynamic> json) => _$BundledOrderFromJson(json);
}
