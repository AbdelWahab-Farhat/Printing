import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_order_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A task closed today, on «المنجزة اليوم»: who, why, what the answer was and when, the note, and
/// the order when one was linked. Tapping it opens the customer's «سجل المتابعة»; tapping the
/// order number opens the order.
class FollowupDoneCard extends StatelessWidget {
  const FollowupDoneCard({required this.task, this.onOpen, super.key});

  final FollowupTask task;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final muted = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final attempt = task.lastAttempt;
    final note = attempt?.note;

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.customerName,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (task.outcome != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        task.outcome!.label,
                        style: context.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                [
                  task.reason.label,
                  if (task.closedAt != null) AppDates.time(task.closedAt!),
                  if (attempt?.callbackOn != null)
                    'المتابعة ${AppDates.day(attempt!.callbackOn!)}',
                ].join(' · '),
                style: muted,
              ),
              if (attempt?.orderCode != null)
                FollowupOrderLink(
                  orderId: attempt!.orderId,
                  orderCode: attempt.orderCode!,
                ),
              if (note != null && note.trim().isNotEmpty) ...[
                SizedBox(height: 6.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      AppIcons.comments,
                      size: 16.sp,
                      color: scheme.onSurfaceVariant,
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(note, style: context.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
