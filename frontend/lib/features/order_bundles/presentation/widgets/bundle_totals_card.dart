import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the bundle's orders cost together, what has been paid, and what is left.
///
/// **Every figure is the string the server summed** — the three are read, never recomputed here,
/// for the reason [OrderMoneyRow] gives: a second answer to one question is one answer too many,
/// and the phone's would be made of doubles.
class BundleTotalsCard extends StatelessWidget {
  const BundleTotalsCard({required this.totals, super.key});

  final OrderBundleTotals totals;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _Cell(label: 'الإجمالي', value: totals.grandTotal),
          ),
          Expanded(
            child: _Cell(label: 'المدفوع', value: totals.paidAmount, tone: scheme.primary),
          ),
          Expanded(
            child: _Cell(label: 'المتبقي', value: totals.remainingAmount, tone: scheme.error),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.value, this.tone});

  final String label;
  final String value;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      children: [
        Text(label, style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        SizedBox(height: 6.h),
        Text(
          value.grouped,
          style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: tone),
        ),
      ],
    );
  }
}
