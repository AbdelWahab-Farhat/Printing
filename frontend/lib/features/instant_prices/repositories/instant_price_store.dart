import 'dart:convert';

import 'package:dayaa/features/instant_prices/models/instant_prices.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The last instant-sale prices this phone was given, kept for when the server cannot be
/// reached (spec §8): shown clearly as possibly out of date, never as a zero or a made-up price.
///
/// Keyed per user — what is struck through and what waits for «تم الاطلاع» is one employee's,
/// and a shared phone must not show one employee's alerts to the next.
class InstantPriceStore {
  const InstantPriceStore(this._prefs);

  final SharedPreferences _prefs;

  static String keyFor(int userId) => 'instant_prices.board.$userId';

  /// The saved board, or null when there is none — or none this build can still read.
  InstantPriceBoard? read(int userId) {
    final saved = _prefs.getString(keyFor(userId));
    if (saved == null) return null;

    final decoded = jsonDecode(saved);

    return decoded is Map<String, dynamic> ? _parse(decoded) : null;
  }

  Future<void> write(int userId, InstantPriceBoard board) =>
      _prefs.setString(keyFor(userId), jsonEncode(board.toJson()));

  /// A copy written by an older build may not parse; it is then simply not there. Parsing is the
  /// one place a bad copy shows up, and losing an offline fallback is better than a crash.
  static InstantPriceBoard? _parse(Map<String, dynamic> json) {
    if (json['products'] is! List) return null;

    return InstantPriceBoard.fromJson(json);
  }
}
