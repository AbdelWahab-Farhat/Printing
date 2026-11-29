import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dropdown.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/core/widgets/dismiss_keyboard.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_settings_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «إعدادات المتابعة» — every number the morning run reads (CUSTOMER-FOLLOWUP-PLAN.md §3), and
/// «نقل المهام» for an employee on leave. Behind `customer_followups.manage`.
///
/// A change applies from the next morning's run; tasks already made are left as they are.
class FollowupSettingsPage extends StatelessWidget {
  const FollowupSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FollowupSettingsCubit>()..load(),
      child: DismissKeyboard(
        child: Scaffold(
          appBar: AppBar(title: const Text('إعدادات المتابعة')),
          body: BlocBuilder<FollowupSettingsCubit, FollowupSettingsState>(
            buildWhen: (previous, current) =>
                previous.runtimeType != current.runtimeType,
            builder: (context, state) => switch (state) {
              FollowupSettingsLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
              FollowupSettingsFailure(:final failure) => Center(
                child: Padding(
                  padding: EdgeInsets.all(24.w),
                  child: Text(failure.message, textAlign: TextAlign.center),
                ),
              ),
              FollowupSettingsLoaded(:final settings) => _Form(
                settings: settings,
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// One number on the screen: its key on the wire, what it is called, and what it means.
typedef _Field = ({String key, String label, String help});

const List<_Field> _fields = [
  (
    key: 'daily_quota',
    label: 'عدد العملاء المنقطعين يومياً لكل موظف',
    help: 'المواعيد ومتابعات الاستلام تُضاف فوقه.',
  ),
  (
    key: 'lapsed_days',
    label: 'يُعدّ العميل منقطعاً بعد (يوم بلا طلبية)',
    help: 'الطلبيات الملغاة لا تُحسب.',
  ),
  (
    key: 'delivered_after_days',
    label: 'متابعة الاستلام بعد (يوم)',
    help: 'من يوم تسليم الطلبية.',
  ),
  (
    key: 'lapsed_cooldown_days',
    label: 'لا تواصل مع منقطع قبل (يوم)',
    help: 'من آخر محاولة تواصل.',
  ),
  (
    key: 'not_interested_cooldown_days',
    label: 'بعد «غير مهتم» لا تواصل قبل (يوم)',
    help: '',
  ),
  (
    key: 'delivered_cooldown_days',
    label: 'لا متابعة استلام إن تواصلنا خلال (يوم)',
    help: '',
  ),
  (
    key: 'no_answer_tries',
    label: 'محاولات «لم يرد» قبل إغلاق المهمة',
    help: 'بعدها تُغلق المهمة.',
  ),
  (
    key: 'owner_days',
    label: 'يبقى العميل مع موظفه (يوم)',
    help: 'من تابعه آخر مرة خلال هذه المدة يأخذه.',
  ),
  (
    key: 'order_window_days',
    label: 'تُحسب الطلبية «بعد التواصل» خلال (يوم)',
    help: 'وهي أيضاً المدة التي يُختار منها الطلب عند «تم إنشاء طلب».',
  ),
];

/// ISO weekdays, starting from Saturday as the week is read here.
const List<(int, String)> _weekdays = [
  (6, 'السبت'),
  (7, 'الأحد'),
  (1, 'الاثنين'),
  (2, 'الثلاثاء'),
  (3, 'الأربعاء'),
  (4, 'الخميس'),
  (5, 'الجمعة'),
];

class _Form extends StatefulWidget {
  const _Form({required this.settings});

  final FollowupSettings settings;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final Map<String, TextEditingController> _controllers;
  late Set<int> _offDays;
  bool _saving = false;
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

    final result = await context.read<FollowupSettingsCubit>().openTasksOf(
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

  @override
  void initState() {
    super.initState();
    final values = _valuesOf(widget.settings);
    _controllers = {
      for (final field in _fields)
        field.key: TextEditingController(text: '${values[field.key]}'),
    };
    _offDays = widget.settings.offDays.toSet();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  static Map<String, int> _valuesOf(FollowupSettings s) => {
    'daily_quota': s.dailyQuota,
    'lapsed_days': s.lapsedDays,
    'delivered_after_days': s.deliveredAfterDays,
    'lapsed_cooldown_days': s.lapsedCooldownDays,
    'not_interested_cooldown_days': s.notInterestedCooldownDays,
    'delivered_cooldown_days': s.deliveredCooldownDays,
    'no_answer_tries': s.noAnswerTries,
    'owner_days': s.ownerDays,
    'order_window_days': s.orderWindowDays,
  };

  Future<void> _save() async {
    final values = <String, Object>{};

    for (final field in _fields) {
      final value = int.tryParse(_controllers[field.key]!.text.trim());

      if (value == null) {
        context.showError('اكتب رقماً في «${field.label}»');

        return;
      }

      values[field.key] = value;
    }

    if (_offDays.length >= 7) {
      context.showError('لا بدّ من يوم عمل واحد على الأقل في الأسبوع');

      return;
    }

    values['off_days'] = _offDays.toList()..sort();

    setState(() => _saving = true);
    final failure = await context.read<FollowupSettingsCubit>().save(values);
    if (!mounted) return;
    setState(() => _saving = false);

    if (failure != null) {
      context.showError(failure.message);
    } else {
      context.showSuccess('تم الحفظ — يُطبَّق من صباح الغد');
    }
  }

  Future<void> _move() async {
    final from = _from;
    final to = _to;

    if (from == null || to == null || from.id == to.id || _picked.isEmpty) {
      context.showError('اختر موظفين مختلفين ومهمة واحدة على الأقل');

      return;
    }

    setState(() => _moving = true);
    final (failure, moved) = await context
        .read<FollowupSettingsCubit>()
        .reassignAll(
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
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
      children: [
        Text(
          'التغيير يُطبَّق من صباح الغد، ولا يغيّر المهام الموجودة.',
          style: muted,
        ),
        SizedBox(height: 16.h),
        for (final field in _fields) ...[
          AppTextField(
            controller: _controllers[field.key],
            label: field.label,
            helperText: field.help.isEmpty ? null : field.help,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            enabled: !_saving,
          ),
          SizedBox(height: 12.h),
        ],
        Text('أيام العطلة (لا مهام فيها)', style: context.textTheme.titleSmall),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final (day, name) in _weekdays)
              FilterOptionChip(
                label: name,
                isSelected: _offDays.contains(day),
                onTap: () => setState(() {
                  if (!_offDays.remove(day)) _offDays.add(day);
                }),
              ),
          ],
        ),
        SizedBox(height: 20.h),
        AppButton(
          label: 'حفظ',
          isLoading: _saving,
          onPressed: _saving ? null : _save,
        ),
        // The three follow-up texts live with the other customer messages, behind the company
        // settings grant — a shortcut here, because that is where a follow-up manager looks.
        if (sl<Session>().can(AppPermission.viewCompanySettings)) ...[
          SizedBox(height: 32.h),
          Text(
            'رسائل المتابعة',
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'الرسائل المقترحة (عميل منقطع، بعد الاستلام، موعد متفق عليه) تُعدَّل في «نصوص الرسائل» '
            'مع رسائل الطلبيات — في آخر الشاشة.',
            style: muted,
          ),
          SizedBox(height: 8.h),
          AppButton.tonal(
            label: 'تعديل رسائل المتابعة',
            onPressed: () =>
                unawaited(context.push<Object?>(Routes.customerMessages)),
          ),
        ],
        SizedBox(height: 32.h),
        Text(
          'نقل المهام',
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'اختر الموظف، ثم حدّد المهام التي تنتقل إلى زميل — في إجازة مثلاً. '
          'تنتقل بمواعيدها.',
          style: muted,
        ),
        SizedBox(height: 12.h),
        BlocBuilder<FollowupSettingsCubit, FollowupSettingsState>(
          builder: (context, state) {
            final workers = state is FollowupSettingsLoaded
                ? state.workers
                : const <FollowupWorker>[];

            if (workers.length < 2) {
              return Text(
                'تحتاج موظفَين على الأقل بصلاحية «تنفيذ مهام متابعة العملاء».',
                style: muted,
              );
            }

            return Column(
              children: [
                AppDropdown<FollowupWorker>(
                  items: workers,
                  value: _from,
                  keyOf: (worker) => worker.id,
                  label: 'من',
                  labelOf: (worker) => worker.name,
                  subtitleOf: (worker) => '${worker.openFollowups} مهمة اليوم',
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
                      if (all) _picked.addAll(_tasks!.map((task) => task.id));
                    }),
                  ),
                ],
                SizedBox(height: 12.h),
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
                  subtitleOf: (worker) => '${worker.openFollowups} مهمة اليوم',
                  onChanged: (worker) => setState(() => _to = worker),
                ),
                SizedBox(height: 12.h),
                AppButton.tonal(
                  label: _picked.isEmpty
                      ? 'نقل المهام'
                      : 'نقل المحدد (${_picked.length})',
                  isLoading: _moving,
                  onPressed:
                      _moving || _from == null || _to == null || _picked.isEmpty
                      ? null
                      : _move,
                ),
              ],
            );
          },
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
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final tasks = this.tasks;

    if (isLoading || tasks == null) {
      return const LinearProgressIndicator();
    }

    if (tasks.isEmpty) {
      return Text('لا مهام مفتوحة لهذا الموظف.', style: muted);
    }

    final allPicked = picked.length == tasks.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'المهام المفتوحة (${tasks.length}) — المحدد ${picked.length}',
                style: context.textTheme.titleSmall,
              ),
            ),
            TextButton(
              onPressed: () => onToggleAll(!allPicked),
              child: Text(allPicked ? 'إلغاء التحديد' : 'تحديد الكل'),
            ),
          ],
        ),
        for (final task in tasks)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            value: picked.contains(task.id),
            onChanged: (_) => onToggle(task.id),
            title: Text(task.customerName),
            subtitle: Text(
              [
                task.reason.label,
                if (task.isLate)
                  'متأخرة ${task.daysLate} يوم'
                else
                  AppDates.day(task.dueOn),
              ].join(' · '),
              style: task.isLate
                  ? muted?.copyWith(color: context.colorScheme.error)
                  : muted,
            ),
          ),
      ],
    );
  }
}
