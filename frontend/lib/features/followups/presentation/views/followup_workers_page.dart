import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_workers_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_ui.dart';
import 'package:dayaa/features/root/presentation/widgets/app_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «موظفو المتابعة» — the employees who get a daily list, with today's open, late and done.
///
/// **Not a list anybody edits.** It is everyone holding «تنفيذ مهام متابعة العملاء», through any
/// role: give the role and they are here from their next list, take it away and their open tasks
/// move to the others the next morning. The banner on top says so, and «كيف أضيف موظفاً؟» opens
/// the screens that do it. Tapping a card opens that employee's list for today.
///
/// «نقل مهام بين الموظفين» — for `customer_followups.manage` — sits in the bar at the bottom,
/// next to the people the tasks move between.
class FollowupWorkersPage extends StatelessWidget {
  const FollowupWorkersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FollowupWorkersCubit>()..load(),
      child: const _WorkersView(),
    );
  }
}

class _WorkersView extends StatelessWidget {
  const _WorkersView();

  Future<void> _explainAdding(BuildContext context) async {
    final session = sl<Session>();
    final canRoles = session.can(AppPermission.manageRoles);
    final canUsers = session.can(AppPermission.viewUsers);

    final go = await showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('إضافة موظف للمتابعة'),
        content: const Text(
          'يظهر الموظف هنا تلقائياً حين يحمل دوراً فيه صلاحية '
          '«تنفيذ مهام متابعة العملاء (تظهر له قائمة يومية)».\n\n'
          '١. من «الأدوار والصلاحيات» أنشئ دوراً (مثلاً «متابعة العملاء») وفعّل هذه الصلاحية.\n'
          '٢. من «الموظفون» افتح الموظف وأعطه هذا الدور.\n\n'
          'تظهر له قائمته من أول مرة يفتحها. وإن سُحب الدور تنتقل مهامه المفتوحة لزملائه صباح الغد.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: const Text('حسناً'),
          ),
          if (canRoles)
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(Routes.roles),
              child: const Text('الأدوار'),
            ),
          if (canUsers)
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(Routes.employees),
              child: const Text('الموظفون'),
            ),
        ],
      ),
    );

    if (go == null || !context.mounted) return;

    await context.push<Object?>(go);

    if (context.mounted) await context.read<FollowupWorkersCubit>().load();
  }

  /// Opens [route] and reads the counts again on the way back.
  Future<void> _openThenReload(
    BuildContext context,
    String route, {
    Object? extra,
  }) async {
    final cubit = context.read<FollowupWorkersCubit>();

    await context.push<Object?>(route, extra: extra);

    if (!cubit.isClosed) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FollowupWorkersCubit>();
    final scheme = context.colorScheme;
    final canMove = sl<Session>().can(AppPermission.manageCustomerFollowups);

    return Scaffold(
      appBar: AppBar(
        leading: AppFrame.menuButtonFor(context),
        title: const Text('موظفو المتابعة'),
      ),
      body: BlocBuilder<FollowupWorkersCubit, FollowupWorkersState>(
        builder: (context, state) => switch (state) {
          FollowupWorkersLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          FollowupWorkersFailure(:final failure) => FollowupRetry(
            message: failure.message,
            onRetry: () => unawaited(cubit.load()),
          ),
          FollowupWorkersLoaded(:final workers) => Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                    children: [
                      FollowupBanner(
                        text:
                            'يظهر هنا كل موظف لديه صلاحية «تنفيذ مهام متابعة العملاء»، '
                            'وتُوزَّع عليهم المهام تلقائياً كل صباح.',
                        icon: Icons.info_outline_rounded,
                        tone: (
                          fill: scheme.tertiaryContainer,
                          ink: scheme.onTertiaryContainer,
                          solid: scheme.tertiary,
                        ),
                        action: 'كيف أضيف موظفاً؟',
                        onAction: () => unawaited(_explainAdding(context)),
                      ),
                      SizedBox(height: 16.h),
                      if (workers.isEmpty)
                        const FollowupEmpty(
                          title: 'لا يوجد موظفو متابعة بعد.',
                          subtitle: 'اضغط «كيف أضيف موظفاً؟» لترى كيف.',
                          icon: Icons.group_add_outlined,
                        )
                      else ...[
                        _TodayHeader(workers: workers),
                        SizedBox(height: 8.h),
                        for (final worker in workers) ...[
                          _WorkerCard(
                            worker: worker,
                            onTap: () => unawaited(
                              _openThenReload(
                                context,
                                Routes.followupsOf(worker.id),
                                extra: worker.name,
                              ),
                            ),
                          ),
                          SizedBox(height: 10.h),
                        ],
                        const _Legend(),
                      ],
                    ],
                  ),
                ),
              ),
              if (canMove && workers.length > 1)
                FollowupBottomBar(
                  child: AppButton.outlined(
                    label: 'نقل مهام بين الموظفين',
                    icon: AppIcons.transfer,
                    onPressed: () => unawaited(
                      _openThenReload(context, Routes.followupReassign),
                    ),
                  ),
                ),
            ],
          ),
        },
      ),
    );
  }
}

