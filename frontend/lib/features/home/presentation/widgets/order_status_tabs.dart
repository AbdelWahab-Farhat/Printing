import 'package:dayaa/core/widgets/app_tab_bar.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/widgets/instant_board_section.dart';
import 'package:dayaa/features/home/presentation/widgets/status_board.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «حالات الطلبات», split into «طلبات الحجز» and «الطلبات الفورية» (owner's call, 2026-11-29).
///
/// **Tabs only for whoever reads instant orders.** Without the instant board there is one kind
/// of order to show, and the plain [StatusBoard] is drawn as before.
///
/// The selected tab's cards are drawn under the strip, rather than in a `TabBarView`: the board
/// sits inside the home screen's own scrolling list, and the two grids are different heights.
class OrderStatusTabs extends StatefulWidget {
  const OrderStatusTabs({
    required this.statuses,
    required this.instant,
    required this.onOpenStatus,
    required this.onOpenInstantStatus,
    required this.onOpenLate,
    super.key,
  });

  /// The normal orders by status — the server counts these without the instant ones.
  final List<OrderStatusCount> statuses;

  /// Null for a reader without the instant grant, who gets no tabs.
  final InstantBoard? instant;

  final ValueChanged<OrderStatusCount> onOpenStatus;
  final ValueChanged<OrderStatusCount> onOpenInstantStatus;
  final VoidCallback onOpenLate;

  @override
  State<OrderStatusTabs> createState() => _OrderStatusTabsState();
}

class _OrderStatusTabsState extends State<OrderStatusTabs> with AutomaticKeepAliveClientMixin {
  /// Kept while the reader scrolls up the home screen and back, so the tab they picked is still
  /// the one showing.
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final normal = StatusBoard(
      statuses: widget.statuses,
      onOpen: widget.onOpenStatus,
      showTitle: widget.instant == null,
    );

    final instant = widget.instant;
    if (instant == null) return normal;

    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) {
          final controller = DefaultTabController.of(context);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StatusBoardTitle(),
              const AppTabBar(labels: ['طلبات الحجز', 'الطلبات الفورية']),
              SizedBox(height: 16.h),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => controller.index == 0
                    ? normal
                    : InstantStatusGrid(
                        board: instant,
                        onOpenStatus: widget.onOpenInstantStatus,
                        onOpenLate: widget.onOpenLate,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
