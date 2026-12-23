import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/presentation/viewmodel/past_print_schedules_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Closed schedules with their frozen figures. Managers only: the route is guarded and the
/// server refuses anyone else.
class PastPrintSchedulesPage extends StatelessWidget {
  const PastPrintSchedulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PastPrintSchedulesCubit>(
      create: (_) => sl<PastPrintSchedulesCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('الجداول السابقة')),
        body: BlocBuilder<PastPrintSchedulesCubit, PagedState<PrintSchedule>>(
          builder: (context, state) {
            final cubit = context.read<PastPrintSchedulesCubit>();

            return PagedListView<PrintSchedule>(
              state: state,
              padding: EdgeInsets.all(16.w),
              emptyMessage: 'لا توجد جداول سابقة',
              onLoadMore: cubit.loadMore,
              onRefresh: cubit.refresh,
              itemBuilder: (context, schedule, _) => _PastScheduleCard(schedule: schedule),
            );
          },
        ),
      ),
    );
  }
}

class _PastScheduleCard extends StatelessWidget {
  const _PastScheduleCard({required this.schedule});

  final PrintSchedule schedule;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final figures = schedule.figures;
    final opened = schedule.openedAt;
    final closedAt = schedule.closedAt;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.printScheduleDetail(schedule.id)),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '#${schedule.displayNumber}',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
              if (opened != null || closedAt != null) ...[
                SizedBox(height: 4.h),
                Text(
                  '${opened?.toLocal().dayLabel ?? '—'} ← ${closedAt?.toLocal().dayLabel ?? '—'}',
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
              SizedBox(height: 8.h),
              Text(
                '${figures.ordersTotal.grouped} طلبيات · ${figures.bagsTotal.grouped} كيس',
                style: context.textTheme.bodyMedium,
              ),
              SizedBox(height: 4.h),
              Text(
                'الطلبات ${percentLabel(figures.ordersPercent)} · '
                'الأكياس ${percentLabel(figures.bagsPercent)}',
                style: context.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (figures.carriedOver > 0) ...[
                SizedBox(height: 4.h),
                Text(
                  'رُحّل ${figures.carriedOver.grouped}',
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
