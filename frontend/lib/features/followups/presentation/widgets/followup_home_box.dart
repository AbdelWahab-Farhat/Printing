import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:dayaa/features/home/presentation/widgets/board_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// «متابعة العملاء» on the home screen — how many calls are left today, how many are late, how
/// many are done, and the next three customers. Tapping it opens the list.
///
/// Drawn like the «تحتاج إلى متابعة» rows it sits above (dashboard.md §4): a neutral card, the
/// tone on the border and the tile, the count and the way in on the left — a work queue that
/// belongs to one person.
///
/// Drawn only for holders of `customer_followups.work` — the home page does not even provide its
/// Cubit to anybody else. Reading it also runs the morning's generation if the scheduler missed
/// it, so the list is there the first time the app is opened.
class FollowupHomeBox extends StatelessWidget {
  const FollowupHomeBox({required this.onOpen, super.key});

  /// Opens «مهام اليوم».
  final VoidCallback onOpen;

  /// The customers named on the box; the rest are one tap away.
  static const int previewRows = 3;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FollowupTodayCubit, FollowupTodayState>(
      builder: (context, state) {
        final scheme = context.colorScheme;
        final today = state is FollowupTodayLoaded ? state.today : null;
        final remaining = today?.tasks.length ?? 0;
        final waiting = remaining > 0;
        // The caller's own work wears the app's colour, apart from the green, orange and red of
        // «تحتاج إلى متابعة» under it. An empty day steps back to the neutral border.
        final tone = BoardTone(scheme.primary, LucideIcons.phoneOutgoing);
        final radius = BorderRadius.circular(20.r);

        return Semantics(
          button: true,
          label: 'متابعة العملاء اليوم: $remaining',
          child: Material(
            color: boardCardColor(context),
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(
                color: waiting ? tone.color.withValues(alpha: 0.45) : scheme.outlineVariant,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(12.w, 12.h, 14.w, 14.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(state: state, tone: tone, remaining: remaining, waiting: waiting),
                    if (state is FollowupTodayFailure)
                      Padding(
                        padding: EdgeInsetsDirectional.only(top: 8.h, start: 4.w),
                        child: Text(
                          state.failure.message,
                          style: context.textTheme.bodySmall?.copyWith(color: scheme.error),
                        ),
                      ),
                    if (today != null && today.tasks.isNotEmpty) ...[
                      SizedBox(height: 12.h),
                      _NextCustomers(tasks: today.tasks.take(previewRows).toList()),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The tile, the title with the day's figures under it, and the count with the way in.
class _Header extends StatelessWidget {
  const _Header({
    required this.state,
    required this.tone,
    required this.remaining,
    required this.waiting,
  });

  final FollowupTodayState state;
  final BoardTone tone;
  final int remaining;
  final bool waiting;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final today = state is FollowupTodayLoaded ? (state as FollowupTodayLoaded).today : null;
    final ink = waiting ? tone.color : scheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ToneIconTile(
          tone: waiting ? tone : BoardTone(scheme.onSurfaceVariant, tone.icon),
          size: 46.r,
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'متابعة العملاء اليوم',
                style: context.textTheme.bodyLarge?.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              if (today != null) ...[
                SizedBox(height: 2.h),
                Text(
                  [
                    if (today.lateCount > 0) 'متأخرة: ${today.lateCount}',
                    'المنجز اليوم: ${today.doneToday}',
                    if (!waiting) 'لا مهام متبقية',
                  ].join(' · '),
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
        SizedBox(width: 12.w),
        if (state is FollowupTodayLoading)
          SizedBox(
            width: 20.r,
            height: 20.r,
            child: CircularProgressIndicator(strokeWidth: 2, color: tone.color),
          )
        else
          Text(
            remaining.grouped,
            textDirection: TextDirection.ltr,
            style: context.textTheme.headlineSmall?.copyWith(
              fontSize: 26.sp,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
        SizedBox(width: 8.w),
        Icon(LucideIcons.chevronLeft, size: 20.r, color: ink),
      ],
    );
  }
}

/// The next customers to call, one line each, with the reason on the left and a late one in red.
class _NextCustomers extends StatelessWidget {
  const _NextCustomers({required this.tasks});

  final List<FollowupTask> tasks;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: boardInsetColor(context),
        borderRadius: BorderRadius.circular(14.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      child: Column(
        children: [
          for (final (index, task) in tasks.indexed) ...[
            if (index > 0) Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 9.h),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      task.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    task.isLate ? '${task.reason.label} — متأخرة' : task.reason.label,
                    style: context.textTheme.bodySmall?.copyWith(
                      fontWeight: task.isLate ? FontWeight.w700 : null,
                      // The theme's error red, not the board's late red: this is small text,
                      // and the board's light red reads 4.4:1 on the inset, under the 4.5:1
                      // small text needs (dashboard.md §8).
                      color: task.isLate ? scheme.error : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
