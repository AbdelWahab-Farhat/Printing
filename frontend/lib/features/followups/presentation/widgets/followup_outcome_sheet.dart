import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Saves one outcome. Returns the failure to show, or null when it was recorded.
typedef FollowupOutcomeSubmit =
    Future<Failure?> Function(
      FollowupOutcome outcome,
      String? note,
      DateTime? callbackOn,
      int? orderId,
    );

/// Reads the orders «تم إنشاء طلب» may name.
typedef FollowupOrdersLoader =
    Future<Either<Failure, List<FollowupLinkableOrder>>> Function();

/// «تسجيل النتيجة» — seven answers, an optional note, and a next contact day when one was agreed.
///
/// Two taps for the common case: pick the answer, «حفظ النتيجة». The six everyday answers are a
/// grid of tiles in their colours; «لا يرغب بالتواصل» sits apart under them, because it cancels
/// every task the customer has and must not be one slip away from «مهتم».
///
/// The day shows only for answers that may carry one, and is required with «متابعة لاحقاً»;
/// «غداً», «بعد 3 أيام» and «بعد أسبوع» cover most of it without opening a calendar. With
/// «تم إنشاء طلب» the customer's recent orders are listed and one may be picked — that is the
/// direct link (D11); leaving it unpicked still records the answer. The sheet saves by itself and
/// stays open on a failure, so nothing typed is lost. Returns true when something was recorded.
///
/// [subtitle] says who is on the line — the reason, how late, the phone; [reasonKey] colours the
/// avatar the way the task card does.
Future<bool> showFollowupOutcomeSheet({
  required BuildContext context,
  required String customerName,
  required FollowupOutcomeSubmit onSubmit,
  FollowupOrdersLoader? loadOrders,
  String? subtitle,
  String? reasonKey,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _OutcomeSheet(
      customerName: customerName,
      subtitle: subtitle,
      reasonKey: reasonKey,
      onSubmit: onSubmit,
      loadOrders: loadOrders,
    ),
  );

  return saved ?? false;
}

class _OutcomeSheet extends StatefulWidget {
  const _OutcomeSheet({
    required this.customerName,
    required this.onSubmit,
    this.subtitle,
    this.reasonKey,
    this.loadOrders,
  });

  final String customerName;
  final String? subtitle;
  final String? reasonKey;
  final FollowupOutcomeSubmit onSubmit;
  final FollowupOrdersLoader? loadOrders;

  @override
  State<_OutcomeSheet> createState() => _OutcomeSheetState();
}

class _OutcomeSheetState extends State<_OutcomeSheet> {
  // Owned and disposed here, not by whoever opened the sheet: the exit animation still draws the
  // field after `showModalBottomSheet` returns.
  final _note = TextEditingController();

  FollowupOutcome? _outcome;
  DateTime? _callbackOn;
  bool _isSaving = false;
  String? _dateError;

  /// Null until «تم إنشاء طلب» is first picked; then the customer's linkable orders.
  List<FollowupLinkableOrder>? _orders;
  bool _loadingOrders = false;

  /// Why the orders could not be read — shown with a retry, never as «no orders»: saving
  /// unlinked on a dropped connection would lose the direct credit (D11).
  String? _ordersError;
  int? _orderId;

  /// The quick days, counted from today: tomorrow, in three days, in a week.
  static const List<(int, String)> _quickDays = [
    (1, 'غداً'),
    (3, 'بعد 3 أيام'),
    (7, 'بعد أسبوع'),
  ];

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  DateTime get _today {
    final now = DateTime.now();

    return DateTime(now.year, now.month, now.day);
  }

  DateTime _inDays(int days) =>
      DateTime(_today.year, _today.month, _today.day + days);

  void _pick(FollowupOutcome outcome) {
    setState(() {
      _outcome = outcome;
      _dateError = null;
      if (!outcome.allowsCallback) _callbackOn = null;
      if (outcome != FollowupOutcome.orderCreated) _orderId = null;
    });

    if (outcome == FollowupOutcome.orderCreated && _orders == null) {
      unawaited(_fetchOrders());
    }
  }

  Future<void> _fetchOrders() async {
    final load = widget.loadOrders;
    if (load == null) return;

    setState(() {
      _loadingOrders = true;
      _ordersError = null;
    });
    final result = await load();
    if (!mounted) return;

    setState(() {
      _loadingOrders = false;
      result.fold(
        (failure) => _ordersError = failure.message,
        (orders) => _orders = orders,
      );
    });
  }

