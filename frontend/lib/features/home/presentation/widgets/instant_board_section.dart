import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/widgets/status_board.dart';
import 'package:dayaa/features/home/repositories/status_board_layout_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The branch counter's board — INSTANT-ORDERS-PLAN.md §11, §12 «الرئيسية».
///
/// «طلب فوري» first, then the instant orders by status and the late ones. Each card opens the
/// list it counts.
///
/// **The counters are drawn here only for counter staff** ([showCounters]). Whoever also runs the
/// workshop reads them in the «الطلبات الفورية» tab beside «طلبات الحجز» further down
/// (owner's call, 2026-11-29), and keeps only the button up here.
class InstantBoardSection extends StatelessWidget {
  const InstantBoardSection({
    required this.board,
    required this.onNewOrder,
    required this.onOpenStatus,
    required this.onOpenLate,
    this.store,
    this.showCounters = true,
    super.key,
  });

  final InstantBoard board;
  final VoidCallback onNewOrder;
  final ValueChanged<OrderStatusCount> onOpenStatus;
  final VoidCallback onOpenLate;

  /// Where the counters' layout is saved for the signed-in employee.
  final StatusBoardLayoutStore? store;

  /// Whether the instant counters are drawn under the button.
  final bool showCounters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (board.canCreate) ...[
          AppButton(
            label: 'طلب فوري',
            icon: AppIcons.add,
            // Drawn disabled rather than hidden, with the reason under it: an employee with the
            // grant and no branch should learn why, not wonder where the button went.
            onPressed: board.canSell ? onNewOrder : null,
          ),
          if (!board.canSell)
            Padding(
              padding: EdgeInsets.only(top: 6.h),
              child: Text(
                'لا يوجد فرع نشط مُسنَد لك — راجع الإدارة',
                textAlign: TextAlign.center,
                style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.error),
              ),
            ),
          if (showCounters) SizedBox(height: 16.h),
        ],
        // Every status the server sends, in its order, plus the late ones while there are some
        // (owner's call, 2026-11-29) — drawn with the status board's own cards.
        if (showCounters)
          OrderStatusBoard(
            statuses: const [],
            statusGroups: const [],
            instant: board,
            instantOnly: true,
            onOpenInstantStatus: onOpenStatus,
            onOpenLate: onOpenLate,
            store: store,
          ),
      ],
    );
  }
}
