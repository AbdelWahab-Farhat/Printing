import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_tab_bar.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_today_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_day_watch.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_done_card.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_outcome_sheet.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_task_card.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_ui.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/root/presentation/widgets/app_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «متابعة العملاء» — the employee's list for today, made by the morning run. Nobody picks
/// customers by hand (R1, acceptance 1).
///
/// A card on top says how far the day has gone; under it the list is grouped the way the server
/// orders it — late tasks first, then agreed callbacks, deliveries, and lapsed customers — each
/// group under its own heading in the reason's colour.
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
      child: FollowupDayWatch(
        child: _FollowupsView(
          isColleague: assigneeId != null && !sl<Session>().isSelf(assigneeId!),
          title: assigneeName == null ? 'مهام اليوم' : 'مهام $assigneeName',
        ),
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
      subtitle: [
        task.reason.label,
        if (task.isLate) followupLateLabel(task.daysLate),
        if (task.phone != null && task.phone!.isNotEmpty) task.phone!,
      ].join(' · '),
      reasonKey: task.reason.key,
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

    final unread = workers.fold((failure) => failure, (_) => null);
    if (unread != null) {
      context.showError(unread.message);

      return;
    }

    // Everyone who gets a list but the one who holds the task now.
    final options = [
      for (final worker in workers.getOrElse(() => const []))
        if (worker.id != cubit.assigneeId) worker,
    ];

    if (options.isEmpty) {
      context.showInfo('لا يوجد موظف متابعة آخر تُنقل إليه المهمة');

      return;
    }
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
                style: sheet.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final worker in options)
              ListTile(
                leading: FollowupAvatar(
                  name: worker.name,
                  size: 36,
                  tone: (
                    fill: sheet.colorScheme.secondaryContainer,
                    ink: sheet.colorScheme.onSecondaryContainer,
                    solid: sheet.colorScheme.secondary,
                  ),
                ),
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

  /// The customer's log; read the list again on the way back, since an outcome may have been
  /// recorded there.
  Future<void> _openLog(BuildContext context, FollowupTask task) async {
    final cubit = context.read<FollowupTodayCubit>();

    await context.push<void>(
      Routes.customerFollowups(task.customerId),
      extra: task.customerName,
    );

    if (!cubit.isClosed) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final session = sl<Session>();
    final canOrder = !isColleague && session.can(AppPermission.manageOrders);
    final canMove =
        isColleague && session.can(AppPermission.manageCustomerFollowups);

    return Scaffold(
      appBar: AppBar(
        leading: AppFrame.menuButtonFor(context),
        title: Text(title),
      ),
      body: BlocBuilder<FollowupTodayCubit, FollowupTodayState>(
        builder: (context, state) => switch (state) {
          FollowupTodayLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          FollowupTodayFailure(:final failure) => FollowupRetry(
            message: failure.message,
            onRetry: () => unawaited(context.read<FollowupTodayCubit>().load()),
          ),
          // Two tabs: what is left today, and what was closed today with its answer.
          FollowupTodayLoaded(:final today) => DefaultTabController(
            length: 2,
            child: Column(
              children: [
                if (today.tasks.isNotEmpty || today.doneToday > 0)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
                    child: _Progress(today: today),
                  ),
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
                        empty: FollowupEmpty(
                          title: 'لا مهام متبقية اليوم',
                          icon: Icons.task_alt_rounded,
                          subtitle: today.doneToday > 0
                              ? 'أُنجزت كل مهام اليوم.'
                              : null,
                        ),
                        children: [
                          for (final group in _groups(
                            context,
                            today.tasks,
                          )) ...[
                            FollowupSectionHeader(
                              title: group.title,
                              count: group.tasks.length,
                              dot: group.dot,
                            ),
                            SizedBox(height: 8.h),
                            for (final task in group.tasks) ...[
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
                                onOpenLog: () =>
                                    unawaited(_openLog(context, task)),
                              ),
                              SizedBox(height: 10.h),
                            ],
                            SizedBox(height: 6.h),
                          ],
                        ],
                      ),
                      _TabList(
                        onRefresh: context.read<FollowupTodayCubit>().load,
                        empty: const FollowupEmpty(
                          title: 'لم تُنجز مهام اليوم بعد',
                          icon: Icons.pending_actions_rounded,
                        ),
                        children: [
                          for (final task in today.done) ...[
                            FollowupDoneCard(
                              task: task,
                              onOpen: () => unawaited(_openLog(context, task)),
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

  /// The server's order, cut into headed groups. A late task stays with the late ones whatever
  /// its reason; a reason this screen does not know yet still shows, under «أخرى».
  List<({String title, Color dot, List<FollowupTask> tasks})> _groups(
    BuildContext context,
    List<FollowupTask> tasks,
  ) {
    final scheme = context.colorScheme;
    const known = {'callback', 'delivered', 'lapsed'};

    List<FollowupTask> onTime(bool Function(FollowupTask) test) => [
      for (final task in tasks)
        if (!task.isLate && test(task)) task,
    ];

    return [
      (
        title: 'متأخرة',
        dot: scheme.error,
        tasks: [
          for (final task in tasks)
            if (task.isLate) task,
        ],
      ),
      (
        title: 'مواعيد متفق عليها',
        dot: scheme.tertiary,
        tasks: onTime((task) => task.reason.key == 'callback'),
      ),
      (
        title: 'بعد الاستلام',
        dot: scheme.primary,
        tasks: onTime((task) => task.reason.key == 'delivered'),
      ),
      (
        title: 'عملاء منقطعون',
        dot: scheme.warn,
        tasks: onTime((task) => task.reason.key == 'lapsed'),
      ),
      (
        title: 'أخرى',
        dot: scheme.outline,
        tasks: onTime((task) => !known.contains(task.reason.key)),
      ),
    ].where((group) => group.tasks.isNotEmpty).toList();
  }
}

/// One tab's list, pull-to-refresh, with its own empty state when there is nothing in it.
class _TabList extends StatelessWidget {
  const _TabList({
    required this.onRefresh,
    required this.empty,
    required this.children,
  });

  final Future<void> Function() onRefresh;
  final Widget empty;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        children: children.isEmpty ? [empty] : children,
      ),
    );
  }
}

/// How far the day has gone: done out of all, a bar, and the three counts as chips.
class _Progress extends StatelessWidget {
  const _Progress({required this.today});

  final FollowupToday today;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final done = today.doneToday;
    final left = today.tasks.length;
    final total = done + left;
    final share = total == 0 ? 0.0 : done / total;
    final date = DateTime.tryParse(today.date);
    final muted = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return FollowupPanel(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (date != null)
                Expanded(child: Text(followupDay(date), style: muted))
              else
                const Spacer(),
              Text('${(share * 100).round()}%', style: muted),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            '$done من $total منجزة',
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: share,
              minHeight: 8.h,
              backgroundColor: scheme.secondaryContainer,
              color: scheme.primary,
            ),
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: [
              FollowupChip(
                label: '$left متبقية',
                tone: (
                  fill: scheme.surfaceContainerHigh,
                  ink: scheme.onSurfaceVariant,
                  solid: scheme.outline,
                ),
              ),
              if (today.lateCount > 0)
                FollowupChip(
                  label: '${today.lateCount} متأخرة',
                  tone: scheme.lateTone,
                ),
              FollowupChip(
                label: '$done منجزة',
                tone: (
                  fill: scheme.paidContainer,
                  ink: scheme.onPaidContainer,
                  solid: scheme.paid,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
