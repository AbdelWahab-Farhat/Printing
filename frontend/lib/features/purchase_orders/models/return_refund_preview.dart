import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';

/// What the two computed refund modes would pay, worked out with the server's rounding.
///
/// **Per line, then summed** — `round2(qty × unit_price)` and `round2(qty × (unit_price +
/// unit_cost_share))` — never rounded once over the total, or the preview and the server would
/// disagree by a cent on a long order. Done on scaled integers, not doubles: a quantity at three
/// decimals times a share at eight is exactly the case where a float drifts. Units the vendor sent
/// beyond the bill go back first and bring nothing, in both modes. The server's figure
/// stays authoritative; this only keeps the person from being surprised by it.
class ReturnRefundPreview {
  const ReturnRefundPreview._({
    required this.itemPrice,
    required this.withCostShare,
    required this.costShare,
    required this.itemPriceCapped,
    required this.withCostShareCapped,
    required this.unbilled,
  });

  /// Both modes are capped at what the vendor's bill can still hand back.
  final String itemPrice;
  final String withCostShare;

  /// What the share of the bill's costs adds, after the cap. `0.00`: there is nothing to offer.
  final String costShare;

  /// Whether the cap lowered that figure, so the screen can say so under it.
  final bool itemPriceCapped;
  final bool withCostShareCapped;

  /// What these units would have cost had the vendor billed them. `0.00`: all of them were.
  final String unbilled;

  /// [lines] pairs each returnable line with the quantity as typed (any digits, `,` or `.`).
  /// [unbilledValue] is the most that may be free over the whole order.
  factory ReturnRefundPreview.of({
    required List<({ReturnableLine line, String quantity})> lines,
    required String refundCap,
    String unbilledValue = '0.00',
  }) {
    var itemCents = BigInt.zero;
    var shareCents = BigInt.zero;
    var freeCents = BigInt.zero;

    for (final (:line, :quantity) in lines) {
      final qty = _scaled(quantity, 3);
      if (qty <= BigInt.zero) continue;

      final price = _scaled(line.unitPrice, 8);
      final share = _scaled(line.unitCostShare, 8);
      final surplus = _scaled(line.unbilledQuantity, 3);

      itemCents += _roundToCents(qty * price);
      shareCents += _roundToCents(qty * (price + share));
      freeCents += _roundToCents((qty < surplus ? qty : surplus) * price);
    }

    final freeLeft = _scaled(unbilledValue, 2);
    if (freeCents > freeLeft) freeCents = freeLeft;
    itemCents -= freeCents;
    shareCents -= freeCents;

    final cap = _scaled(refundCap, 2);
    final cappedItem = itemCents > cap ? cap : itemCents;
    final cappedShare = shareCents > cap ? cap : shareCents;

    return ReturnRefundPreview._(
      itemPrice: _cents(cappedItem),
      withCostShare: _cents(cappedShare),
      costShare: _cents(cappedShare - cappedItem),
      itemPriceCapped: itemCents > cap,
      withCostShareCapped: shareCents > cap,
      unbilled: _cents(freeCents),
    );
  }

  /// The cash a return of [refund] leaves the vendor owing back: `max(0, refund - remaining)`.
  /// [remaining] is the order's figure before the return and may already be negative. Null when
  /// the order does not count, so no cash can be due on it.
  static String? cashDueAfter({required String? remaining, required String refund}) {
    if (remaining == null) return null;

    final trimmed = remaining.trim();
    final negative = trimmed.startsWith('-');
    final owed = _scaled(negative ? trimmed.substring(1) : trimmed, 2);
    final due = _scaled(refund, 2) - (negative ? -owed : owed);

    return _cents(due > BigInt.zero ? due : BigInt.zero);
  }

  /// The rest of [refund]: what only lowers the debt, `min(refund, max(0, remaining))`. Null when
  /// the order does not count.
  static String? offDebtOf({required String? remaining, required String refund}) {
    if (remaining == null) return null;

    final owed = remaining.trim().startsWith('-') ? BigInt.zero : _scaled(remaining, 2);
    final amount = _scaled(refund, 2);

    return _cents(amount < owed ? amount : owed);
  }

  /// The quantities added up, exactly. Only worth saying when they share a unit.
  static String totalQuantity(Iterable<String> quantities) {
    final total = quantities.fold(BigInt.zero, (sum, quantity) => sum + _scaled(quantity, 3));
    final text = total.toString().padLeft(4, '0');

    return trimDecimals('${text.substring(0, text.length - 3)}.${text.substring(text.length - 3)}');
  }

  /// `qty (3 dp) × price (8 dp)` is at 11 decimals; two are kept, half up.
  static BigInt _roundToCents(BigInt value) {
    final unit = BigInt.from(10).pow(9);

    return (value + unit ~/ BigInt.two) ~/ unit;
  }

  static String _cents(BigInt cents) {
    final text = cents.toString().padLeft(3, '0');

    return '${text.substring(0, text.length - 2)}.${text.substring(text.length - 2)}';
  }

  /// [input] as an integer at [scale] decimals; extra decimals are cut and junk reads as zero.
  static BigInt _scaled(String input, int scale) {
    final clean = Validators.toWesternDigits(input.trim()).replaceAll(',', '.');
    if (!RegExp(r'^\d*\.?\d*$').hasMatch(clean) || clean.isEmpty || clean == '.') {
      return BigInt.zero;
    }

    final parts = clean.split('.');
    final whole = parts.first.isEmpty ? '0' : parts.first;
    final fraction = parts.length > 1 ? parts[1] : '';
    final padded = fraction.padRight(scale, '0').substring(0, scale);

    return BigInt.parse('$whole$padded');
  }
}
