import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/models/order_status.dart';
import 'package:dayaa/features/orders/presentation/widgets/send_together.dart';

/// Which orders of a bundle go into one Nawris parcel, and why each of the others does not.
///
/// **A courtesy, not the rule.** The server refuses a group that does not share a door and names
/// the order that does not fit; this only tells the clerk beforehand, from what the page already
/// holds, so the button is not offered for a parcel that cannot be made.
class ShipTogetherPlan {
  const ShipTogetherPlan({required this.ready, required this.leftOut});

  /// The orders that go, the first of them being the one the rest were compared against.
  final List<Order> ready;

  /// Open orders that stay behind, by id, each with the sentence that says why.
  final Map<int, String> leftOut;

  /// A shared parcel of one is what the order's own «إرسال للنورس» is for, and the server
  /// refuses it.
  bool get canShip => ready.length >= 2;
}

const _notReadyYet = 'لم تجهز بعد';

/// The statuses before «جاهزة»: the bags are not made yet.
const Set<OrderStatus> _beforeReady = {
  OrderStatus.requested,
  OrderStatus.requestRejected,
  OrderStatus.taken,
  OrderStatus.shortage,
  OrderStatus.awaitingDeposit,
  OrderStatus.depositPaid,
  OrderStatus.noDeposit,
  OrderStatus.designing,
  OrderStatus.preparing,
  OrderStatus.readyToPrint,
  OrderStatus.printing,
  OrderStatus.manufacturing,
};

/// Works out the plan for [orders].
///
/// Only an order at «جاهزة» or «إعادة إرسال» is a candidate. The group that goes is the largest
/// set of candidates that share a door: every candidate that passes [whyNotSendTogether] alone is
/// tried as the reference, and the one with the most matches wins (the earliest in list order on a
/// tie), so one odd order at the top of the list cannot sink the rest. An order before «جاهزة»
/// is left out as not ready yet; any other open order is left out under its own status label. A
/// finished or cancelled order has nothing left to say about the parcel, so it is not listed.
ShipTogetherPlan shipTogetherPlan(List<Order> orders) {
  final open = orders.where((o) => !o.isClosed && o.status != OrderStatus.cancelled);
  final candidates = open
      .where((o) => o.status == OrderStatus.ready || o.status == OrderStatus.resend)
      .toList(growable: false);

  Order? reference;
  var best = <Order>[];
  for (final possible in candidates) {
    if (whyNotSendTogether(possible) != null) continue;

    final group = candidates
        .where((o) => whyNotSendTogether(o, first: possible) == null)
        .toList(growable: false);
    if (group.length > best.length) {
      best = group;
      reference = possible;
    }
  }

  final leftOut = <int, String>{};
  for (final order in open) {
    if (best.contains(order)) continue;

    if (candidates.contains(order)) {
      leftOut[order.id] = whyNotSendTogether(order, first: reference) ?? 'لا يصلح للطرد المشترك';
    } else if (_beforeReady.contains(order.status)) {
      leftOut[order.id] = _notReadyYet;
    } else {
      leftOut[order.id] = order.statusLabel;
    }
  }

  return ShipTogetherPlan(ready: best, leftOut: leftOut);
}

/// One short line saying why the button is off, or why some orders stay behind.
class ShipBlock {
  const ShipBlock(this.message, [this.codes = const []]);

  final String message;

  /// The order numbers the line stands for; empty when it already names its one order, or when
  /// it is about no order in particular.
  final List<String> codes;
}

/// Says [plan]'s left-out orders briefly: orders held back for the same reason share one line, in
/// the order the bundle lists them, and a reason holding one order names it.
///
/// **A button that is off always has a line.** With nobody left behind and still nothing to send,
/// the reason is about the group itself: it holds one order to send, or none.
List<ShipBlock> shipBlocks(ShipTogetherPlan plan, List<Order> orders) {
  final byReason = <String, List<String>>{};
  for (final order in orders) {
    if (plan.leftOut[order.id] case final reason?) (byReason[reason] ??= []).add(order.code);
  }

  if (byReason.isEmpty && !plan.canShip) {
    return [
      ShipBlock(
        plan.ready.isEmpty
            ? 'لا توجد طلبيات قابلة للإرسال'
            : 'الإرسال معاً يحتاج طلبيتين على الأقل',
      ),
    ];
  }

  return [
    for (final MapEntry(key: reason, value: codes) in byReason.entries)
      if (codes.length == 1)
        ShipBlock('طلبية #${codes.single}: $reason')
      else if (reason == _notReadyYet)
        ShipBlock('بانتظار جاهزية ${ordersCount(codes.length)}', codes)
      else
        ShipBlock('$reason · ${ordersCount(codes.length)}', codes),
  ];
}
