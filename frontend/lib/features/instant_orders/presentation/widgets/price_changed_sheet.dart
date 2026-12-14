import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/instant_orders/models/instant_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «تغير السعر أثناء إنشاء الطلب» — mockup `440265565`; spec §9.
///
/// The server refused the order at the prices the screen showed. Each line whose price changed
/// is listed with the new price beside the old one struck through, and the new total under them.
/// Answers true for «اعتماد السعر الجديد», which sends the order again at those prices, and false
/// or null for «العودة لمراجعة الطلب», which leaves everything typed in place.
Future<bool?> showPriceChangedSheet(BuildContext context, InstantPriceChange change) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => PriceChangedSheet(change: change),
  );
}

class PriceChangedSheet extends StatelessWidget {
  const PriceChangedSheet({required this.change, super.key});

  final InstantPriceChange change;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final changed = change.changed;
    final names = {for (final line in changed) line.productName};

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(AppIcons.priceMoved, color: scheme.warn),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'تغيّر السعر أثناء إنشاء الطلب',
                  style: context.textTheme.titleLarge?.copyWith(
                    color: scheme.warn,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            names.length == 1
                ? 'تم تعديل سعر ${names.single}. يرجى مراجعة القيمة الجديدة قبل تأكيد الطلب.'
                : 'تم تعديل أسعار بعض الأصناف. يرجى مراجعة القيم الجديدة قبل تأكيد الطلب.',
            style: context.textTheme.bodyLarge,
          ),
          for (final line in changed) ...[
            SizedBox(height: 16.h),
            _ChangedLine(line: line, named: names.length > 1 || changed.length > 1),
          ],
          SizedBox(height: 16.h),
          Divider(color: scheme.outlineVariant),
          Row(
            children: [
              Expanded(
                child: Text(
                  'الإجمالي بالسعر الجديد (قبل الخصم)',
                  style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              Text(
                '${change.subtotal.grouped} د.ل',
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          AppButton(label: 'اعتماد السعر الجديد', onPressed: () => Navigator.of(context).pop(true)),
          SizedBox(height: 8.h),
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('العودة لمراجعة الطلب'),
          ),
        ],
      ),
    );
  }
}

class _ChangedLine extends StatelessWidget {
  const _ChangedLine({required this.line, required this.named});

  final InstantPriceChangeLine line;

  /// Whether to say which product and size — needless when one line changed.
  final bool named;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          named ? '${line.productName} — ${line.sizeLabel}' : line.sizeLabel,
          style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 6.h),
        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(
                    'السعر الجديد',
                    style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  Text(
                    '${line.unitPrice.grouped} د.ل',
                    style: context.textTheme.headlineSmall?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            if (line.expectedUnitPrice case final shown?)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      'السعر السابق',
                      style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    Text(
                      '${shown.grouped} د.ل',
                      style: context.textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        decoration: TextDecoration.lineThrough,
                        decorationColor: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
