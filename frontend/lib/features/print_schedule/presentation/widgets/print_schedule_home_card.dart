import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule_access.dart';
import 'package:dayaa/features/print_schedule/presentation/widgets/print_schedule_summary_card.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// "Print schedule" on the home screen: the active schedule's number and its two progress bars,
/// or "No active schedule". A tap opens the schedule.
///
/// It loads itself, like the other home boxes, and refreshes on the server's change signal
/// without a spinner: the old figures stay up until the new ones land, and a refused read keeps
/// them. It also reads again whenever the home comes back into view, so a signal that never came
/// cannot leave old figures here. Draws nothing for a reader who may not open the schedule, and asks nothing either.
/// The percentages are the server's; nothing is recomputed here.
class PrintScheduleHomeCard extends StatefulWidget {
  const PrintScheduleHomeCard({super.key});

  @override
  State<PrintScheduleHomeCard> createState() => PrintScheduleHomeCardState();
}

/// Public so the home page can reach [refresh] through a key on pull-to-refresh.
class PrintScheduleHomeCardState extends State<PrintScheduleHomeCard> {
  PrintSchedule? _schedule;
  StreamSubscription<void>? _signals;
  StreamSubscription<void>? _resumed;
  bool _disposed = false;
  bool _visible = true;

  bool get _allowed => sl<Session>().canReadPrintSchedule;

  @override
  void initState() {
    super.initState();
    if (!_allowed) return;

    _signals = sl<WatchPrintSchedule>()().listen((_) => unawaited(refresh()));
    // A signal missed while the connection was down costs nothing: the figures are read again
    // the moment it is back.
    _resumed = sl<PrintScheduleLiveResumed>()().listen((_) => unawaited(refresh()));
    unawaited(refresh());
  }

  /// The home stays mounted behind a pushed page and behind the other tabs, with its tickers
  /// off. Their coming back on is the home coming back into view.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.valuesOf(context).enabled;
    final cameBack = visible && !_visible;
    _visible = visible;
    if (cameBack && _allowed) unawaited(refresh());
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_signals?.cancel());
    unawaited(_resumed?.cancel());
    super.dispose();
  }

  /// Reads the active schedule again without a spinner; the home pull-to-refresh calls it too.
  Future<void> refresh() async {
    final result = await sl<GetActivePrintSchedule>()();
    if (_disposed) return;

    // A refused read leaves what is on screen as it was.
    result.fold((_) {}, (schedule) => setState(() => _schedule = schedule));
  }

  @override
  Widget build(BuildContext context) {
    if (!_allowed) return const SizedBox.shrink();

    final scheme = context.colorScheme;
    final schedule = _schedule;

    return Material(
      color: scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: () => context.push(Routes.printSchedule).ignore(),
        borderRadius: BorderRadius.circular(20.r),
        child: Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: schedule == null
              ? Row(
                  children: [
                    Icon(AppIcons.print, color: scheme.onSurfaceVariant),
                    SizedBox(width: 10.w),
                    Text(
                      'لا يوجد جدول نشط',
                      style: context.textTheme.titleSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(AppIcons.print, color: scheme.primary),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Text(
                            'جدول الطباعة #${schedule.displayNumber}',
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          'نشط',
                          style: context.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    PrintScheduleFigureBar(
                      title: 'الطلبات',
                      percent: schedule.figures.ordersPercent,
                    ),
                    SizedBox(height: 10.h),
                    PrintScheduleFigureBar(title: 'الأكياس', percent: schedule.figures.bagsPercent),
                  ],
                ),
        ),
      ),
    );
  }
}
