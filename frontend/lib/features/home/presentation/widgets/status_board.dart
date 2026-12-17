import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_tab_bar.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/viewmodel/status_board_layout.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:dayaa/features/home/presentation/widgets/board_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// One count on the board, ready to draw: its word, its number, its tone and where it leads.
@immutable
class BoardEntry {
  const BoardEntry({
    required this.key,
    required this.label,
    required this.count,
    required this.tone,
    required this.onTap,
  });

  /// The status's wire name, or a fixed key for a count that is not a status.
  final String key;
  final String label;
  final int count;
  final BoardTone tone;
  final VoidCallback? onTap;
}

/// One section of the board, by its stable key.
@immutable
class BoardSection {
  const BoardSection({
    required this.key,
    required this.label,
    required this.icon,
    required this.entries,
  });

  final String key;
  final String label;
  final IconData icon;
  final List<BoardEntry> entries;
}

/// «حالات الطلبات»: the heading with its view switch, the two tabs, and the board under them.
///
/// **Two ways to read the same counts** (dashboard.md §6). Grouped, the default: four sections,
/// each folded to a compact three-column grid that still shows every count, and each opening on
/// its own to two columns of cards. Grid: every status as a card in one two-column grid, no
/// headings. Neither ever hides a status, and both keep the server's order.
///
/// What is open, the mode and the tab live in this board's own [StatusBoardLayout], kept alive
/// while home scrolls, so they last as long as the screen does — as the selected tab did before.
///
/// **Who may tap what is the old home's rule.** A booking status, a payment state or a queue
/// counting nothing opens nothing; an instant status opens whatever it counts. A null callback
/// leaves the board readable and inert, for a reader who may not open the orders list.
class OrderStatusBoard extends StatefulWidget {
  const OrderStatusBoard({
    required this.statuses,
    required this.statusGroups,
    required this.instant,
    this.onOpenStatus,
    this.onOpenInstantStatus,
    this.onOpenLate,
    this.instantOnly = false,
    this.layout,
    super.key,
  });

  /// The normal orders by status, in the board's order, each naming its section.
  final List<OrderStatusCount> statuses;
  final List<StatusGroup> statusGroups;

  /// Null for a reader without the instant grant, who gets no tabs.
  final InstantBoard? instant;

  final ValueChanged<OrderStatusCount>? onOpenStatus;
  final ValueChanged<OrderStatusCount>? onOpenInstantStatus;
  final VoidCallback? onOpenLate;

  /// The counter's own home: only the instant statuses, no tabs (INSTANT-ORDERS-PLAN.md §11).
  final bool instantOnly;

  /// A layout to read and drive, for tests. The board owns its own otherwise.
  final StatusBoardLayout? layout;

  @override
  State<OrderStatusBoard> createState() => _OrderStatusBoardState();
}

class _OrderStatusBoardState extends State<OrderStatusBoard> with AutomaticKeepAliveClientMixin {
  StatusBoardLayout? _own;

  StatusBoardLayout get _layout => widget.layout ?? (_own ??= StatusBoardLayout());

  /// Kept while the reader scrolls home up and back, so the folds and the tab are still theirs.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  List<OrderStatusCount> get statuses => widget.statuses;
  List<StatusGroup> get statusGroups => widget.statusGroups;
  bool get instantOnly => widget.instantOnly;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final state = _layout;
    final instant = widget.instant;

    // Nothing to count takes no room at all, as the board before it did.
    if (instant == null && statuses.isEmpty) return const SizedBox.shrink();

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final brightness = context.colorScheme.brightness;
        final board = instant;
        final hasTabs = board != null && !instantOnly;
        final tab = instantOnly
            ? StatusBoardTab.instant
            : hasTabs
            ? state.tab
            : StatusBoardTab.booking;

