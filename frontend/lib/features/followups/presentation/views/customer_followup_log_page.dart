import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_log_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_order_link.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_outcome_sheet.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_task_card.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «سجل المتابعة» — every contact attempt with one customer: who, when, why, what came of it,
/// the note, and the next date (R6). The customer's notes stay where they were.
///
/// Top to bottom: the customer and the ways to reach them, the next follow-up when one is open,
/// then the attempts as a timeline, newest first, each dot in its answer's colour.
///
/// «تسجيل تواصل» sits in a bar at the bottom and lands on the customer's open task when there is
/// one. The «لا يرغب بالتواصل» switch is for `customer_followups.manage` only — an employee sets it
/// by recording that outcome.
class CustomerFollowupLogPage extends StatelessWidget {
  const CustomerFollowupLogPage({
    required this.customerId,
    this.customerName,
    super.key,
  });

  final int customerId;
  final String? customerName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FollowupLogCubit>(param1: customerId)..load(),
      child: _LogView(customerName: customerName ?? 'العميل'),
    );
  }
}

class _LogView extends StatelessWidget {
  const _LogView({required this.customerName});

  final String customerName;

  Future<void> _record(BuildContext context, FollowupTask? openTask) async {
    final cubit = context.read<FollowupLogCubit>();

    final saved = await showFollowupOutcomeSheet(
      context: context,
      customerName: customerName,
      subtitle: openTask == null
          ? null
          : [
              openTask.reason.label,
              if (openTask.isLate) followupLateLabel(openTask.daysLate),
              if (openTask.phone != null && openTask.phone!.isNotEmpty)
                openTask.phone!,
            ].metaLine,
      reasonKey: openTask?.reason.key,
      loadOrders: cubit.linkableOrders,
      onSubmit: (outcome, note, callbackOn, orderId) => cubit.record(
        outcome,
        note: note,
        callbackOn: callbackOn,
        orderId: orderId,
      ),
    );

    if (saved && context.mounted) context.showSuccess('تم تسجيل التواصل');
  }

  Future<void> _toggleOptOut(BuildContext context, bool optOut) async {
    final failure = await context.read<FollowupLogCubit>().setOptOut(
      optOut: optOut,
    );

    if (!context.mounted) return;

    if (failure != null) {
      context.showError(failure.message);
    } else {
      context.showSuccess(
        optOut ? 'لن تُنشأ له مهام متابعة' : 'عاد العميل إلى قوائم المتابعة',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = sl<Session>();
    final canRecord = session.can(AppPermission.workCustomerFollowups);
    final canSwitch = session.can(AppPermission.manageCustomerFollowups);
    final scheme = context.colorScheme;

    return BlocBuilder<FollowupLogCubit, FollowupLogState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Column(
            children: [
              const Text('سجل المتابعة'),
              Text(
                customerName,
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: canRecord && state is FollowupLogLoaded
            ? FollowupBottomBar(
                child: AppButton(
                  label: 'تسجيل تواصل',
                  onPressed: () =>
                      unawaited(_record(context, state.log.openTask)),
                ),
              )
            : null,
        body: switch (state) {
          FollowupLogLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          FollowupLogFailure(:final failure) => FollowupRetry(
            message: failure.message,
            onRetry: () => unawaited(context.read<FollowupLogCubit>().load()),
          ),
          FollowupLogLoaded(:final log) => RefreshIndicator(
            onRefresh: context.read<FollowupLogCubit>().load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
              children: [
                _CustomerCard(
                  name: customerName,
                  task: log.openTask,
                  optedOut: log.optedOut,
                ),
                if (log.optedOut) ...[
                  SizedBox(height: 12.h),
                  FollowupBanner(
                    text:
                        'العميل لا يرغب بالتواصل التسويقي — لا تُنشأ له مهام متابعة.',
                    icon: followupOutcomeIcon('do_not_contact'),
                    tone: scheme.lateTone,
                  ),
                ],
                if (log.openTask != null) ...[
                  SizedBox(height: 12.h),
                  _NextFollowup(task: log.openTask!),
                ],
                SizedBox(height: 16.h),
                FollowupSectionHeader(
                  title: 'السجل',
                  trailing: log.attempts.isEmpty
                      ? null
                      : Text(
                          followupAttemptsCount(log.attempts.length),
                          style: context.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                ),
                SizedBox(height: 10.h),
                if (log.attempts.isEmpty)
                  const FollowupEmpty(
                    title: 'لم يُسجَّل أي تواصل مع هذا العميل بعد.',
                    icon: Icons.history_toggle_off_rounded,
                  ),
                for (final (index, attempt) in log.attempts.indexed)
                  _TimelineEntry(
                    attempt: attempt,
                    isLast: index == log.attempts.length - 1,
                  ),
                if (canSwitch) ...[
                  SizedBox(height: 16.h),
                  _OptOutSwitch(
                    value: log.optedOut,
                    onChanged: (value) =>
                        unawaited(_toggleOptOut(context, value)),
                  ),
                ],
              ],
            ),
          ),
        },
      ),
    );
  }
}

/// The customer: their initial, name, code and phone, and the ways to reach them when a task is
/// open to read them from.
class _CustomerCard extends StatelessWidget {
  const _CustomerCard({required this.name, required this.optedOut, this.task});

  final String name;
  final FollowupTask? task;
  final bool optedOut;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final task = this.task;
    final meta = [
      if (task?.customerCode != null && task!.customerCode!.isNotEmpty)
        task.customerCode!,
      if (task?.phone != null && task!.phone!.isNotEmpty) task.phone!,
      if (task?.lastOrderAt != null)
        'آخر طلبية ${AppDates.ago(task!.lastOrderAt!)}',
    ];

    return FollowupPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FollowupAvatar(
                name: name,
                size: 48,
                tone: scheme.reasonTone(task?.reason.key ?? ''),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (meta.isNotEmpty)
                      Text(
                        meta.metaLine,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (optedOut)
                FollowupChip(
                  label: 'لا يرغب بالتواصل',
                  tone: scheme.lateTone,
                  dense: true,
                ),
            ],
          ),
          if (task != null) ...[
            SizedBox(height: 12.h),
            FollowupContactBar(task: task),
          ],
        ],
      ),
    );
  }
}

