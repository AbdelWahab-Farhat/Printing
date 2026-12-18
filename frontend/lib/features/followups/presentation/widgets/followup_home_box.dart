import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «متابعة العملاء» on the home screen — how many calls are left today, how many are late, how
/// many are done, and the next three customers. Tapping it opens the list.
///
/// Shaped like «بانتظار رسالة الجاهزية»: one wide box, a work queue that belongs to one person.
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
    final scheme = context.colorScheme;

    return BlocBuilder<FollowupTodayCubit, FollowupTodayState>(
      builder: (context, state) {
        final today = state is FollowupTodayLoaded ? state.today : null;
        final remaining = today?.tasks.length ?? 0;
        final waiting = remaining > 0;
        final ink = waiting
            ? scheme.onTertiaryContainer
            : scheme.onSurfaceVariant;

        return Material(
          color: waiting
              ? scheme.tertiaryContainer
              : scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20.r),
          child: InkWell(
            onTap: onOpen,
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: waiting
                      ? scheme.tertiary.withValues(alpha: 0.35)
                      : scheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        AppIcons.phone,
                        size: 24.sp,
                        color: waiting ? ink : scheme.outline,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'متابعة العملاء اليوم',
                          style: context.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: ink,
                          ),
                        ),
                      ),
                      if (state is FollowupTodayLoading)
                        SizedBox(
                          width: 18.w,
                          height: 18.w,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      else
                        Text(
                          remaining.grouped,
                          style: context.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: waiting ? ink : scheme.onSurface,
                          ),
                        ),
                      SizedBox(width: 4.w),
                      Icon(AppIcons.forward, size: 18.sp, color: ink),
                    ],
                  ),
                  if (state is FollowupTodayFailure)
                    Padding(
                      padding: EdgeInsets.only(top: 8.h),
                      child: Text(
                        state.failure.message,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ),
                  if (today != null) ...[
                    SizedBox(height: 6.h),
                    Text(
                      [
                        if (today.lateCount > 0) 'متأخرة: ${today.lateCount}',
                        'المنجز اليوم: ${today.doneToday}',
                        if (!waiting) 'لا مهام متبقية',
                      ].join(' · '),
                      style: context.textTheme.bodySmall?.copyWith(color: ink),
                    ),
                    for (final task in today.tasks.take(previewRows))
                      Padding(
                        padding: EdgeInsets.only(top: 6.h),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                task.customerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.bodyMedium?.copyWith(
                                  color: ink,
                                ),
                              ),
                            ),
                            Text(
                              task.isLate
                                  ? '${task.reason.label} — متأخرة'
                                  : task.reason.label,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: task.isLate ? scheme.error : ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
