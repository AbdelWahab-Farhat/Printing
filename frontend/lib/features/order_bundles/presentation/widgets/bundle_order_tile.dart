import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_card.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_product_kind_badge.dart';
import 'package:dayaa/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One order of a bundle: a folded row, or the order's own card when unfolded.
///
/// The same fold as `PrintScheduleEntryTile`. The card is the one every list draws, unchanged;
/// a tap on it opens the order, and a tap on the row above folds it again.
class BundleOrderTile extends StatelessWidget {
  const BundleOrderTile({
    required this.order,
    required this.unfolded,
    required this.onToggle,
    required this.onOpenOrder,
    this.canRemove = false,
    this.onRemove,
    super.key,
  });

  final Order order;
  final bool unfolded;
  final VoidCallback onToggle;

  /// Opens the order's own screen.
  final VoidCallback onOpenOrder;

  /// Whether «إزالة من المجموعة» is drawn under the open card.
  final bool canRemove;

  /// Its tap; null while another move on the bundle is under way, which disables it in place.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8.w,
                      runSpacing: 4.h,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '#${order.code}',
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        OrderProductKindBadge(
                          flow: order.productionFlow,
                          isInstant: order.isInstant,
                        ),
                        OrderStatusChip(
                          status: order.status,
                          label: order.statusLabel,
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    order.grandTotal.grouped,
                    style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    unfolded ? AppIcons.collapse : AppIcons.expand,
                    color: scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (unfolded)
            Padding(
              padding: EdgeInsets.fromLTRB(8.w, 0, 8.w, 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OrderCard(order: order, showBundle: false, onTap: onOpenOrder),
                  if (canRemove)
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        onPressed: onRemove,
                        icon: Icon(AppIcons.unlink, size: 18.sp),
                        label: const Text('إزالة من المجموعة'),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
