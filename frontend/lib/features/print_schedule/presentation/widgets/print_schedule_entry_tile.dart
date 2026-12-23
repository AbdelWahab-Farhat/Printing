import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_status_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One order's place in the schedule: a folded row, or the order's own card when unfolded.
///
/// **Only an entry that carries its `order` can unfold.** The server sends no card for a closed
/// schedule (it is a record), nor to a reader without `orders.view`, so those rows have nothing
/// to open and show no chevron.
class PrintScheduleEntryTile extends StatelessWidget {
  const PrintScheduleEntryTile({
    required this.entry,
    required this.unfolded,
    required this.onToggle,
    required this.onOpenOrder,
    this.dragIndex,
    this.onRemove,
    super.key,
  });

  final PrintScheduleEntry entry;
  final bool unfolded;
  final VoidCallback onToggle;

  /// Opens the order's own screen.
  final VoidCallback onOpenOrder;

  /// The row's index in a `ReorderableListView`; non-null shows the drag handle. Only an
  /// incomplete entry in manage mode gets one: finished work does not move.
  final int? dragIndex;

  /// Non-null shows the remove icon, for the same entries as [dragIndex].
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final order = entry.order;
    final status = entry.status;
    final hasKilos = thousandths(entry.kilos) > BigInt.zero;
    // Each part is its own Text, never one joined string: in an RTL paragraph a Latin
    // customer code and the numbers around it fuse into one LTR run, which pulled «كيس» away
    // from its count and next to the code. Separate widgets keep each part whole.
    final bodyStyle = context.textTheme.bodyMedium;
    final parts = <Widget>[
      if (entry.orderCode != null) Text('#${entry.orderCode}', style: bodyStyle),
      if (entry.customerCode != null)
        Text(entry.customerCode!, style: bodyStyle?.copyWith(color: scheme.onSurfaceVariant)),
      Text('${entry.bags.grouped} كيس', style: bodyStyle?.copyWith(fontWeight: FontWeight.w700)),
      if (hasKilos) Text('${entry.kilos.grouped} كغ', style: bodyStyle),
    ];
    final separator = Text('·', style: bodyStyle?.copyWith(color: scheme.onSurfaceVariant));

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: order == null ? null : onToggle,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              child: Row(
                children: [
                  Text(
                    '#${entry.position}',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Wrap(
                      spacing: 6.w,
                      runSpacing: 2.h,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        for (var i = 0; i < parts.length; i++) ...[if (i > 0) separator, parts[i]],
                      ],
                    ),
                  ),
                  if (entry.carriedOver) ...[
                    SizedBox(width: 8.w),
                    Text(
                      'رُحّلت',
                      style: context.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (status != null) ...[
                    SizedBox(width: 8.w),
                    // Bounded, so the longest status wraps instead of pushing the row wide.
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 150.w),
                      child: OrderStatusChip(
                        status: status,
                        label: status.label,
                        compact: true,
                        showIcon: true,
                        look: PrintScheduleStatusPalette.of(status, scheme),
                      ),
                    ),
                  ],
                  if (onRemove case final onRemove?)
                    IconButton(
                      key: ValueKey('remove-entry-${entry.id}'),
                      tooltip: 'إزالة من الجدول',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(AppIcons.delete, color: scheme.error),
                      onPressed: onRemove,
                    ),
                  if (dragIndex case final index?)
                    ReorderableDragStartListener(
                      key: ValueKey('drag-handle-${entry.id}'),
                      index: index,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: Icon(AppIcons.reorder, color: scheme.onSurfaceVariant),
                      ),
                    ),
                  if (order != null)
                    Icon(
                      unfolded ? AppIcons.collapse : AppIcons.expand,
                      color: scheme.onSurfaceVariant,
                    ),
                ],
              ),
            ),
          ),
          if (unfolded && order != null)
            Padding(
              padding: EdgeInsets.fromLTRB(8.w, 0, 8.w, 8.h),
              child: OrderCard(
                order: order,
                onTap: onOpenOrder,
                showScheduleTag: false,
                statusLook: PrintScheduleStatusPalette.of(order.status, scheme),
              ),
            ),
        ],
      ),
    );
  }
}
