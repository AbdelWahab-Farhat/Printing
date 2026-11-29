import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_log_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_order_link.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_outcome_sheet.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_task_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «سجل المتابعة» — every contact attempt with one customer: who, when, why, what came of it,
/// the note, and the next date (R6). The customer's notes stay where they were.
///
/// «تسجيل تواصل» records from here; it lands on the customer's open task when there is one.
/// The «لا يرغب بالتواصل» switch is for `customer_followups.manage` only — an employee sets it by
/// recording that outcome.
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

  Future<void> _record(BuildContext context) async {
    final cubit = context.read<FollowupLogCubit>();

    final saved = await showFollowupOutcomeSheet(
      context: context,
      customerName: customerName,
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

    return Scaffold(
      appBar: AppBar(title: Text('سجل المتابعة — $customerName')),
      body: BlocBuilder<FollowupLogCubit, FollowupLogState>(
        builder: (context, state) => switch (state) {
          FollowupLogLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          FollowupLogFailure(:final failure) => Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Text(failure.message, textAlign: TextAlign.center),
            ),
          ),
          FollowupLogLoaded(:final log) => RefreshIndicator(
            onRefresh: context.read<FollowupLogCubit>().load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
              children: [
                if (log.optedOut)
                  Padding(
                    padding: EdgeInsets.only(bottom: 12.h),
                    child: Text(
                      'العميل لا يرغب بالتواصل التسويقي — لا تُنشأ له مهام متابعة.',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: context.colorScheme.error,
                      ),
                    ),
                  ),
                if (canSwitch)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('لا يرغب بالتواصل'),
                    value: log.optedOut,
                    onChanged: (value) =>
                        unawaited(_toggleOptOut(context, value)),
                  ),
                if (canRecord) ...[
                  AppButton(
                    label: 'تسجيل تواصل',
                    onPressed: () => unawaited(_record(context)),
                  ),
                  SizedBox(height: 16.h),
                ],
                if (log.openTask != null) ...[
                  Text(
                    log.openTask!.dueOn.isAfter(DateTime.now())
                        ? 'المتابعة القادمة'
                        : 'مهمة مفتوحة',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  _OpenTask(task: log.openTask!),
                  SizedBox(height: 16.h),
                ],
                Text(
                  'السجل',
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                if (log.attempts.isEmpty)
                  Text(
                    'لم يُسجَّل أي تواصل مع هذا العميل بعد.',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                for (final attempt in log.attempts)
                  _AttemptTile(attempt: attempt),
              ],
            ),
          ),
        },
      ),
    );
  }
}

class _OpenTask extends StatelessWidget {
  const _OpenTask({required this.task});

  final FollowupTask task;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(14.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${task.reason.label} — ${AppDates.day(task.dueOn)}'
              '${task.assigneeName == null ? '' : ' — ${task.assigneeName}'}',
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 10.h),
            FollowupContactBar(task: task),
          ],
        ),
      ),
    );
  }
}

class _AttemptTile extends StatelessWidget {
  const _AttemptTile({required this.attempt});

  final FollowupAttempt attempt;

  @override
  Widget build(BuildContext context) {
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final note = attempt.note;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  attempt.outcome.label,
                  style: context.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(AppDates.stamp(attempt.contactedAt), style: muted),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            [
              attempt.reason?.label ?? 'من ملف العميل',
              if (attempt.userName != null) attempt.userName!,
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
          if (note != null && note.trim().isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(note, style: context.textTheme.bodyMedium),
          ],
          const Divider(),
        ],
      ),
    );
  }
}
