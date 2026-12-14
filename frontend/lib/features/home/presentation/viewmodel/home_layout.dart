import 'package:dayaa/core/session/session.dart';
import 'package:flutter/foundation.dart';

/// How «حالات الطلبات» is drawn: by section, or as one grid of every status.
enum StatusBoardMode { grouped, grid }

/// The two tabs of «حالات الطلبات».
enum StatusBoardTab { booking, instant }

/// How the home screen is laid out for this session: what is folded, which tab, which mode.
///
/// **View state, kept apart from the data.** [HomeCubit] owns the numbers and is closed with the
/// screen; this outlives the screen so a refresh, a theme change, a trip to another page or the
/// app going to the background leaves every section where the reader put it (dashboard.md §9).
///
/// **Memory only, never disk.** A cold start, the system killing the process or a sign-out
/// brings the defaults back. It resets itself whenever the signed-in account changes, so one
/// employee's layout is never handed to the next one on a shared phone.
class HomeLayout extends ChangeNotifier {
  HomeLayout(this._session) : _owner = _session.user?.id {
    _session.revision.addListener(_onSession);
  }

  final Session _session;
  int? _owner;

  bool _instantExpanded = true;
  StatusBoardMode _mode = StatusBoardMode.grouped;
  StatusBoardTab _tab = StatusBoardTab.booking;
  final Map<StatusBoardTab, Set<String>> _expanded = {
    for (final tab in StatusBoardTab.values) tab: <String>{},
  };

  /// Whether «البيع الفوري» shows its sizes. Open on a new session.
  bool get instantExpanded => _instantExpanded;

  StatusBoardMode get mode => _mode;

  StatusBoardTab get tab => _tab;

  /// Whether a section of [tab] is open, by its stable key — never by its position.
  bool isExpanded(StatusBoardTab tab, String groupKey) => _expanded[tab]!.contains(groupKey);

  void toggleInstant() {
    _instantExpanded = !_instantExpanded;
    notifyListeners();
  }

  void selectTab(StatusBoardTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }

  /// Opens or folds one section, and only that one.
  void toggleGroup(StatusBoardTab tab, String groupKey) {
    final open = _expanded[tab]!;
    if (!open.remove(groupKey)) open.add(groupKey);
    notifyListeners();
  }

  /// Switching to the grid keeps nothing to restore: going back to the grouped view folds every
  /// section, as the approved preview does.
  void selectMode(StatusBoardMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    if (mode == StatusBoardMode.grouped) {
      for (final open in _expanded.values) {
        open.clear();
      }
    }
    notifyListeners();
  }

  /// The defaults of a new session.
  @visibleForTesting
  void reset() {
    _instantExpanded = true;
    _mode = StatusBoardMode.grouped;
    _tab = StatusBoardTab.booking;
    for (final open in _expanded.values) {
      open.clear();
    }
    notifyListeners();
  }

  /// The session bumps its revision on every `/auth/me` too; only a different account, or none,
  /// starts the layout over.
  void _onSession() {
    final current = _session.user?.id;
    if (current == _owner) return;
    _owner = current;
    reset();
  }

  @override
  void dispose() {
    _session.revision.removeListener(_onSession);
    super.dispose();
  }
}
