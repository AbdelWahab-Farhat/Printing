import 'package:flutter/foundation.dart';

/// How «حالات الطلبات» is drawn: by section, or as one grid of every status.
enum StatusBoardMode { grouped, grid }

/// The two tabs of «حالات الطلبات».
enum StatusBoardTab { booking, instant }

/// The key of the instant tab's one section. Not a server key: the instant board sends its
/// statuses without sections.
const String kInstantGroupKey = 'instant';

/// What is open, which tab and which mode on «حالات الطلبات».
///
/// **The grid by default; grouped, every section starts folded.** A folded section shows its
/// counts in a compact grid, an open one shows them as cards, so the set kept here is the open
/// sections, and an empty one is the default.
///
/// **Saved on the phone, per employee** (owner's call, 2026-12-18): [toJson] is what the board
/// writes after every change, and [StatusBoardLayout.fromJson] what it opens with, so the board
/// looks the same after the app is closed or the employee signs out and back in.
class StatusBoardLayout extends ChangeNotifier {
  StatusBoardLayout();

  /// A saved layout. Anything this build does not know — a mode or tab renamed since — falls
  /// back to the default instead of failing.
  factory StatusBoardLayout.fromJson(Map<String, dynamic> json) {
    final layout = StatusBoardLayout();
    layout._mode = _byName(StatusBoardMode.values, json['mode']) ?? layout._mode;
    layout._tab = _byName(StatusBoardTab.values, json['tab']) ?? layout._tab;

    final expanded = json['expanded'];
    if (expanded is Map<String, dynamic>) {
      for (final tab in StatusBoardTab.values) {
        final keys = expanded[tab.name];
        if (keys is List) layout._expanded[tab]!.addAll(keys.whereType<String>());
      }
    }

    return layout;
  }

  StatusBoardMode _mode = StatusBoardMode.grid;
  StatusBoardTab _tab = StatusBoardTab.booking;
  final Map<StatusBoardTab, Set<String>> _expanded = {
    for (final tab in StatusBoardTab.values) tab: <String>{},
  };

  Map<String, dynamic> toJson() => {
    'mode': _mode.name,
    'tab': _tab.name,
    'expanded': {
      for (final MapEntry(key: tab, value: keys) in _expanded.entries) tab.name: keys.toList(),
    },
  };

  static T? _byName<T extends Enum>(List<T> values, Object? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }

    return null;
  }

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
