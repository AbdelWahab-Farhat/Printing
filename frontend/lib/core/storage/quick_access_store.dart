import 'package:shared_preferences/shared_preferences.dart';

/// The sidebar's «الوصول السريع» pages, saved on this phone.
///
/// Stored as routes, in the order the employee pinned them. A route rather than a label so a
/// renamed row keeps its pin.
///
/// Keyed per user, so a shared phone keeps each employee's own list, and signing out does not
/// wipe it. `SharedPreferences` rather than the secure store: a list of screens is not a secret.
class QuickAccessStore {
  const QuickAccessStore(this._prefs);

  /// Most pages the sidebar shows, and lets the employee pin.
  ///
  /// The saved list itself is not cut to this: a pin whose screen the employee can no longer
  /// open stays saved, hidden, and comes back if the permission does.
  static const int max = 6;

  final SharedPreferences _prefs;

  static String keyFor(int userId) => 'drawer.quick_access.$userId';

  List<String> read(int userId) => _prefs.getStringList(keyFor(userId)) ?? const [];

  Future<void> write(int userId, List<String> routes) =>
      _prefs.setStringList(keyFor(userId), routes);
}