/// «اليوم» and the team's totals beside it.
class _TodayHeader extends StatelessWidget {
  const _TodayHeader({required this.workers});

  final List<FollowupWorker> workers;

  @override
  Widget build(BuildContext context) {
    var open = 0;
    var done = 0;
    var late = 0;

    for (final worker in workers) {
      open += worker.openFollowups;
      done += worker.doneToday;
      late += worker.lateFollowups;
    }

    return FollowupSectionHeader(
      title: 'اليوم',
      trailing: Text(
        [
          '$open متبقية',
          '$done منجزة',
          if (late > 0) '$late متأخرة',
        ].join(' · '),
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// One employee: name, today's split as one bar — done, late, the rest — and the three counts.
class _WorkerCard extends StatelessWidget {
  const _WorkerCard({required this.worker, required this.onTap});

  final FollowupWorker worker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final late = worker.lateFollowups.clamp(0, worker.openFollowups);
    final onTime = worker.openFollowups - late;
    final total = worker.doneToday + worker.openFollowups;

    return FollowupPanel(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FollowupAvatar(
                name: worker.name,
                size: 44,
                tone: (
                  fill: scheme.secondaryContainer,
                  ink: scheme.onSecondaryContainer,
                  solid: scheme.secondary,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      worker.name,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (worker.employeeCode != null &&
                        worker.employeeCode!.isNotEmpty)
                      Text(
                        worker.employeeCode!,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                AppIcons.forward,
                size: 20.sp,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 8.h,
              width: double.infinity,
              child: total == 0
                  ? ColoredBox(color: scheme.surfaceContainerHigh)
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (worker.doneToday > 0)
                          Expanded(
                            flex: worker.doneToday,
                            child: ColoredBox(color: scheme.paid),
                          ),
                        if (late > 0)
                          Expanded(
                            flex: late,
                            child: ColoredBox(color: scheme.error),
                          ),
                        if (onTime > 0)
                          Expanded(
                            flex: onTime,
                            child: ColoredBox(color: scheme.secondaryContainer),
                          ),
                      ],
                    ),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              _Stat(label: 'متبقية', value: worker.openFollowups),
              SizedBox(width: 8.w),
              _Stat(
                label: 'متأخرة',
                value: worker.lateFollowups,
                color: worker.lateFollowups > 0 ? scheme.error : null,
              ),
              SizedBox(width: 8.w),
              _Stat(
                label: 'منجزة',
                value: worker.doneToday,
                color: worker.doneToday > 0 ? scheme.paid : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});

  final String label;
  final int value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$value',
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            Text(
              label,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the bar's three colours stand for.
class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final style = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    Widget key(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10.r,
          height: 10.r,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
        SizedBox(width: 4.w),
        Text(label, style: style),
      ],
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Wrap(
        spacing: 14.w,
        children: [
          key(scheme.paid, 'منجزة'),
          key(scheme.error, 'متأخرة'),
          key(scheme.secondaryContainer, 'متبقية'),
        ],
      ),
    );
  }
}
