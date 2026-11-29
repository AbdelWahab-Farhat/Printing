import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_tab_bar.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_done_card.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_outcome_sheet.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_task_card.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «متابعة العملاء» — the employee's list for today, made by the morning run. Nobody picks
/// customers by hand (R1, acceptance 1).
///
/// Late tasks first, then agreed callbacks, deliveries, and lapsed customers.
///
/// Opened with [assigneeId] it is a colleague's list, read by a manager from «لوحة المتابعة»:
/// nothing is recorded from it, and holders of `customer_followups.manage` may move a task.
class FollowupsPage extends StatelessWidget {
  const FollowupsPage({this.assigneeId, this.assigneeName, super.key});

  final int? assigneeId;
  final String? assigneeName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FollowupTodayCubit>(param1: assigneeId)..load(),
      child: _FollowupsView(
        isColleague: assigneeId != null && !sl<Session>().isSelf(assigneeId!),
        title: assigneeName == null ? 'متابعة العملاء' : 'مهام $assigneeName',
      ),
    );
  }
}

class _FollowupsView extends StatelessWidget {
  const _FollowupsView({required this.isColleague, required this.title});

  final bool isColleague;
  final String title;

  Future<void> _record(BuildContext context, FollowupTask task) async {
    final cubit = context.read<FollowupTodayCubit>();

    final saved = await showFollowupOutcomeSheet(
      context: context,
      customerName: task.customerName,
      loadOrders: () => cubit.linkableOrders(task),
      onSubmit: (outcome, note, callbackOn, orderId) => cubit.record(
        task,
        outcome,
        note: note,
        callbackOn: callbackOn,
        orderId: orderId,
      ),
    );

    if (saved && context.mounted) context.showSuccess('تم تسجيل التواصل');
  }

  /// «طلبية جديدة» from the task: the order form on this customer, and — once an order comes
  /// back — «تم إنشاء طلب» recorded on the task with that order linked (D11), then the order
  /// opened, where the form would have gone had it been opened from anywhere else.
  ///
  /// Recorded before anything reads the list again: reading it closes a lapsed task whose
  /// customer has a newer order as «طلب من نفسه», which is what this order would look like.
  Future<void> _newOrder(BuildContext context, FollowupTask task) async {
    final cubit = context.read<FollowupTodayCubit>();
    final order = await context.pushForResult<Order>(
      Routes.newCustomerOrder(task.customerId),
    );

    if (order == null) return;

    final failure = await cubit.record(
      task,
      FollowupOutcome.orderCreated,
      orderId: order.id,
    );

    if (!context.mounted) return;

    if (failure != null) {
      context.showError(failure.message);
    } else {
      context.showSuccess('سُجّلت الطلبية ${order.code} على المتابعة');
    }

    unawaited(context.push(Routes.order(order.id)));
  }

  /// «نقل» — one task onto another worker.
  Future<void> _move(BuildContext context, FollowupTask task) async {
    final cubit = context.read<FollowupTodayCubit>();
    final workers = await cubit.workers();

    if (!context.mounted) return;

    final options = workers.fold(
      (_) => const <FollowupWorker>[],
      (workers) => workers,
    );
    final to = await showModalBottomSheet<FollowupWorker>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
              child: Text(
                'نقل ${task.customerName} إلى',
                style: sheet.textTheme.titleMedium,
              ),
            ),
            for (final worker in options)
              ListTile(
                title: Text(worker.name),
                subtitle: Text('${worker.openFollowups} مهمة اليوم'),
                onTap: () => Navigator.of(sheet).pop(worker),
              ),
          ],
        ),
      ),
    );

    if (to == null || !context.mounted) return;

    final failure = await cubit.reassign(task, to.id);

    if (!context.mounted) return;

    if (failure != null) {
      context.showError(failure.message);
    } else {
      context.showSuccess('نُقلت المهمة إلى ${to.name}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = sl<Session>();
    final canOrder = !isColleague && session.can(AppPermission.manageOrders);
    final canMove =
        isColleague && session.can(AppPermission.manageCustomerFollowups);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: BlocBuilder<FollowupTodayCubit, FollowupTodayState>(
        builder: (context, state) => switch (state) {
          FollowupTodayLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          FollowupTodayFailure(:final failure) => _Message(
            text: failure.message,
            onRetry: () => unawaited(context.read<FollowupTodayCubit>().load()),
          ),
          // Two tabs: what is left today, and what was closed today with its answer.
          FollowupTodayLoaded(:final today) => DefaultTabController(
            length: 2,
            child: Column(
              children: [
                AppTabBar(
                  labels: [
                    'المتبقية (${today.tasks.length})',
                    'المنجزة اليوم (${today.done.length})',
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _TabList(
                        onRefresh: context.read<FollowupTodayCubit>().load,
                        empty: 'لا مهام متبقية اليوم',
                        isEmpty: today.tasks.isEmpty,
                        children: [
                          _Summary(today: today),
                          SizedBox(height: 12.h),
                          for (final task in today.tasks) ...[
                            FollowupTaskCard(
                              task: task,
                              onRecord: isColleague
                                  ? null
                                  : () => unawaited(_record(context, task)),
                              onNewOrder: canOrder
                                  ? () => unawaited(_newOrder(context, task))
                                  : null,
                              onMove: canMove
                                  ? () => unawaited(_move(context, task))
                                  : null,
                              onOpenCustomer: () => context.push(
                                Routes.customer(task.customerId),
                              ),
                            ),
                            SizedBox(height: 12.h),
                          ],
                        ],
                      ),
                      _TabList(
                        onRefresh: context.read<FollowupTodayCubit>().load,
                        empty: 'لم تُنجز مهام اليوم بعد',
                        isEmpty: today.done.isEmpty,
                        children: [
                          for (final task in today.done) ...[
                            FollowupDoneCard(
                              task: task,
                              onOpen: () => context.push(
                                Routes.customerFollowups(task.customerId),
                                extra: task.customerName,
                              ),
                            ),
                            SizedBox(height: 8.h),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        },
      ),
    );
  }
}

/// One tab's list, pull-to-refresh, with its own line when there is nothing in it.
class _TabList extends StatelessWidget {
  const _TabList({
    required this.onRefresh,
    required this.empty,
    required this.isEmpty,
    required this.children,
  });

  final Future<void> Function() onRefresh;
  final String empty;
  final bool isEmpty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        children: [
          ...children,
          if (isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 48.h),
              child: Text(
                empty,
                textAlign: TextAlign.center,
                style: context.textTheme.titleMedium,
              ),
            ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.today});

  final FollowupToday today;

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodyMedium?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return Wrap(
      spacing: 16.w,
      children: [
        Text('المتبقي: ${today.tasks.length}', style: muted),
        if (today.lateCount > 0)
          Text(
            'المتأخر: ${today.lateCount}',
            style: muted?.copyWith(color: context.colorScheme.error),
          ),
        Text('المنجز اليوم: ${today.doneToday}', style: muted),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.onRetry});

  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, textAlign: TextAlign.center),
            SizedBox(height: 12.h),
            AppButton(
              label: 'إعادة المحاولة',
              onPressed: onRetry,
              expands: false,
            ),
          ],
        ),
      ),
    );
  }
}
