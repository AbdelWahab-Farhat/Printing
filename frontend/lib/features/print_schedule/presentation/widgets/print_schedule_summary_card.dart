import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The schedule's two progress figures on one card: orders and bags, with the kilos beneath.
///
/// One card rather than one per figure, so the press engineer reads the state of the whole
/// job in a glance. The percentages are the server's; nothing is recomputed.
class PrintScheduleSummaryCard extends StatelessWidget {
  const PrintScheduleSummaryCard({required this.figures, super.key});

  final PrintScheduleFigures figures;

  @override
  Widget build(BuildContext context) {
    final hasKilos = thousandths(figures.kilosTotal) > BigInt.zero;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${figures.ordersTotal.grouped} طلبيات · ${figures.bagsTotal.grouped} كيس',
              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 14.h),
            PrintScheduleFigureBar(
              title: 'الطلبات',
              percent: figures.ordersPercent,
              detail:
                  '${figures.ordersCompleted.grouped} مكتملة · '
                  '${figures.ordersRemaining.grouped} متبقية',
            ),
            SizedBox(height: 12.h),
            PrintScheduleFigureBar(
              title: 'الأكياس',
              percent: figures.bagsPercent,
              detail:
                  '${figures.bagsPrinted.grouped} مطبوع · ${figures.bagsRemaining.grouped} متبقٍ',
            ),
            if (hasKilos) ...[
              SizedBox(height: 12.h),
              Text(
                '+ ${figures.kilosTotal.grouped} كغ (${figures.kilosPrinted.grouped} كغ مطبوع)',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One titled progress bar. Public so the home card draws the same bar without its detail line.
class PrintScheduleFigureBar extends StatelessWidget {
  const PrintScheduleFigureBar({
    required this.title,
    required this.percent,
    this.detail,
    super.key,
  });

  final String title;
  final double percent;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$title ${percentLabel(percent)}',
          style: context.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: LinearProgressIndicator(
            value: percent.clamp(0, 100) / 100,
            minHeight: 8.h,
            backgroundColor: scheme.surfaceContainerHighest,
            color: scheme.primary,
          ),
        ),
        if (detail case final detail?) ...[
          SizedBox(height: 4.h),
          Text(
            detail,
            style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
