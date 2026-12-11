/// Which order card a product line goes into on the new-order screen — spec §7, "How lines are
/// placed". Pure functions, so the rule is tested without a widget.
///
/// A card holds lines of one bench only: **ours** (printed and plain goods) or **outside**
/// (an outsourcing vendor's work, ordered alone). The same split the server's `GuardOneBench`
/// enforces.
library;

import 'package:dayaa/features/products/models/product.dart';

/// Whose bench a line is made on.
enum Bench {
  /// Printed or plain goods — they share an order freely.
  ours,

  /// An outsourcing vendor's goods — they share an order with nothing of ours.
  outside,
}

/// The bench a product's line belongs to.
///
/// Agrees with `one_bench.dart` and `vendorRequirementFor`: only an outsourced category is
/// outside; a product that came without its category reads as ours, the server's own default.
Bench benchOf(Product product) =>
    product.productCategory?.productionMode.isOrderedAlone == true ? Bench.outside : Bench.ours;

/// Whether a card holding [card] may take a line of [line]; an empty card (`null`) takes any.
bool _fits(Bench? card, Bench line) => card == null || card == line;

/// The index of the card a new [line] should go into.
///
/// [cards] holds each card's bench, `null` for an empty one. Returns [active] when it fits, else
/// the first card that fits, else `cards.length` — meaning the screen opens a new card.
int placeLine({required List<Bench?> cards, required int active, required Bench line}) {
  if (active >= 0 && active < cards.length && _fits(cards[active], line)) {
    return active;
  }

  final first = cards.indexWhere((card) => _fits(card, line));

  return first == -1 ? cards.length : first;
}

/// Every card other than [from] that a line of [line] may be moved to.
///
/// The screen adds «طلبية جديدة» itself.
List<int> moveTargets({required List<Bench?> cards, required int from, required Bench line}) => [
  for (var i = 0; i < cards.length; i++)
    if (i != from && _fits(cards[i], line)) i,
];