  void _setDay(DateTime day) => setState(() {
    _callbackOn = day;
    _dateError = null;
  });

  Future<void> _pickDate() async {
    final tomorrow = _inDays(1);
    final picked = await showDatePicker(
      context: context,
      initialDate: _callbackOn ?? tomorrow,
      firstDate: tomorrow,
      // The server's limit is 365 days ahead, not the same date next year (a leap day apart).
      lastDate: _inDays(365),
      helpText: 'موعد المتابعة',
    );

    if (picked == null || !mounted) return;

    _setDay(picked);
  }

  Future<void> _save() async {
    final outcome = _outcome;

    if (outcome == null || _isSaving) return;

    if (outcome.requiresCallback && _callbackOn == null) {
      setState(() => _dateError = 'حدّد موعد المتابعة');

      return;
    }

    setState(() => _isSaving = true);

    final failure = await widget.onSubmit(
      outcome,
      _note.text,
      outcome.allowsCallback ? _callbackOn : null,
      outcome == FollowupOutcome.orderCreated ? _orderId : null,
    );

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (failure != null) {
      context.showError(failure.message);

      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final outcome = _outcome;
    final scheme = context.colorScheme;
    final everyday = [
      for (final option in FollowupOutcome.values)
        if (option != FollowupOutcome.doNotContact) option,
    ];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 12.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(
                    name: widget.customerName,
                    subtitle: widget.subtitle,
                    tone: scheme.reasonTone(widget.reasonKey ?? ''),
                  ),
                  SizedBox(height: 16.h),
                  const _Label('ماذا حدث؟'),
                  SizedBox(height: 8.h),
                  for (var row = 0; row < everyday.length; row += 2) ...[
                    Row(
                      children: [
                        for (final option in everyday.skip(row).take(2)) ...[
                          Expanded(
                            child: _OutcomeTile(
                              outcome: option,
                              isSelected: option == outcome,
                              onTap: _isSaving ? null : () => _pick(option),
                            ),
                          ),
                          if (option != everyday.skip(row).take(2).last)
                            SizedBox(width: 8.w),
                        ],
                      ],
                    ),
                    SizedBox(height: 8.h),
                  ],
                  _OptOutTile(
                    isSelected: outcome == FollowupOutcome.doNotContact,
                    onTap: _isSaving
                        ? null
                        : () => _pick(FollowupOutcome.doNotContact),
                  ),
                  if (outcome == FollowupOutcome.noAnswer)
                    _Hint(
                      text: 'تعود المهمة غداً تلقائياً.',
                      color: scheme.onSurfaceVariant,
                    ),
                  if (outcome == FollowupOutcome.doNotContact)
                    _Hint(
                      text:
                          'لن تُنشأ له مهام متابعة بعد الآن، وتُلغى مواعيده القادمة.',
                      color: scheme.error,
                    ),
                  if (outcome == FollowupOutcome.orderCreated &&
                      widget.loadOrders != null) ...[
                    SizedBox(height: 16.h),
                    const _Label('أي طلبية؟ (تُحسب لك مباشرة)'),
                    SizedBox(height: 4.h),
                    _orderPicker(context),
                  ],
                  if (outcome != null && outcome.allowsCallback) ...[
                    SizedBox(height: 16.h),
                    _Label(
                      outcome.requiresCallback
                          ? 'موعد المتابعة'
                          : 'موعد المتابعة (اختياري)',
                      isRequired: outcome.requiresCallback,
                    ),
                    SizedBox(height: 8.h),
                    _dayPicker(context),
                  ],
                  SizedBox(height: 16.h),
                  AppTextField(
                    controller: _note,
                    label: 'ملاحظة (اختياري)',
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    minLines: 2,
                    maxLines: 5,
                    maxLength: 2000,
                    enabled: !_isSaving,
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 12.h),
              child: AppButton(
                label: 'حفظ النتيجة',
                isLoading: _isSaving,
                onPressed: outcome == null || _isSaving ? null : _save,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderPicker(BuildContext context) {
    final scheme = context.colorScheme;

    if (_loadingOrders) return const LinearProgressIndicator();

    final error = _ordersError;
    if (error != null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              error,
              style: context.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ),
          TextButton(
            onPressed: () => unawaited(_fetchOrders()),
            child: const Text('إعادة المحاولة'),
          ),
        ],
      );
    }

    if ((_orders ?? const []).isEmpty) {
      return Text(
        'لا طلبيات حديثة لهذا العميل غير مرتبطة. يمكنك الحفظ بلا ربط.',
        style: context.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      );
    }

    return RadioGroup<int>(
      groupValue: _orderId,
      onChanged: (id) => setState(() => _orderId = id),
      child: Column(
        children: [
          for (final order in _orders!)
            RadioListTile<int>(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: order.id,
              title: Text('${order.code} — ${order.statusLabel}'),
              subtitle: Text(
                [
                  if (order.placedAt != null) AppDates.day(order.placedAt!),
                  '${groupedDecimal(order.grandTotal)} د.ل',
                ].join(' · '),
              ),
            ),
        ],
      ),
    );
  }

