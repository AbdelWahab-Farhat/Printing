import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// How one employee last left «حالات الطلبات» — the mode, the tab and the folded sections —
/// saved on this phone so the board opens the same way after the app is closed.
///
/// Keyed per user, so a shared phone keeps each employee's own board, and signing out does not
/// wipe it. `SharedPreferences` rather than the secure store: a view setting is not a secret.
class StatusBoardLayoutStore {
  const StatusBoardLayoutStore(this._prefs, this.userId);

  final SharedPreferences _prefs;
  final int userId;

  static String keyFor(int userId) => 'home.status_board.$userId';

  /// The saved layout, or null when there is none — or none this build can still read.
  Map<String, dynamic>? read() {
    final saved = _prefs.getString(keyFor(userId));
    if (saved == null) return null;

    try {
      final decoded = jsonDecode(saved);

      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> write(Map<String, dynamic> layout) =>
      _prefs.setString(keyFor(userId), jsonEncode(layout));
}
