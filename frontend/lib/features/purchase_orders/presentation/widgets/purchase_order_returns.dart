import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/purchase_orders/models/purchase_order.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart'
    show Currency;
import 'package:dayaa/features/treasury/presentation/widgets/treasury_widgets.dart'
    show withCurrency;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What has gone back to the vendor from this order: one block per return, newest as the server
/// sends them. Draws nothing on an order that has none.
///
/// Money in the return's own figures: the refund in the order's currency, the loss in dinars
/// (it is measured against the layers' cost). The lost value is the server's — the sheet cannot
/// know it before the stock has been drawn.
///
/// [canReverse] is the caller's answer to «may this person undo a return»; left null it reads the
/// session, which is what the order's screen wants and a widget test does not have.
class PurchaseOrderReturnsSection extends StatelessWidget {
  const PurchaseOrderReturnsSection({
    required this.order,
    required this.onReverse,
    this.canReverse,
    super.key,
  });

  final PurchaseOrder order;
  final Future<void> Function(PurchaseOrderReturn) onReverse;
  final bool? canReverse;

  @override
  Widget build(BuildContext context) {
    if (order.returns.isEmpty) return const SizedBox.shrink();

    final allowed =
        canReverse ?? sl<Session>().can(AppPermission.returnPurchaseOrders);

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'المرتجعات',
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          for (final (index, entry) in order.returns.indexed) ...[
            if (index > 0) Divider(height: 24.h),
            if (index == 0) SizedBox(height: 8.h),
            _ReturnBlock(
              entry: entry,
              currency: order.currency,
              onReverse: allowed && !entry.isReversed
                  ? () => onReverse(entry)
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

class _ReturnBlock extends StatelessWidget {
  const _ReturnBlock({
    required this.entry,
    required this.currency,
    required this.onReverse,
  });

  final PurchaseOrderReturn entry;
  final Currency currency;
  final VoidCallback? onReverse;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final muted = context.textTheme.bodySmall?.copyWith(color: scheme.outline);
    final struck = entry.isReversed ? TextDecoration.lineThrough : null;
    final bold = context.textTheme.bodySmall?.copyWith(
      fontWeight: FontWeight.w600,
      decoration: struck,
    );
    final byWhom = entry.recordedByName;
    final lossValue = double.tryParse(entry.lostValue) ?? 0;
    final fundLoss = double.tryParse(entry.fundLostValue ?? '') ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              entry.returnedAt == null
                  ? 'مرتجع'
                  : AppDates.day(entry.returnedAt!),
              style: context.textTheme.bodySmall?.copyWith(decoration: struck),
            ),
            const Spacer(),
            Text(
              withCurrency(entry.refundAmountLabel, currency),
              textDirection: TextDirection.ltr,
              style: bold,
            ),
          ],
        ),
        for (final line in entry.items)
          Text(
            '${line.stockItemName ?? 'مادة #${line.stockItemId}'} × ${groupedDecimal(trimDecimals(line.quantity))}',
            style: context.textTheme.bodySmall?.copyWith(decoration: struck),
          ),
        SizedBox(height: 2.h),
        Text(
          [
            ?entry.refundModeLabel,
            if (lossValue != 0)
              'الخسارة ${withCurrency(groupedDecimal(entry.lostValue), Currency.lyd)}',
            // Its own clause: the figure above also counts the company's own goods.
            if (fundLoss > 0)
              if (entry.lossBorneByLabel case final bearer?)
                'خسارة بضاعة الصندوق على $bearer',
          ].join(' · '),
          style: muted,
        ),
        Text(
          byWhom == null ? entry.reason : '${entry.reason} · $byWhom',
          style: muted,
        ),
        if (entry.isReversed)
          Text('تم التراجع: ${entry.reversalReason ?? ''}', style: muted),
        if (onReverse != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: ValueKey('return-reverse-${entry.id}'),
              onPressed: onReverse,
              icon: Icon(AppIcons.undo, size: 16.sp),
              label: const Text('إلغاء المرتجع'),
            ),
          ),
      ],
    );
  }
}
