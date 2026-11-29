import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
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
/// Three taps for the common case: pick the answer, «حفظ». The date field shows only for answers
/// that may carry one, and is required with «متابعة لاحقاً». With «تم إنشاء طلب» the customer's
/// recent orders are listed and one may be picked — that is the direct link (D11); leaving it
/// unpicked still records the answer. The sheet saves by itself and stays open on a failure, so
/// nothing typed is lost. Returns true when something was recorded.
Future<bool> showFollowupOutcomeSheet({
  required BuildContext context,
  required String customerName,
  required FollowupOutcomeSubmit onSubmit,
  FollowupOrdersLoader? loadOrders,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _OutcomeSheet(
      customerName: customerName,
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
    this.loadOrders,
  });

  final String customerName;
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
  int? _orderId;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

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

    setState(() => _loadingOrders = true);
    final result = await load();
    if (!mounted) return;

    setState(() {
      _loadingOrders = false;
      _orders = result.fold((_) => const [], (orders) => orders);
    });
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final picked = await showDatePicker(
      context: context,
      initialDate: _callbackOn ?? tomorrow,
      firstDate: tomorrow,
      lastDate: DateTime(now.year + 1, now.month, now.day),
      helpText: 'موعد المتابعة',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _callbackOn = picked;
      _dateError = null;
    });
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

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'نتيجة التواصل مع ${widget.customerName}',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 12.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final option in FollowupOutcome.values)
                    FilterOptionChip(
                      label: option.label,
                      isSelected: option == outcome,
                      onTap: () => _pick(option),
                    ),
                ],
              ),
              if (outcome == FollowupOutcome.noAnswer) ...[
                SizedBox(height: 8.h),
                Text(
                  'تعود المهمة غداً تلقائياً.',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (outcome == FollowupOutcome.doNotContact) ...[
                SizedBox(height: 8.h),
                Text(
                  'لن تُنشأ له مهام متابعة بعد الآن، وتُلغى مواعيده القادمة.',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
                ),
              ],
              if (outcome == FollowupOutcome.orderCreated &&
                  widget.loadOrders != null) ...[
                SizedBox(height: 12.h),
                Text(
                  'أي طلبية؟ (تُحسب لك مباشرة)',
                  style: context.textTheme.titleSmall,
                ),
                SizedBox(height: 4.h),
                if (_loadingOrders)
                  const LinearProgressIndicator()
                else if ((_orders ?? const []).isEmpty)
                  Text(
                    'لا طلبيات حديثة لهذا العميل غير مرتبطة. يمكنك الحفظ بلا ربط.',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                else
                  RadioGroup<int>(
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
                                if (order.placedAt != null)
                                  AppDates.day(order.placedAt!),
                                '${order.grandTotal} د.ل',
                              ].join(' · '),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
              if (outcome != null && outcome.allowsCallback) ...[
                SizedBox(height: 16.h),
                OutlinedButton.icon(
                  onPressed: _isSaving ? null : _pickDate,
                  icon: Icon(AppIcons.today),
                  label: Text(
                    _callbackOn == null
                        ? (outcome.requiresCallback
                              ? 'حدّد موعد المتابعة'
                              : 'موعد متابعة (اختياري)')
                        : 'المتابعة يوم ${AppDates.day(_callbackOn!)}',
                  ),
                ),
                if (_dateError != null)
                  Padding(
                    padding: EdgeInsets.only(top: 4.h),
                    child: Text(
                      _dateError!,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                  ),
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
              SizedBox(height: 12.h),
              AppButton(
                label: 'حفظ',
                isLoading: _isSaving,
                onPressed: outcome == null || _isSaving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
