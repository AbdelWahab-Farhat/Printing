import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_attempts_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_order_link.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The attempts behind a number on «لوحة المتابعة» — «لديه شكوى: 4» opens those four.
///
/// Each line: customer, answer, employee, time, why the call was made, the next date, the note
/// and the linked order. Tapping a line opens the customer's «سجل المتابعة».
class FollowupAttemptsPage extends StatelessWidget {
  const FollowupAttemptsPage({required this.filter, super.key});

  final FollowupAttemptsFilter filter;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FollowupAttemptsCubit>(param1: filter)..load(),
      child: _AttemptsView(filter: filter),
    );
  }
}

class _AttemptsView extends StatelessWidget {
  const _AttemptsView({required this.filter});

  final FollowupAttemptsFilter filter;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FollowupAttemptsCubit>();
    final subtitle = [
      filter.userName ?? 'كل الموظفين',
      AppDates.span(filter.from, filter.to),
    ].join(' · ');

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(filter.title),
            Text(
              subtitle,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: BlocBuilder<FollowupAttemptsCubit, PagedState<FollowupAttempt>>(
        builder: (context, state) => PagedListView<FollowupAttempt>(
          state: state,
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
          skeletonHeight: 96.h,
          emptyMessage: 'لا توجد محاولات في هذه الفترة',
          onLoadMore: cubit.loadMore,
          onRefresh: cubit.refresh,
          itemBuilder: (context, attempt, _) =>
              FollowupAttemptCard(attempt: attempt),
        ),
      ),
    );
  }
}

/// One attempt on the board's list, naming its customer.
class FollowupAttemptCard extends StatelessWidget {
  const FollowupAttemptCard({required this.attempt, super.key});

  final FollowupAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final customerId = attempt.customerId;
    final note = attempt.note?.trim() ?? '';

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: customerId == null
            ? null
            : () => unawaited(
                context.push<void>(
                  Routes.customerFollowups(customerId),
                  extra: attempt.customerName,
                ),
              ),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      attempt.customerName ?? '—',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Chip(
                    label: Text(attempt.outcome.label),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                [
                  if (attempt.userName != null) attempt.userName!,
                  AppDates.stamp(attempt.contactedAt),
                ].join(' · '),
                style: muted,
              ),
              Text(
                [
                  attempt.reason?.label ?? 'من ملف العميل',
                  if (attempt.callbackOn != null)
                    'المتابعة ${AppDates.day(attempt.callbackOn!)}',
                ].join(' · '),
                style: muted,
              ),
              if (attempt.orderCode != null)
                FollowupOrderLink(
                  orderId: attempt.orderId,
                  orderCode: attempt.orderCode!,
                ),
              if (note.isNotEmpty) ...[
                SizedBox(height: 6.h),
                Text(note, style: context.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
