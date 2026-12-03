import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/viewmodel/followup_settings_cubit.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_ui.dart';
import 'package:dayaa/features/root/presentation/widgets/app_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «إعدادات المتابعة» — every number the morning run reads (CUSTOMER-FOLLOWUP-PLAN.md §3).
/// Behind `customer_followups.manage`.
///
/// The numbers are grouped by the question they answer — the daily list, when to call, how long
/// to wait, who keeps a customer — each on a stepper held to the bounds the server accepts, and a
/// tap on the number types it. Nothing is sent until «حفظ»; the bar at the bottom says what has
/// changed. A change applies from the next morning's run; tasks already made are left as they are.
///
/// Moving tasks between employees lives with the employees, on «موظفو المتابعة».
class FollowupSettingsPage extends StatelessWidget {
  const FollowupSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<FollowupSettingsCubit>()..load(),
      child: Scaffold(
        appBar: AppBar(
          leading: AppFrame.menuButtonFor(context),
          title: const Text('إعدادات المتابعة'),
        ),
        body: BlocBuilder<FollowupSettingsCubit, FollowupSettingsState>(
          buildWhen: (previous, current) =>
              previous.runtimeType != current.runtimeType,
          builder: (context, state) => switch (state) {
            FollowupSettingsLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            FollowupSettingsFailure(:final failure) => FollowupRetry(
              message: failure.message,
              onRetry: () =>
                  unawaited(context.read<FollowupSettingsCubit>().load()),
            ),
            FollowupSettingsLoaded(:final settings) => _Form(
              settings: settings,
            ),
          },
        ),
      ),
    );
  }
}

/// One number on the screen: its key on the wire, what it is called, what it means, the short
/// name the save bar uses, its unit, and the bounds the server accepts
/// (`UpdateFollowupSettingsRequest`).
typedef _Field = ({
  String key,
  String label,
  String help,
  String short,
  String unit,
  int min,
  int max,
});