/// The open task: when it is due, why, and whose list it is on.
class _NextFollowup extends StatelessWidget {
  const _NextFollowup({required this.task});

  final FollowupTask task;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final tone = task.isLate ? scheme.lateTone : scheme.reasonTone('callback');
    final isAhead = task.dueOn.isAfter(DateTime.now());

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: tone.fill.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: tone.fill),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isAhead ? 'المتابعة القادمة' : 'مهمة مفتوحة',
            style: context.textTheme.labelMedium?.copyWith(
              color: tone.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Icon(AppIcons.today, size: 20.sp, color: tone.ink),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  followupDay(task.dueOn),
                  style: context.textTheme.titleMedium?.copyWith(
                    color: tone.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (task.assigneeName != null)
                FollowupChip(
                  label: 'مع ${task.assigneeName}',
                  tone: tone,
                  icon: AppIcons.person,
                ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            [
              task.reason.label,
              if (task.isLate) followupLateLabel(task.daysLate),
              if (task.agreedOn != null && task.agreedOn != task.dueOn)
                'اتُّفق على ${followupDay(task.agreedOn!)}',
            ].metaLine,
            style: context.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// One attempt on the timeline: a dot in the answer's colour on a rail, and beside it the
/// answer, when, who, why, the next day, the order and the note.
class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.attempt, required this.isLast});

  final FollowupAttempt attempt;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final tone = scheme.outcomeTone(attempt.outcome.key);
    final note = attempt.note?.trim() ?? '';
    final muted = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20.w,
            child: Column(
              children: [
                SizedBox(height: 6.h),
                Container(
                  width: 12.r,
                  height: 12.r,
                  decoration: BoxDecoration(
                    color: tone.solid,
                    shape: BoxShape.circle,
                    border: Border.all(color: scheme.surface, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: EdgeInsets.only(top: 4.h),
                      color: scheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 4.h : 18.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      FollowupChip(
                        label: attempt.outcome.label,
                        tone: tone,
                        icon: followupOutcomeIcon(attempt.outcome.key),
                      ),
                      const Spacer(),
                      Text(AppDates.stamp(attempt.contactedAt), style: muted),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    [
                      if (attempt.userName != null) attempt.userName!,
                      attempt.reason?.label ?? 'من ملف العميل',
                      if (attempt.callbackOn != null)
                        'التالي: ${followupDay(attempt.callbackOn!)}',
                    ].metaLine,
                    style: muted,
                  ),
                  if (attempt.orderCode != null)
                    FollowupOrderLink(
                      orderId: attempt.orderId,
                      orderCode: attempt.orderCode!,
                    ),
                  if (note.isNotEmpty) ...[
                    SizedBox(height: 4.h),
                    Text(
                      note,
                      style: context.textTheme.bodyMedium?.copyWith(
                        height: 1.6,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptOutSwitch extends StatelessWidget {
  const _OptOutSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return FollowupPanel(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          'لا يرغب بالتواصل',
          style: context.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: const Text('عند تفعيله لا تُنشأ له مهام متابعة'),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
