import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// The colour and the glyph of one thing on the home boards.
@immutable
class BoardTone {
  const BoardTone(this.color, this.icon);

  /// The number, the glyph and the card's bottom rule. Labels stay in the ordinary ink.
  final Color color;

  final IconData icon;

  /// The tile behind the glyph: the tone at about 9.4% (0x18), as the approved design draws it.
  Color get wash => color.withAlpha(0x18);
}

/// Every colour the home boards use beyond the theme's own roles.
///
/// **Hex values, and a deliberate exception to «colours come from `ColorScheme`».** The approved
/// design (dashboard.md §7) gives every status its own colour in each brightness so the board
/// can be read by colour as well as by word, and Material has no roles for twenty-odd states.
/// They are kept here, in one table, rather than at the call sites, for the reason
/// `app_tones.dart` gives: a hex in a widget survives a palette re-export and quietly stops
/// matching everything around it.
///
/// **Keyed by the status's wire name, never by its Arabic.** A status this build does not know
/// gets the neutral tone, so a status added on the server still appears, uncoloured.
///
/// **Colour is never the only signal**: each tone carries its own glyph, and the label is always
/// drawn beside it.
abstract final class BoardPalette {
  /// The tone for one order status.
  static BoardTone status(String wire, Brightness brightness) {
    final pair = _statuses[wire];
    if (pair == null) return neutral(brightness);

    return BoardTone(brightness == Brightness.dark ? pair.dark : pair.light, pair.icon);
  }

  /// The glyph at the head of a board section.
  static IconData groupIcon(String key) => switch (key) {
    'review' => LucideIcons.clipboardList,
    'production' => LucideIcons.factory,
    'delivery' => LucideIcons.truck,
    'closing' => LucideIcons.archive,
    instantGroupKey => LucideIcons.zap,
    _ => LucideIcons.layers,
  };

  /// The key of the instant tab's one section. Not a server key: the instant board sends its
  /// statuses without sections.
  static const String instantGroupKey = 'instant';

  /// The tone for one payment state on «حالات الدفع».
  static BoardTone payment(String wire, Brightness brightness) {
    final pair = _payments[wire];
    if (pair == null) return neutral(brightness);

    return BoardTone(brightness == Brightness.dark ? pair.dark : pair.light, pair.icon);
  }

  /// «بانتظار رسالة الجاهزية».
  static BoardTone readyMessage(Brightness brightness) => _pick(_readyMessage, brightness);

  /// «طلبيات راجعة بانتظار التواصل».
  static BoardTone returnMessage(Brightness brightness) => _pick(_returnMessage, brightness);

  /// «طلبيات بها نواقص».
  static BoardTone shortage(Brightness brightness) => _pick(_shortage, brightness);

  /// «متأخرة» on the instant board: overdue, so it wears the shortage red.
  static BoardTone late(Brightness brightness) =>
      BoardTone(_pick(_shortage, brightness).color, LucideIcons.clockAlert);

  /// For a status or a state this build has no entry for.
  static BoardTone neutral(Brightness brightness) => BoardTone(
    brightness == Brightness.dark ? const Color(0xffa3a3a3) : const Color(0xff626262),
    LucideIcons.circleDashed,
  );

  static BoardTone _pick(_Pair pair, Brightness brightness) =>
      BoardTone(brightness == Brightness.dark ? pair.dark : pair.light, pair.icon);

  static const _readyMessage = _Pair(
    Color(0xff4ade80),
    Color(0xff15803d),
    LucideIcons.messageCircleCheck,
  );
  static const _returnMessage = _Pair(Color(0xfffb923c), Color(0xffc2410c), LucideIcons.phoneCall);
  static const _shortage = _Pair(Color(0xfff87171), Color(0xffdc2626), LucideIcons.packageMinus);

  static const Map<String, _Pair> _payments = {
    'paid': _Pair(Color(0xff4ade80), Color(0xff15803d), LucideIcons.circleDollarSign),
    'partially_paid': _Pair(Color(0xffeacc48), Color(0xff927000), LucideIcons.circleDollarSign),
    'unpaid': _Pair(Color(0xfff87171), Color(0xffdc2626), LucideIcons.circleDollarSign),
  };

  /// dashboard.md §7, in the board's order. Some colours repeat across sections; that is the
  /// approved design, not an oversight — the glyph and the word tell those apart.
  static const Map<String, _Pair> _statuses = {
    // المراجعة والحجز
    'requested': _Pair(Color(0xff94a3b8), Color(0xff475569), LucideIcons.clipboardCheck),
    'request_rejected': _Pair(Color(0xffe879b5), Color(0xffbe185d), LucideIcons.shieldX),
    'new': _Pair(Color(0xff60a5fa), Color(0xff2563eb), LucideIcons.filePlus),
    'shortage': _Pair(Color(0xfff87171), Color(0xffdc2626), LucideIcons.packageMinus),
    'awaiting_deposit': _Pair(Color(0xffeacc48), Color(0xff927000), LucideIcons.hourglass),
    'deposit_paid': _Pair(Color(0xff2dd4bf), Color(0xff0f766e), LucideIcons.wallet),
    'no_deposit': _Pair(Color(0xffa3a3a3), Color(0xff626262), LucideIcons.walletMinimal),
    // التصميم والإنتاج
    'designing': _Pair(Color(0xffc084fc), Color(0xff9333ea), LucideIcons.penTool),
    'preparing': _Pair(Color(0xfffacc15), Color(0xff927000), LucideIcons.listChecks),
    'ready_to_print': _Pair(Color(0xff22d3ee), Color(0xff087e96), LucideIcons.packageCheck),
    'printing': _Pair(Color(0xff548bfa), Color(0xff1d4ed8), LucideIcons.printer),
    'manufacturing': _Pair(Color(0xffd9a477), Color(0xff9a5a28), LucideIcons.factory),
    'ready': _Pair(Color(0xff4ade80), Color(0xff15803d), LucideIcons.circleCheck),
    // التسليم والتوصيل
    'office_pickup': _Pair(Color(0xff22d3ee), Color(0xff087e96), LucideIcons.store),
    'out_for_delivery': _Pair(Color(0xff60a5fa), Color(0xff2563eb), LucideIcons.truck),
    'returned_courier': _Pair(Color(0xfffb923c), Color(0xffc2410c), LucideIcons.undo2),
    'returned_carrier': _Pair(Color(0xfffda4af), Color(0xffbe4055), LucideIcons.truck),
    'returned_office': _Pair(Color(0xffc084fc), Color(0xff9333ea), LucideIcons.warehouse),
    'resend': _Pair(Color(0xffd9e86b), Color(0xff657900), LucideIcons.send),
    // الإغلاق والتسوية
    'cancelled': _Pair(Color(0xfff87171), Color(0xffdc2626), LucideIcons.circleX),
    'delivered': _Pair(Color(0xff4ade80), Color(0xff15803d), LucideIcons.packageCheck),
    'settled': _Pair(Color(0xff93c5fd), Color(0xff1d4ed8), LucideIcons.badgeCheck),
  };
}

class _Pair {
  const _Pair(this.dark, this.light, this.icon);

  final Color dark;
  final Color light;
  final IconData icon;
}
