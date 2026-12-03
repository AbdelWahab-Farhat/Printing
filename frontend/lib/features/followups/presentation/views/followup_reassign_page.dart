import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dropdown.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_reassign_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «نقل مهام بين الموظفين» — an employee's open tasks onto a colleague, for leave or a heavy day.
/// Behind `customer_followups.manage`; opened from «موظفو المتابعة».
///
/// Pick whose tasks, tick the ones that go, pick who takes them. Nothing is ticked until somebody
/// ticks it, the employee the tasks leave is never offered as the one they go to, and the tasks
/// keep their days.
class FollowupReassignPage extends StatelessWidget {
  const FollowupReassignPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FollowupReassignCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('نقل المهام')),
        body: BlocBuilder<FollowupReassignCubit, FollowupReassignState>(
          buildWhen: (previous, current) =>
              previous.runtimeType != current.runtimeType,
          builder: (context, state) => switch (state) {
            FollowupReassignLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            FollowupReassignFailure(:final failure) => FollowupRetry(
              message: failure.message,
              onRetry: () =>
                  unawaited(context.read<FollowupReassignCubit>().load()),
            ),
            FollowupReassignLoaded() => const _Form(),
          },
        ),
      ),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form();

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  FollowupWorker? _from;
  FollowupWorker? _to;
  bool _moving = false;

  /// The open tasks of [_from], once read; null while nobody is chosen or it is loading.
  List<FollowupTask>? _tasks;
  bool _loadingTasks = false;

  /// The ticked tasks — only these move. Nothing is ticked until somebody ticks it.
  final Set<int> _picked = {};

  /// Reads [worker]'s open tasks and clears the ticks — a new «من» is a new choice.
  Future<void> _chooseFrom(FollowupWorker? worker) async {
    setState(() {
      _from = worker;
      if (_to?.id == worker?.id) _to = null;
      _tasks = null;
      _picked.clear();
      _loadingTasks = worker != null;
    });

    if (worker == null) return;

    final result = await context.read<FollowupReassignCubit>().openTasksOf(
      worker.id,
    );

    // A later choice has replaced this one while it loaded.
    if (!mounted || _from?.id != worker.id) return;

    result.fold(
      (failure) {
        setState(() => _loadingTasks = false);
        context.showError(failure.message);
      },
      (tasks) => setState(() {
        _loadingTasks = false;
        _tasks = tasks;
      }),
    );
  }

  Future<void> _move() async {
    final from = _from;
    final to = _to;

    if (from == null || to == null || from.id == to.id || _picked.isEmpty) {
      context.showError('اختر موظفين مختلفين ومهمة واحدة على الأقل');

      return;
    }

    setState(() => _moving = true);
    final (failure, moved) = await context.read<FollowupReassignCubit>().move(
      fromUserId: from.id,
      toUserId: to.id,
      taskIds: _picked.toList(),
    );
    if (!mounted) return;
    setState(() => _moving = false);

    if (failure != null) {
      context.showError(failure.message);

      return;
    }

    context.showSuccess('تم نقل $moved مهمة إلى ${to.name}');
    // What is left with «من» — read again, ticks cleared.
    await _chooseFrom(from);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return BlocBuilder<FollowupReassignCubit, FollowupReassignState>(
      builder: (context, state) {
        final workers = state is FollowupReassignLoaded
            ? state.workers
            : const <FollowupWorker>[];
        // The counts change after a move: keep the choices pointing at the fresh rows.
        _from = _fresh(workers, _from);
        _to = _fresh(workers, _to);

        if (workers.length < 2) {
          return const FollowupEmpty(
            title: 'لا يوجد من تُنقل إليه المهام',
            subtitle:
                'تحتاج موظفَين على الأقل بصلاحية «تنفيذ مهام متابعة العملاء».',
            icon: Icons.group_off_outlined,
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                children: [
                  FollowupBanner(
                    text:
                        'اختر الموظف، ثم حدّد المهام التي تنتقل إلى زميل — في إجازة مثلاً. '
                        'تنتقل بمواعيدها.',
                    icon: AppIcons.transfer,
                    tone: (
                      fill: scheme.secondaryContainer,
                      ink: scheme.onSecondaryContainer,
                      solid: scheme.secondary,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  const _Step(number: 1, title: 'من'),
                  SizedBox(height: 8.h),
                  AppDropdown<FollowupWorker>(
                    items: workers,
                    value: _from,
                    keyOf: (worker) => worker.id,
                    label: 'من',
                    labelOf: (worker) => worker.name,
                    subtitleOf: (worker) =>
                        '${worker.openFollowups} مهمة اليوم',
                    // Choosing as «من» the one already in «إلى» empties «إلى»: the two are
                    // never the same employee. It also reads her open tasks to tick from.
                    onChanged: (worker) => unawaited(_chooseFrom(worker)),
                  ),
                  if (_from != null) ...[
                    SizedBox(height: 12.h),
                    _TaskPicker(
                      tasks: _tasks,
                      isLoading: _loadingTasks,
                      picked: _picked,
                      onToggle: (id) => setState(() {
                        if (!_picked.remove(id)) _picked.add(id);
                      }),
                      onToggleAll: (all) => setState(() {
                        _picked.clear();
                        if (all) {
                          _picked.addAll(_tasks!.map((task) => task.id));
                        }
                      }),
                    ),
                  ],
                  SizedBox(height: 20.h),
                  const _Step(number: 2, title: 'إلى'),
                  SizedBox(height: 8.h),
                  AppDropdown<FollowupWorker>(
                    // Everyone but the employee the tasks are leaving.
                    items: [
                      for (final worker in workers)
                        if (worker.id != _from?.id) worker,
                    ],
                    value: _to,
                    keyOf: (worker) => worker.id,
                    label: 'إلى',
                    labelOf: (worker) => worker.name,
                    subtitleOf: (worker) =>
                        '${worker.openFollowups} مهمة اليوم',
                    onChanged: (worker) => setState(() => _to = worker),
                  ),
                ],
              ),
            ),
            FollowupBottomBar(
              child: AppButton(
                label: _picked.isEmpty
                    ? 'نقل المهام'
                    : 'نقل المحدد (${_picked.length})',
                icon: AppIcons.transfer,
                isLoading: _moving,
                onPressed:
                    _moving || _from == null || _to == null || _picked.isEmpty
                    ? null
                    : _move,
              ),
            ),
          ],
        );
      },
    );
  }

  static FollowupWorker? _fresh(
    List<FollowupWorker> workers,
    FollowupWorker? chosen,
  ) {
    if (chosen == null) return null;

    for (final worker in workers) {
      if (worker.id == chosen.id) return worker;
    }

    return null;
  }
}

