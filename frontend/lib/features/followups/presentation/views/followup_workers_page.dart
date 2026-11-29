import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_workers_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «موظفو المتابعة» — the employees who get a daily list, with today's open, late and done.
///
/// **Not a list anybody edits.** It is everyone holding «تنفيذ مهام متابعة العملاء», through any
/// role: give the role and they are here from their next list, take it away and their open tasks
/// move to the others the next morning. «إضافة موظف» says so and opens the screen that does it.
/// Tapping a row opens that employee's list for today, where a manager may move a task.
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

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FollowupWorkersCubit>();

    return Scaffold(
      appBar: AppBar(title: const Text('موظفو المتابعة')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(_explainAdding(context)),
        icon: Icon(AppIcons.unassigned),
        label: const Text('إضافة موظف'),
      ),
      body: BlocBuilder<FollowupWorkersCubit, FollowupWorkersState>(
        builder: (context, state) => switch (state) {
          FollowupWorkersLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          FollowupWorkersFailure(:final failure) => Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(failure.message, textAlign: TextAlign.center),
                  SizedBox(height: 12.h),
                  AppButton(
                    label: 'إعادة المحاولة',
                    onPressed: () => unawaited(cubit.load()),
                    expands: false,
                  ),
                ],
              ),
            ),
          ),
          FollowupWorkersLoaded(:final workers) => RefreshIndicator(
            onRefresh: cubit.load,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 96.h),
              children: [
                Text(
                  'كل من يحمل صلاحية «تنفيذ مهام متابعة العملاء» — '
                  'تُوزَّع عليهم المهام تلقائياً كل صباح.',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                SizedBox(height: 12.h),
                if (workers.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 48.h),
                    child: Text(
                      'لا يوجد موظفو متابعة بعد.\nاضغط «إضافة موظف» لترى كيف.',
                      textAlign: TextAlign.center,
                      style: context.textTheme.titleMedium,
                    ),
                  ),
                for (final worker in workers) ...[
                  _WorkerTile(
                    worker: worker,
                    onTap: () async {
                      await context.push<Object?>(
                        Routes.followupsOf(worker.id),
                        extra: worker.name,
                      );
                      await cubit.load();
                    },
                  ),
                  SizedBox(height: 8.h),
                ],
              ],
            ),
          ),
        },
      ),
    );
  }
}

class _WorkerTile extends StatelessWidget {
  const _WorkerTile({required this.worker, required this.onTap});

  final FollowupWorker worker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final muted = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        onTap: onTap,
        title: Text(
          worker.name,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          [
            'المتبقي اليوم: ${worker.openFollowups}',
            'المنجز اليوم: ${worker.doneToday}',
          ].join(' · '),
          style: muted,
        ),
        trailing: worker.lateFollowups > 0
            ? Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  'متأخرة ${worker.lateFollowups}',
                  style: context.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : Icon(AppIcons.forward, size: 18.sp),
      ),
    );
  }
}