  Widget _dayPicker(BuildContext context) {
    final scheme = context.colorScheme;
    final picked = _callbackOn;
    final isQuick = _quickDays.any((day) => _inDays(day.$1) == picked);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final (days, label) in _quickDays)
              FilterOptionChip(
                label: label,
                isSelected: picked == _inDays(days),
                onTap: () => _setDay(_inDays(days)),
              ),
            FilterOptionChip(
              label: picked != null && !isQuick
                  ? followupDay(picked)
                  : 'تاريخ آخر',
              isSelected: picked != null && !isQuick,
              onTap: () => unawaited(_pickDate()),
            ),
          ],
        ),
        if (picked != null)
          Padding(
            padding: EdgeInsets.only(top: 8.h),
            child: Row(
              children: [
                Icon(AppIcons.today, size: 16.sp, color: scheme.primary),
                SizedBox(width: 6.w),
                Text(
                  'المتابعة يوم ${followupDay(picked)}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        if (_dateError != null)
          Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Text(
              _dateError!,
              style: context.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ),
      ],
    );
  }
}

/// Who the answer is about: their initial, the title, and the line under it.
class _Header extends StatelessWidget {
  const _Header({required this.name, required this.tone, this.subtitle});

  final String name;
  final String? subtitle;
  final FollowupTone tone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FollowupAvatar(name: name, tone: tone, size: 44),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'نتيجة التواصل مع $name',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.isRequired = false});

  final String text;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final style = context.textTheme.labelLarge?.copyWith(
      color: scheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
    );

    return Text.rich(
      TextSpan(
        text: text,
        children: [
          if (isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(color: scheme.error),
            ),
        ],
      ),
      style: style,
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 8.h),
      child: Text(
        text,
        style: context.textTheme.bodySmall?.copyWith(color: color),
      ),
    );
  }
}

/// One everyday answer: its icon on its colour, and its name. Picked, it takes the primary edge.
class _OutcomeTile extends StatelessWidget {
  const _OutcomeTile({
    required this.outcome,
    required this.isSelected,
    required this.onTap,
  });

  final FollowupOutcome outcome;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final tone = scheme.outcomeTone(outcome.wire);
    final radius = BorderRadius.circular(14.r);

    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected
            ? scheme.secondaryContainer
            : scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: isSelected ? scheme.primary : scheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: 52.h,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w),
              child: Row(
                children: [
                  Container(
                    width: 30.r,
                    height: 30.r,
                    decoration: BoxDecoration(
                      color: tone.fill,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      followupOutcomeIcon(outcome.wire),
                      size: 16.sp,
                      color: tone.ink,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      outcome.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? scheme.onSecondaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// «لا يرغب بالتواصل», apart from the rest and drawn in the error colour: it stops every task the
/// customer has.
class _OptOutTile extends StatelessWidget {
  const _OptOutTile({required this.isSelected, required this.onTap});

  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final radius = BorderRadius.circular(14.r);
    const outcome = FollowupOutcome.doNotContact;

    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected ? scheme.errorContainer : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: isSelected
                ? scheme.error
                : scheme.error.withValues(alpha: 0.5),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            height: 46.h,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: Row(
                children: [
                  Icon(
                    followupOutcomeIcon(outcome.wire),
                    size: 18.sp,
                    color: scheme.error,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      outcome.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? scheme.onErrorContainer
                            : scheme.error,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'يوقف كل مهامه',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: isSelected
                          ? scheme.onErrorContainer
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