/// A numbered step heading.
class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title});

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Row(
      children: [
        Container(
          width: 24.r,
          height: 24.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: context.textTheme.labelMedium?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          title,
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

/// The open tasks of the employee chosen in «من», each with a tick — late first, callbacks ahead
/// last. Nothing is ticked to start with; «تحديد الكل» ticks every one.
class _TaskPicker extends StatelessWidget {
  const _TaskPicker({
    required this.tasks,
    required this.isLoading,
    required this.picked,
    required this.onToggle,
    required this.onToggleAll,
  });

  final List<FollowupTask>? tasks;
  final bool isLoading;
  final Set<int> picked;
  final ValueChanged<int> onToggle;
  final ValueChanged<bool> onToggleAll;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final muted = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final tasks = this.tasks;

    if (isLoading || tasks == null) {
      return const LinearProgressIndicator();
    }

    if (tasks.isEmpty) {
      return Text('لا مهام مفتوحة لهذا الموظف.', style: muted);
    }

    final allPicked = picked.length == tasks.length;

    return FollowupPanel(
      padding: EdgeInsets.fromLTRB(4.w, 4.h, 4.w, 4.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(start: 10.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'المهام المفتوحة (${tasks.length}) — المحدد ${picked.length}',
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => onToggleAll(!allPicked),
                  child: Text(allPicked ? 'إلغاء التحديد' : 'تحديد الكل'),
                ),
              ],
            ),
          ),
          for (final task in tasks)
            CheckboxListTile(
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              value: picked.contains(task.id),
              onChanged: (_) => onToggle(task.id),
              title: Text(
                task.customerName,
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(
                [
                  task.reason.label,
                  if (task.isLate)
                    followupLateLabel(task.daysLate)
                  else
                    followupDay(task.dueOn),
                ].join(' · '),
                style: task.isLate
                    ? muted?.copyWith(color: scheme.error)
                    : muted,
              ),
            ),
        ],
      ),
    );
  }
}
