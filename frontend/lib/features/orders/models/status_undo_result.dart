import 'package:dayaa/features/orders/models/order.dart';

/// What «تراجع إلى «X»» answered: the order as it now stands, and the server's sentence about it.
///
/// **The sentence is the server's because only the server knows all of it.** Undoing «جاري
/// التوصيل» also deletes the order's Nawris parcel, and that half can be refused by the carrier
/// after the order has already moved back. The app cannot compose «تعذّر حذف شحنة النورس …» —
/// it never saw the carrier's answer — so it shows what it was sent.
class StatusUndoResult {
  const StatusUndoResult({
    required this.order,
    required this.message,
    this.parcelLeftAtCarrier = false,
  });

  /// [meta] is the envelope's; `parcel_left_at_carrier` is absent on every undo but «جاري
  /// التوصيل», which reads as `false`.
  factory StatusUndoResult.fromEnvelope(
    Map<String, dynamic> data,
    String? message,
    Map<String, dynamic> meta,
  ) {
    final order = Order.fromJson(data);

    return StatusUndoResult(
      order: order,
      message: message ?? 'رجعت الطلبية إلى «${order.statusLabel}»',
      parcelLeftAtCarrier: meta['parcel_left_at_carrier'] == true,
    );
  }

  final Order order;

  final String message;

  /// The undo went through but the Nawris parcel is still with them — said as a warning, not a
  /// success, because a later update of theirs can move the order forward again.
  final bool parcelLeftAtCarrier;
}
