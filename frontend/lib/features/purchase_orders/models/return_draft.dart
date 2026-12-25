import 'package:dayaa/features/purchase_orders/repositories/purchase_order_repository.dart'
    show ReturnCashRefund;

/// One return as the «إرجاع للمورد» page puts it together, ready to post.
///
/// [quantities] is keyed by the order line's id and holds only lines somebody typed into, in
/// western digits. [amount] is set for the `custom` mode alone. [clientToken] is made once when
/// the page opens, so a double tap on the confirm button is one return on the server.
/// [cashRefund] is set when the vendor's cash comes back now («الآن»), and null for «لاحقاً».
/// [lossBorneBy] is `fund` or `company`, and null when none of the fund's goods go back.
class ReturnDraft {
  const ReturnDraft({
    required this.warehouseId,
    required this.quantities,
    required this.refundMode,
    required this.reason,
    required this.clientToken,
    this.amount,
    this.cashRefund,
    this.lossBorneBy,
  });

  final int warehouseId;
  final Map<int, String> quantities;

  /// `item_price`, `with_cost_share` or `custom`.
  final String refundMode;
  final String? amount;
  final String reason;
  final String clientToken;
  final ReturnCashRefund? cashRefund;
  final String? lossBorneBy;
}