        final sections = tab == StatusBoardTab.instant && board != null
            ? [_instantSection(board, brightness)]
            : _bookingSections(brightness);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    instantOnly ? 'الطلبات الفورية' : 'حالات الطلبات',
                    style: context.textTheme.titleLarge?.copyWith(
                      // A section heading, 16–18sp (dashboard.md §8).
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                ),
                ViewModeToggle(mode: state.mode, onChanged: state.selectMode),
              ],
            ),
            SizedBox(height: 12.h),
            if (hasTabs) ...[
              _BoardTabs(selected: state.tab, onSelected: state.selectTab),
              SizedBox(height: 16.h),
            ],
            if (state.mode == StatusBoardMode.grid)
              _AllStatusesGrid(entries: [for (final s in sections) ...s.entries])
            else
              for (final (index, section) in sections.indexed) ...[
                if (index > 0) SizedBox(height: 14.h),
                StatusSectionCard(
                  key: ValueKey('section-${tab.name}-${section.key}'),
                  section: section,
                  expanded: state.isExpanded(tab, section.key),
                  onToggle: () => state.toggleGroup(tab, section.key),
                ),
              ],
          ],
        );
      },
    );
  }

  /// The booking statuses under the server's sections, in its order.
  ///
  /// **No status is ever dropped.** One whose section this build was not sent — an API that
  /// predates sections, or a key it does not list — lands in a last section of its own.
  List<BoardSection> _bookingSections(Brightness brightness) {
    final known = {for (final group in statusGroups) group.key};
    final sections = [
      for (final group in statusGroups)
        BoardSection(
          key: group.key,
          label: group.label,
          icon: BoardPalette.groupIcon(group.key),
          entries: [
            for (final status in statuses)
              if (status.group == group.key) _bookingEntry(status, brightness),
          ],
        ),
    ].where((section) => section.entries.isNotEmpty).toList();

    final rest = [
      for (final status in statuses)
        if (!known.contains(status.group)) _bookingEntry(status, brightness),
    ];
    if (rest.isNotEmpty) {
      sections.add(
        BoardSection(
          key: 'other',
          label: sections.isEmpty ? 'كل الحالات' : 'حالات أخرى',
          icon: BoardPalette.groupIcon('other'),
          entries: rest,
        ),
      );
    }

    return sections;
  }

  BoardSection _instantSection(InstantBoard board, Brightness brightness) => BoardSection(
    key: BoardPalette.instantGroupKey,
    label: 'الطلبات الفورية',
    icon: BoardPalette.groupIcon(BoardPalette.instantGroupKey),
    entries: [
      for (final status in board.statuses) _instantEntry(status, brightness),
      // Overdue sales keep their own card, and only while there are some, as before.
      if (board.lateCount > 0)
        BoardEntry(
          key: 'late',
          label: 'متأخرة (أكثر من ${board.lateAfterHours} ساعة)',
          count: board.lateCount,
          tone: BoardPalette.late(brightness),
          onTap: widget.onOpenLate,
        ),
    ],
  );

  /// A booking status opens its list only while it counts something, as it always has.
  BoardEntry _bookingEntry(OrderStatusCount status, Brightness brightness) {
    final open = widget.onOpenStatus;

    return _entry(
      status,
      brightness,
      open == null || status.count == 0 ? null : () => open(status),
    );
  }

  /// An instant status opens its list at zero too, as the counter's grid always did.
  BoardEntry _instantEntry(OrderStatusCount status, Brightness brightness) {
    final open = widget.onOpenInstantStatus;

    return _entry(status, brightness, open == null ? null : () => open(status));
  }

  BoardEntry _entry(OrderStatusCount status, Brightness brightness, VoidCallback? onTap) =>
      BoardEntry(
        key: status.status,
        label: status.label,
        count: status.count,
        tone: BoardPalette.status(status.status, brightness),
        onTap: onTap,
      );
}

/// «طلبات الحجز» on the right, «الطلبات الفورية» on the left.
class _BoardTabs extends StatefulWidget {
  const _BoardTabs({required this.selected, required this.onSelected});

  final StatusBoardTab selected;
  final ValueChanged<StatusBoardTab> onSelected;

  @override
  State<_BoardTabs> createState() => _BoardTabsState();
}

class _BoardTabsState extends State<_BoardTabs> with SingleTickerProviderStateMixin {
  late final TabController _controller = TabController(
    length: StatusBoardTab.values.length,
    vsync: this,
    initialIndex: widget.selected.index,
  )..addListener(_onChanged);

  void _onChanged() {
    if (_controller.indexIsChanging) return;
    widget.onSelected(StatusBoardTab.values[_controller.index]);
  }

  @override
  void didUpdateWidget(covariant _BoardTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller.index != widget.selected.index) {
      _controller.index = widget.selected.index;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  /// The controller is owned here and follows [StatusBoardLayout], so the selected tab survives
  /// the board being rebuilt.
  @override
  Widget build(BuildContext context) {
    return AppTabBar(controller: _controller, labels: const ['طلبات الحجز', 'الطلبات الفورية']);
  }
}

/// The list / grid switch: two icons, the active one on a tinted tile. No words on screen; each
/// icon says what it does to a screen reader.
class ViewModeToggle extends StatelessWidget {
  const ViewModeToggle({required this.mode, required this.onChanged, super.key});

