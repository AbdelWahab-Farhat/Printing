import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_order_link.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A task closed today, on «المنجزة اليوم»: who, why, what the answer was and when, the note, and
/// the order when one was linked. Tapping it opens the customer's «سجل المتابعة»; tapping the
/// order number opens the order.
///
/// The avatar takes the answer's colour, not the reason's: on this tab the answer is the news.
class FollowupDoneCard extends StatelessWidget {
  const FollowupDoneCard({required this.task, this.onOpen, super.key});

  final FollowupTask task;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final attempt = task.lastAttempt;
    final note = attempt?.note?.trim() ?? '';
    final outcome = task.outcome;
    final tone = scheme.outcomeTone(outcome?.key ?? '');

    return FollowupPanel(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FollowupAvatar(name: task.customerName, tone: tone, size: 36),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.customerName,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      [
                        task.reason.label,
                        if (task.closedAt != null)
                          AppDates.time(task.closedAt!),
                        if (attempt?.callbackOn != null)
                          'التالي ${followupDay(attempt!.callbackOn!)}',
                      ].metaLine,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (outcome != null) ...[
                SizedBox(width: 8.w),
                FollowupChip(
                  label: outcome.label,
                  tone: tone,
                  icon: followupOutcomeIcon(outcome.key),
                ),
              ],
            ],
          ),
          if (attempt?.orderCode != null)
            Padding(
              padding: EdgeInsetsDirectional.only(start: 46.r),
              child: FollowupOrderLink(
                orderId: attempt!.orderId,
                orderCode: attempt.orderCode!,
              ),
            ),
          if (note.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                note,
                style: context.textTheme.bodyMedium?.copyWith(height: 1.6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
