import 'package:flutter/foundation.dart';

/// How «حالات الطلبات» is drawn: by section, or as one grid of every status.
enum StatusBoardMode { grouped, grid }

/// The two tabs of «حالات الطلبات».
enum StatusBoardTab { booking, instant }

/// The key of the instant tab's one section. Not a server key: the instant board sends its
/// statuses without sections.
const String kInstantGroupKey = 'instant';

/// What is folded, which tab and which mode on «حالات الطلبات».
///
/// **Owned by the board, as the selected tab was before the redesign.** It lives as long as the
/// board does: a pull to refresh, a theme change, a page opened over home or another tab leaves
/// it where the reader put it, because home stays mounted under them. A cold start, a sign-out,
/// or a failed load that redraws the screen brings the defaults back.
class StatusBoardLayout extends ChangeNotifier {
  StatusBoardMode _mode = StatusBoardMode.grouped;
  StatusBoardTab _tab = StatusBoardTab.booking;
  final Map<StatusBoardTab, Set<String>> _expanded = {
    for (final tab in StatusBoardTab.values) tab: <String>{},
  };

  StatusBoardMode get mode => _mode;

  StatusBoardTab get tab => _tab;

  /// Whether a section of [tab] is open, by its stable key — never by its position.
  bool isExpanded(StatusBoardTab tab, String groupKey) => _expanded[tab]!.contains(groupKey);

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
}
