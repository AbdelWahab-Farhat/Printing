import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:dayaa/features/home/presentation/widgets/board_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// «تحتاج إلى متابعة»: the three queues somebody works through, one row each.
///
/// **Never folded, and drawn at zero** (dashboard.md §4): a row that comes and goes with its
/// count moves everything under it, and «لا شيء ينتظر» is an answer worth reading. A row the
/// server leaves out — a queue that is not this reader's job — is not drawn at all.
///
/// A tap opens the list behind the number directly, with the same filter it was counted with.
class FollowUpAlerts extends StatelessWidget {
  const FollowUpAlerts({
    this.readyMessage,
    this.returnMessage,
    this.shortage,
    this.onOpenReadyMessage,
    this.onOpenReturnMessage,
    this.onOpenShortage,
    super.key,
  });

  final ReadyMessageQueue? readyMessage;
  final ReadyMessageQueue? returnMessage;
  final ReadyMessageQueue? shortage;

  final VoidCallback? onOpenReadyMessage;
  final VoidCallback? onOpenReturnMessage;
  final VoidCallback? onOpenShortage;

  /// Whether there is anything to draw at all.
  bool get hasRows => readyMessage != null || returnMessage != null || shortage != null;

  @override
  Widget build(BuildContext context) {
    if (!hasRows) return const SizedBox.shrink();

    final brightness = context.colorScheme.brightness;
    final rows = [
      if (readyMessage case final queue?)
        (queue, BoardPalette.readyMessage(brightness), onOpenReadyMessage),
      if (returnMessage case final queue?)
        (queue, BoardPalette.returnMessage(brightness), onOpenReturnMessage),
      if (shortage case final queue?) (queue, BoardPalette.shortage(brightness), onOpenShortage),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'تحتاج إلى متابعة',
          style: context.textTheme.titleLarge?.copyWith(
            // A section heading, 16–18sp (dashboard.md §8).
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: context.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 12.h),
        for (final (index, (queue, tone, onOpen)) in rows.indexed) ...[
          if (index > 0) SizedBox(height: 10.h),
          FollowUpRow(queue: queue, tone: tone, onTap: onOpen),
        ],
      ],
    );
  }
}

/// One queue: glyph and word on the right, the count and the way in on the left.
class FollowUpRow extends StatelessWidget {
  const FollowUpRow({required this.queue, required this.tone, this.onTap, super.key});

  final ReadyMessageQueue queue;
  final BoardTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20.r);

    return Semantics(
      button: onTap != null,
      label: '${queue.label}: ${queue.count}',
      excludeSemantics: true,
      child: Material(
        color: boardCardColor(context),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: tone.color.withValues(alpha: 0.45)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(12.w, 12.h, 14.w, 12.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ToneIconTile(tone: tone, size: 46.r),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    queue.label,
                    style: context.textTheme.bodyLarge?.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: context.colorScheme.onSurface,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Text(
                  queue.count.grouped,
                  textDirection: TextDirection.ltr,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontSize: 26.sp,
                    fontWeight: FontWeight.w800,
                    color: tone.color,
                  ),
                ),
                SizedBox(width: 8.w),
                Icon(LucideIcons.chevronLeft, size: 20.r, color: tone.color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
