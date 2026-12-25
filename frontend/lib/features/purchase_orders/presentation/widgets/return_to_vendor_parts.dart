import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order_returnables.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The pieces «إرجاع للمورد» is built from. They draw and report; the page decides.

/// What a quantity or an amount may be typed with: either set of digits, either decimal mark.
final returnFigureInput = FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹.,٫]'));

/// What is wrong with [typed] as a quantity of [line], or null. Empty is fine: that line stays.
String? returnQuantityError(ReturnableLine line, String typed) {
  final text = Validators.toWesternDigits(typed.trim()).replaceAll(',', '.');
  if (text.isEmpty) return null;

  final quantity = double.tryParse(text);
  if (quantity == null) return 'الكمية غير صحيحة';
  if (quantity > (double.tryParse(line.returnableQuantity) ?? 0)) {
    return 'أكثر من المتاح للإرجاع (${trimDecimals(line.returnableQuantity)})';
  }

  return null;
}

/// One line of the order: its name, how many go back, and out of how many.
///
/// «من ٣٠ كجم» is pressed to give back all of it. An older deal's line has no box and says why;
/// the fund's says where its money goes. What is wrong with the quantity is printed under the
/// whole row, because the box is too narrow for a sentence.
class ReturnLineRow extends StatelessWidget {
  const ReturnLineRow({
    required this.line,
    required this.item,
    required this.controller,
    required this.onChanged,
    super.key,
  });

  final ReturnableLine line;
  final PurchaseOrderItem? item;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final title = item?.title ?? 'مادة #${line.stockItemId}';
    final available = groupedDecimal(line.returnableQuantity);
    final note = line.isFunded
        ? 'ممول من صفقة مستثمر، لا يُرجَع'
        : line.isFundLine
        ? 'بضاعة الصندوق، والمبلغ يعود له'
        : null;
    final error = line.isFunded ? null : returnQuantityError(line, controller.text);

    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: line.isFunded ? scheme.outline : null,
                      ),
                    ),
                    if (note != null)
                      Text(
                        note,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: line.isFunded ? scheme.outline : scheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
              if (!line.isFunded) ...[
                SizedBox(width: 12.w),
                SizedBox(
                  width: 88.w,
                  child: Semantics(
                    label: 'الكمية المرجعة من $title',
                    child: AppTextField(
                      key: Key('return-line-${line.purchaseOrderItemId}'),
                      controller: controller,
                      hint: '0',
                      textAlign: TextAlign.center,
                      isInvalid: error != null,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [returnFigureInput],
                      onChanged: (_) => onChanged(),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                SizedBox(
                  width: 84.w,
                  child: Tooltip(
                    message: 'إرجاع كل المتاح',
                    child: TextButton(
                      key: Key('return-all-${line.purchaseOrderItemId}'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        alignment: AlignmentDirectional.centerStart,
                        foregroundColor: scheme.onSurfaceVariant,
                        textStyle: context.textTheme.bodyMedium,
                      ),
                      onPressed: () {
                        controller.text = trimDecimals(line.returnableQuantity);
                        onChanged();
                      },
                      child: Text('من ${item?.lineUnit.amount(available) ?? available}'),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (error != null) ...[
            SizedBox(height: 6.h),
            Text(error, style: context.textTheme.bodySmall?.copyWith(color: scheme.error)),
          ],
        ],
      ),
    );
  }
}

/// «يردّ المورد»: one figure at the purchase price, and the two ways to change it.
///
/// [costShare] is null on a bill with no costs to share: the switch would move nothing. A typed
/// amount replaces the figure with [customField].
class ReturnRefundCard extends StatelessWidget {
  const ReturnRefundCard({
    required this.amount,
    required this.isCustom,
    required this.onCustomToggled,
    required this.customField,
    required this.withCostShare,
    required this.onCostShareChanged,
    this.costShare,
    this.capNote,
    this.unbilledNote,
    super.key,
  });

  final String amount;
  final bool isCustom;
  final VoidCallback onCustomToggled;
  final Widget customField;

  final String? costShare;
  final bool withCostShare;
  final ValueChanged<bool> onCostShareChanged;

  /// Said in place of «بسعر الشراء» when the vendor's bill has less than that left.
  final String? capNote;

  /// Said when some of the units came beyond the vendor's bill, so they bring nothing back.
  final String? unbilledNote;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final muted = context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    // A `Material`, not a coloured box: the switch below draws its ink on it.
    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16.r),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'يردّ المورد',
                    style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
                TextButton(
                  key: const Key('return-mode-custom'),
                  onPressed: onCustomToggled,
                  child: Text(isCustom ? 'العودة لسعر الشراء' : 'مبلغ آخر'),
                ),
              ],
            ),
            if (isCustom)
              customField
            else ...[
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  amount,
                  key: const Key('return-refund'),
                  style: context.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              if (capNote case final note?)
                Text(
                  note,
                  key: const Key('return-cap-note'),
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.warn),
                )
              else
                Text('بسعر الشراء', style: muted),
              if (unbilledNote case final note?)
                Text(
                  note,
                  key: const Key('return-unbilled-note'),
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.warn),
                ),
              if (costShare case final share?) ...[
                SizedBox(height: 8.h),
                Divider(height: 1.h),
                SwitchListTile(
                  key: const Key('return-mode-with_cost_share'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'مع حصته من تكاليف الفاتورة، $share',
                    style: context.textTheme.bodyMedium,
                  ),
                  value: withCostShare,
                  onChanged: onCostShareChanged,
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// A question with two answers, both in sight.
class ReturnChoice<T extends Object> extends StatelessWidget {
  const ReturnChoice({
    required this.question,
    required this.options,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final String question;

  /// The value, its label, and the key a test finds it by.
  final List<(T value, String label, String key)> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReturnSectionTitle(question),
        SizedBox(height: 8.h),
        SegmentedButton<T>(
          segments: [
            for (final (value, label, key) in options)
              ButtonSegment(
                value: value,
                label: Text(label, key: Key(key), textAlign: TextAlign.center),
              ),
          ],
          selected: {selected},
          showSelectedIcon: false,
          expandedInsets: EdgeInsets.zero,
          onSelectionChanged: (choice) => onChanged(choice.first),
        ),
      ],
    );
  }
}

class ReturnSectionTitle extends StatelessWidget {
  const ReturnSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700));
  }
}

/// Why the server said no, as it said it.
class ReturnRefusal extends StatelessWidget {
  const ReturnRefusal({required this.failure, super.key});

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      key: const Key('return-refusal'),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(AppIcons.error, size: 16.sp, color: scheme.onErrorContainer),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  failure.message,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (failure.details case final details?) ...[
                  SizedBox(height: 4.h),
                  Text(
                    details,
                    style: context.textTheme.bodySmall?.copyWith(color: scheme.onErrorContainer),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