/// The numbers, grouped by the question they answer.
const List<({String title, IconData icon, List<_Field> fields})> _groups = [
  (
    title: 'القائمة اليومية',
    icon: Icons.checklist_rounded,
    fields: [
      (
        key: 'daily_quota',
        label: 'عملاء منقطعون لكل موظف',
        help: 'يومياً. تُضاف المواعيد ومتابعات الاستلام فوقهم.',
        short: 'العملاء المنقطعون يومياً',
        unit: 'عملاء',
        min: 0,
        max: 50,
      ),
      (
        key: 'no_answer_tries',
        label: 'محاولات «لم يرد»',
        help: 'بعدها تُغلق المهمة.',
        short: 'محاولات «لم يرد»',
        unit: 'محاولات',
        min: 1,
        max: 10,
      ),
    ],
  ),
  (
    title: 'متى نتواصل',
    icon: Icons.schedule_rounded,
    fields: [
      (
        key: 'lapsed_days',
        label: 'يُعدّ العميل منقطعاً بعد',
        help: 'أيام بلا طلبية. الطلبيات الملغاة لا تُحسب.',
        short: 'يُعدّ منقطعاً بعد',
        unit: 'يوم',
        min: 7,
        max: 730,
      ),
      (
        key: 'delivered_after_days',
        label: 'متابعة الاستلام بعد',
        help: 'من يوم تسليم الطلبية.',
        short: 'متابعة الاستلام بعد',
        unit: 'يوم',
        min: 0,
        max: 30,
      ),
    ],
  ),
  (
    title: 'فترات الانتظار',
    icon: Icons.hourglass_bottom_rounded,
    fields: [
      (
        key: 'lapsed_cooldown_days',
        label: 'لا تواصل مع المنقطع قبل',
        help: 'من آخر محاولة تواصل.',
        short: 'انتظار المنقطع',
        unit: 'يوم',
        min: 0,
        max: 365,
      ),
      (
        key: 'not_interested_cooldown_days',
        label: 'بعد «غير مهتم» لا تواصل قبل',
        help: '',
        short: 'انتظار «غير مهتم»',
        unit: 'يوم',
        min: 0,
        max: 730,
      ),
      (
        key: 'delivered_cooldown_days',
        label: 'لا متابعة استلام إن تواصلنا خلال',
        help: '',
        short: 'تجاوز متابعة الاستلام',
        unit: 'يوم',
        min: 0,
        max: 60,
      ),
    ],
  ),
  (
    title: 'التوزيع واحتساب الطلبيات',
    icon: Icons.account_tree_outlined,
    fields: [
      (
        key: 'owner_days',
        label: 'يبقى العميل مع موظفه',
        help: 'من تابعه آخر مرة خلال هذه المدة يأخذه.',
        short: 'بقاء العميل مع موظفه',
        unit: 'يوم',
        min: 0,
        max: 365,
      ),
      (
        key: 'order_window_days',
        label: 'تُحسب الطلبية «بعد التواصل» خلال',
        help: 'وهي أيضاً المدة التي يُختار منها الطلب عند «تم إنشاء طلب».',
        short: 'مدة «بعد التواصل»',
        unit: 'يوم',
        min: 1,
        max: 60,
      ),
    ],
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
  /// What the server holds — what «لم يُحفظ» is measured against.
  late Map<String, int> _saved;
  late Set<int> _savedOffDays;

  /// What is on screen.
  late Map<String, int> _values;
  late Set<int> _offDays;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _adopt(widget.settings);
  }

  void _adopt(FollowupSettings settings) {
    _saved = _valuesOf(settings);
    _values = Map.of(_saved);
    _savedOffDays = settings.offDays.toSet();
    _offDays = Set.of(_savedOffDays);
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

  /// The fields whose value differs from the server's, in screen order.
  List<_Field> get _changed => [
    for (final group in _groups)
      for (final field in group.fields)
        if (_values[field.key] != _saved[field.key]) field,
  ];

  bool get _offDaysChanged =>
      _offDays.length != _savedOffDays.length ||
      !_offDays.containsAll(_savedOffDays);

  int get _changeCount => _changed.length + (_offDaysChanged ? 1 : 0);

  void _set(_Field field, int value) =>
      setState(() => _values[field.key] = value.clamp(field.min, field.max));

  Future<void> _type(_Field field) async {
    final typed = await showDialog<int>(
      context: context,
      builder: (_) => _TypeDialog(field: field, value: _values[field.key]!),
    );

    if (typed != null && mounted) _set(field, typed);
  }

  Future<void> _save() async {
    if (_offDays.length >= 7) {
      context.showError('لا بدّ من يوم عمل واحد على الأقل في الأسبوع');

      return;
    }

    // Only what changed (CUSTOMER-FOLLOWUP-API.md): sending the rest would put back, unseen,
    // whatever another manager saved since this screen was opened.
    final values = <String, Object>{
      for (final field in _changed) field.key: _values[field.key]!,
      if (_offDaysChanged) 'off_days': _offDays.toList()..sort(),
    };

    setState(() => _saving = true);
    final cubit = context.read<FollowupSettingsCubit>();
    final failure = await cubit.save(values);
    if (!mounted) return;

    setState(() {
      _saving = false;
      final state = cubit.state;
      if (failure == null && state is FollowupSettingsLoaded) {
        _adopt(state.settings);
      }
    });

    if (failure != null) {
      context.showError(failure.message);
    } else {
      context.showSuccess('تم الحفظ — يُطبَّق من صباح الغد');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
            children: [
              FollowupBanner(
                text:
                    'يُطبَّق التغيير من صباح الغد، ولا يغيّر المهام الموجودة.',
                icon: Icons.info_outline_rounded,
                tone: (
                  fill: scheme.warnContainer,
                  ink: scheme.onWarnContainer,
                  solid: scheme.warn,
                ),
              ),
              for (final group in _groups) ...[
                _GroupTitle(title: group.title, icon: group.icon),
                FollowupPanel(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (index, field) in group.fields.indexed) ...[
                        if (index > 0)
                          Divider(height: 1, color: scheme.followupEdge),
                        _StepperRow(
                          field: field,
                          value: _values[field.key]!,
                          isChanged: _values[field.key] != _saved[field.key],
                          enabled: !_saving,
                          onChanged: (value) => _set(field, value),
                          onType: () => unawaited(_type(field)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const _GroupTitle(
                title: 'أيام العطلة',
                icon: Icons.event_busy_outlined,
              ),
              FollowupPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'لا تُنشأ مهام فيها، والمواعيد التي تقع فيها تنتقل إلى أول يوم عمل بعدها.',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Wrap(
                      spacing: 8.w,
                      runSpacing: 8.h,
                      children: [
                        for (final (day, name) in _weekdays)
                          FilterOptionChip(
                            label: name,
                            isSelected: _offDays.contains(day),
                            isTicked: true,
                            onTap: () => setState(() {
                              if (!_offDays.remove(day)) _offDays.add(day);
                            }),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // The three follow-up texts live with the other customer messages, behind the
              // company settings grant — a shortcut here, because that is where a follow-up
              // manager looks.
              if (sl<Session>().can(AppPermission.viewCompanySettings)) ...[
                SizedBox(height: 20.h),
                FollowupPanel(
                  onTap: () =>
                      unawaited(context.push<Object?>(Routes.customerMessages)),
                  child: Row(
                    children: [
                      Container(
                        width: 40.r,
                        height: 40.r,
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Icon(
                          Icons.sms_outlined,
                          size: 20.sp,
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تعديل رسائل المتابعة',
                              style: context.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'عميل منقطع، بعد الاستلام، موعد متفق عليه — في «نصوص الرسائل».',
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
                ),
              ],
            ],
          ),
        ),
        FollowupBottomBar(
          child: Row(
            children: [
              Expanded(child: _ChangeSummary(form: this)),
              SizedBox(width: 12.w),
              AppButton(
                label: 'حفظ',
                expands: false,
                isLoading: _saving,
                onPressed: _saving || _changeCount == 0 ? null : _save,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// What the save bar says: how many changes are waiting, and the first of them.
class _ChangeSummary extends StatelessWidget {
  const _ChangeSummary({required this.form});

  final _FormState form;

  @override
  Widget build(BuildContext context) {
    final count = form._changeCount;
    final changed = form._changed;
    final muted = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final title = context.textTheme.bodyMedium?.copyWith(
      fontWeight: FontWeight.w800,
    );

    if (count == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('كل الإعدادات محفوظة', style: title),
          Text('عدّل رقماً ليظهر زر الحفظ', style: muted),
        ],
      );
    }

    final first = changed.isEmpty
        ? 'أيام العطلة'
        : '${changed.first.short}: ${form._saved[changed.first.key]} ← '
              '${form._values[changed.first.key]}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count == 1 ? 'تغيير واحد لم يُحفظ' : 'تغييرات لم تُحفظ ($count)',
          style: title,
        ),
        Text(first, style: muted, maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 20.h, 4.w, 8.h),
      child: Row(
        children: [
          Icon(icon, size: 18.sp, color: scheme.primary),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              title,
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One number: what it is on the start side, − value + on the end. The value is a button that
/// opens a field to type it; a changed value is drawn in the primary colour.
class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.field,
    required this.value,
    required this.isChanged,
    required this.enabled,
    required this.onChanged,
    required this.onType,
  });

  final _Field field;
  final int value;
  final bool isChanged;
  final bool enabled;
  final ValueChanged<int> onChanged;
  final VoidCallback onType;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field.label,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (field.help.isNotEmpty)
                  Text(
                    field.help,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          _StepButton(
            icon: Icons.remove_rounded,
            tooltip: 'إنقاص',
            onPressed: enabled && value > field.min
                ? () => onChanged(value - 1)
                : null,
          ),
          Semantics(
            button: true,
            label: '${field.label}: $value ${field.unit}',
            child: InkWell(
              onTap: enabled ? onType : null,
              borderRadius: BorderRadius.circular(10.r),
              child: SizedBox(
                width: 58.w,
                child: Column(
                  children: [
                    Text(
                      '$value',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isChanged ? scheme.primary : null,
                      ),
                    ),
                    Text(
                      field.unit,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            tooltip: 'زيادة',
            onPressed: enabled && value < field.max
                ? () => onChanged(value + 1)
                : null,
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      iconSize: 18.sp,
      icon: Icon(icon),
    );
  }
}

/// Types a number straight in, held to the field's bounds.
class _TypeDialog extends StatefulWidget {
  const _TypeDialog({required this.field, required this.value});

  final _Field field;
  final int value;

  @override
  State<_TypeDialog> createState() => _TypeDialogState();
}

class _TypeDialogState extends State<_TypeDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.value}',
  );
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final field = widget.field;
    final value = int.tryParse(_controller.text.trim());

    if (value == null || value < field.min || value > field.max) {
      setState(() => _error = 'بين ${field.min} و${field.max}');

      return;
    }

    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.field.label),
      content: AppTextField(
        controller: _controller,
        autofocus: true,
        label: widget.field.unit,
        errorText: _error,
        helperText: 'بين ${widget.field.min} و${widget.field.max}',
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        TextButton(onPressed: _submit, child: const Text('تم')),
      ],
    );
  }
}