  final StatusBoardMode mode;
  final ValueChanged<StatusBoardMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: boardCardColor(context),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeButton(
            icon: LucideIcons.list,
            semanticLabel: 'عرض الحالات مجمّعة حسب الأقسام',
            selected: mode == StatusBoardMode.grouped,
            onTap: () => onChanged(StatusBoardMode.grouped),
          ),
          SizedBox(width: 4.w),
          _ModeButton(
            icon: LucideIcons.grid2x2,
            semanticLabel: 'عرض كل الحالات في شبكة واحدة',
            selected: mode == StatusBoardMode.grid,
            onTap: () => onChanged(StatusBoardMode.grid),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.icon,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: selected ? scheme.primary.withValues(alpha: 0.18) : Colors.transparent,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: SizedBox(
            width: atLeast(48.r, kBoardMinTouch),
            height: atLeast(44.r, kBoardMinTouch),
            child: Icon(
              icon,
              size: 22.r,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// One section in the grouped view: its header, a rule, and its counts — compact while folded,
/// cards while open.
class StatusSectionCard extends StatelessWidget {
  const StatusSectionCard({
    required this.section,
    required this.expanded,
    required this.onToggle,
    super.key,
  });

  final BoardSection section;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return BoardSurface(
      padding: EdgeInsetsDirectional.fromSTEB(16.w, 12.h, 16.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FoldHeader(
            icon: section.icon,
            title: section.label,
            expanded: expanded,
            onToggle: onToggle,
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: Divider(height: 1, thickness: 1, color: context.colorScheme.outlineVariant),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: expanded
                ? CenteredGrid(
                    key: const ValueKey('detailed'),
                    columns: 2,
                    spacing: 10.w,
                    runSpacing: 10.h,
                    children: [
                      for (final entry in section.entries)
                        StatusDetailCard(entry: entry, fill: boardInsetColor(context)),
                    ],
                  )
                : CenteredGrid(
                    key: const ValueKey('compact'),
                    columns: 3,
                    spacing: 4.w,
                    runSpacing: 8.h,
                    children: [
                      for (final entry in section.entries) StatusCompactCell(entry: entry),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Every status as a card, in one grid, with no section headings between them.
class _AllStatusesGrid extends StatelessWidget {
  const _AllStatusesGrid({required this.entries});

  final List<BoardEntry> entries;

  @override
  Widget build(BuildContext context) {
    return CenteredGrid(
      key: const ValueKey('all-statuses'),
      columns: 2,
      spacing: 12.w,
      runSpacing: 12.h,
      children: [
        for (final entry in entries) StatusDetailCard(entry: entry, fill: boardCardColor(context)),
      ],
    );
  }
}

/// A status as a card: the glyph and the count on top, the word under them, and a rule in the
/// status's colour along the whole bottom edge, clipped into the card's corners.
class StatusDetailCard extends StatelessWidget {
  const StatusDetailCard({required this.entry, required this.fill, super.key});

  final BoardEntry entry;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final radius = BorderRadius.circular(20.r);

    return Semantics(
      button: entry.onTap != null,
      label: '${entry.label}: ${entry.count}',
      excludeSemantics: true,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: entry.onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: 116.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(10.w, 14.h, 10.w, 12.h),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _ToneCount(entry: entry, tileSize: 46.r, fontSize: 28.sp),
                        SizedBox(height: 10.h),
                        WordSafeLabel(
                          entry.label,
                          // The card's padding either side and its border.
                          inset: 2 * 10.w + 2,
                          style: context.textTheme.bodyLarge?.copyWith(
                            fontSize: atLeast(15.sp, kBoardMinLabel),
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(height: 4.r, color: entry.tone.color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A status in a folded section: the glyph beside the count, the word under them.
class StatusCompactCell extends StatelessWidget {
  const StatusCompactCell({required this.entry, super.key});

  final BoardEntry entry;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: entry.onTap != null,
      label: '${entry.label}: ${entry.count}',
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: entry.onTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 8.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                _ToneCount(entry: entry, tileSize: 42.r, fontSize: 24.sp),
                SizedBox(height: 8.h),
                WordSafeLabel(
                  entry.label,
                  // The cell's padding either side.
                  inset: 2 * 2.w,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontSize: atLeast(14.sp, kBoardMinLabel),
                    fontWeight: FontWeight.w500,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The tinted glyph with the count beside it, centred as one unit.
class _ToneCount extends StatelessWidget {
  const _ToneCount({required this.entry, required this.tileSize, required this.fontSize});

  final BoardEntry entry;
  final double tileSize;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        ToneIconTile(tone: entry.tone, size: tileSize),
        SizedBox(width: 8.w),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              entry.count.grouped,
              textDirection: TextDirection.ltr,
              maxLines: 1,
              style: context.textTheme.headlineSmall?.copyWith(
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
                height: 1.1,
                color: entry.tone.color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
