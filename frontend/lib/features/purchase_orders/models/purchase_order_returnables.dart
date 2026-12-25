import 'package:freezed_annotation/freezed_annotation.dart';

part 'purchase_order_returnables.freezed.dart';
part 'purchase_order_returnables.g.dart';

/// What an order may still hand back to the vendor, per warehouse — the server's
/// `GET /purchase-orders/{id}/returnables`. Quantities and prices stay strings, like everywhere.
@freezed
abstract class PurchaseOrderReturnables with _$PurchaseOrderReturnables {
  const factory PurchaseOrderReturnables({
    @Default('LYD') String currency,

    /// The most the vendor may still hand back in money across all standing returns.
    @JsonKey(name: 'refund_cap') @Default('0.00') String refundCap,

    /// What is still here beyond the vendor's bill, in money: a return brings nothing for it.
    @JsonKey(name: 'unbilled_value') @Default('0.00') String unbilledValue,

    /// What the order still owes the vendor before this return, negative while a cash refund is
    /// already due. Null on an order that does not count (from before the treasury, cancelled).
    String? remaining,
    @Default(<ReturnableWarehouse>[]) List<ReturnableWarehouse> warehouses,
  }) = _PurchaseOrderReturnables;

  factory PurchaseOrderReturnables.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderReturnablesFromJson(json);
}

/// A warehouse that holds returnable stock of this order, and the lines it can give back.
@freezed
abstract class ReturnableWarehouse with _$ReturnableWarehouse {
  const factory ReturnableWarehouse({
    required int id,
    required String name,
    @Default(<ReturnableLine>[]) List<ReturnableLine> lines,
  }) = _ReturnableWarehouse;

  factory ReturnableWarehouse.fromJson(Map<String, dynamic> json) =>
      _$ReturnableWarehouseFromJson(json);
}

/// One line that may go back: how many are left on this order's own layers there, at what price.
@freezed
abstract class ReturnableLine with _$ReturnableLine {
  const factory ReturnableLine({
    @JsonKey(name: 'purchase_order_item_id') required int purchaseOrderItemId,
    @JsonKey(name: 'stock_item_id') required int stockItemId,
    @JsonKey(name: 'returnable_quantity') required String returnableQuantity,

    /// How many of the line's units came beyond what was ordered and have not gone back. They are
    /// free only up to the order's [PurchaseOrderReturnables.unbilledValue].
    @JsonKey(name: 'unbilled_quantity') @Default('0.000') String unbilledQuantity,

    /// What the vendor billed per unit.
    @JsonKey(name: 'unit_price') required String unitPrice,

    /// The line's fair share of the bill's costs per unit, at eight decimals.
    @JsonKey(name: 'unit_cost_share') required String unitCostShare,

    /// An older investor deal's line: it cannot go back.
    @JsonKey(name: 'is_funded') @Default(false) bool isFunded,

    /// The investment fund's line: it can go back, and its refund goes to the fund's cash.
    @JsonKey(name: 'is_fund_line') @Default(false) bool isFundLine,
  }) = _ReturnableLine;

  factory ReturnableLine.fromJson(Map<String, dynamic> json) =>
      _$ReturnableLineFromJson(json);
}
