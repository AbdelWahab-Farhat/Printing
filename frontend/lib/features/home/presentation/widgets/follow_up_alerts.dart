import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/widgets/board_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «تحتاج إلى متابعة»: the two message queues somebody works through, one wide box each.
///
/// **Drawn at zero, as the boxes before it were:** a row that comes and goes with its count
/// moves everything under it, and «لا شيء ينتظر» is an answer worth reading. A row the server
/// leaves out — a queue that is not this reader's job — is not drawn at all.
///
/// A tap opens the list behind the number, with the same filter it was counted with, while
/// there is something in it: a queue at zero opens nothing.
class FollowUpAlerts extends StatelessWidget {
  const FollowUpAlerts({
    this.readyMessage,
    this.returnMessage,
    this.onOpenReadyMessage,
    this.onOpenReturnMessage,
    super.key,
  });

  final ReadyMessageQueue? readyMessage;
  final ReadyMessageQueue? returnMessage;

  final VoidCallback? onOpenReadyMessage;
  final VoidCallback? onOpenReturnMessage;

  /// Whether there is anything to draw at all.
  bool get hasRows => readyMessage != null || returnMessage != null;

  @override
  Widget build(BuildContext context) {
    if (!hasRows) return const SizedBox.shrink();

    final rows = [
      if (readyMessage case final queue?) (queue, AppIcons.readyMessage, onOpenReadyMessage),
      if (returnMessage case final queue?) (queue, AppIcons.returnMessage, onOpenReturnMessage),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BoardTitle('تحتاج إلى متابعة'),
        SizedBox(height: 12.h),
        for (final (index, (queue, icon, onOpen)) in rows.indexed) ...[
          if (index > 0) SizedBox(height: 10.h),
          FollowUpRow(queue: queue, icon: icon, onTap: queue.count == 0 ? null : onOpen),
        ],
      ],
    );
  }
}

/// One queue as one wide box: the icon and the word, then the count and the way in.
///
/// **Its colour is one nothing else on this screen wears.** Green means «انتهى» and red means
/// «دَين», and both are taken; `tertiaryContainer` reads as information waiting on some work.
/// A box counting nothing steps back to the plain white of the cards around it.
class FollowUpRow extends StatelessWidget {
  const FollowUpRow({required this.queue, required this.icon, this.onTap, super.key});

  final ReadyMessageQueue queue;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final waiting = queue.count > 0;
    final radius = BorderRadius.circular(20.r);

    return Semantics(
      button: onTap != null,
      label: '${queue.label}: ${queue.count}',
      excludeSemantics: true,
      child: Material(
        color: waiting ? scheme.tertiaryContainer : scheme.surfaceContainerLowest,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: waiting
                    ? scheme.tertiary.withValues(alpha: 0.35)
                    : scheme.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 24.sp,
                  color: waiting ? scheme.onTertiaryContainer : scheme.outline,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    // The server's own words: the title of the screen the box opens can only
                    // come from the box that opened it.
                    queue.label,
                    style: context.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: waiting ? scheme.onTertiaryContainer : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  queue.count.grouped,
                  textDirection: TextDirection.ltr,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: waiting ? scheme.onTertiaryContainer : scheme.onSurface,
                  ),
                ),
                if (onTap != null) ...[
                  SizedBox(width: 4.w),
                  Icon(AppIcons.forward, size: 18.sp, color: scheme.onTertiaryContainer),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
