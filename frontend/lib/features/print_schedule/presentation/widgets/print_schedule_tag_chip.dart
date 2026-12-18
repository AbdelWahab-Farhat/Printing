import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule_tag.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// "Schedule 024 · #2" — where an order sits in the active print schedule; a tap opens the schedule.
///
/// Read-only: it says what the server tagged and nothing more, so it never decides whether the
/// reader may see it. The order card does that.
class PrintScheduleTagChip extends StatelessWidget {
  const PrintScheduleTagChip(this.tag, {super.key});

  final PrintScheduleTag tag;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Material(
      color: scheme.tertiaryContainer,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: () => context.push(Routes.printSchedule).ignore(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.print, size: 16.r, color: scheme.onTertiaryContainer),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  'جدول ${tag.displayNumber} · #${tag.position}',
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: scheme.onTertiaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
