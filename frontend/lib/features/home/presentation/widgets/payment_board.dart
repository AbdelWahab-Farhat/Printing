import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/widgets/board_palette.dart';
import 'package:dayaa/features/home/presentation/widgets/board_parts.dart';
import 'package:dayaa/features/orders/models/order_payment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Where the money stands, one card per payment state.
///
/// **A second board rather than three more cards on the status one**, because the two axes
/// cross: an order can be finished and unpaid, or paid before it is printed. «كم طلبية لم تُدفع»
/// is unanswerable from the statuses, which is the whole reason the server sends this as its own
/// list.
///
/// **Three cards, not four.** «مدفوعة بالزيادة» arises only from a discount granted after
/// payment; it is a rarity to notice on an order, not a queue anybody works through in the
/// morning — see [PaymentStatus.onTheBoard].
///
/// **Each state wears its own colour** (dashboard.md §5): green paid, amber part-paid, red
/// unpaid, with the same glyph and the word under the count, so colour is never the only
/// signal. The Arabic is the server's.
///
/// **Under the three, «مراجعة وتسوية الدفعات»** across the board's width, for whoever reviews or
/// settles (owner's decision, 2026-10-08).
class PaymentBoard extends StatelessWidget {
  const PaymentBoard({required this.payments, this.onOpen, this.onReviewAndSettle, super.key});

  final List<OrderStatusCount> payments;

  /// Opens the orders behind one card. Null leaves the board readable and inert.
  final ValueChanged<OrderStatusCount>? onOpen;

  /// Opens «مراجعة وتسوية الدفعات». Null for whoever neither reviews nor settles, and then the
  /// row is not drawn.
  final VoidCallback? onReviewAndSettle;

  /// Only the states somebody works a queue of, in the order the filter offers them.
  List<OrderStatusCount> get _cards {
    final wanted = PaymentStatus.onTheBoard.map((status) => status.wire).toList();

    return [for (final wire in wanted) ...payments.where((payment) => payment.status == wire)];
  }

  @override
  Widget build(BuildContext context) {
    final cards = _cards;
    if (cards.isEmpty && onReviewAndSettle == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'حالات الدفع',
          style: context.textTheme.titleLarge?.copyWith(
            // A section heading, 16–18sp (dashboard.md §8).
            fontSize: 18.sp,
            fontWeight: FontWeight.w800,
            color: context.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 12.h),
        if (cards.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) => BoardCellWidth(
              width: (constraints.maxWidth - 10.w * (cards.length - 1)) / cards.length,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, payment) in cards.indexed) ...[
                      if (index > 0) SizedBox(width: 10.w),
                      Expanded(
                        child: _PaymentCard(
                          payment: payment,
                          // A card counting nothing opens a screen saying so, which is a tap that
                          // teaches the reader nothing they did not already see.
                          onTap: onOpen == null || payment.count == 0
                              ? null
                              : () => onOpen!(payment),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        if (onReviewAndSettle case final open?) ...[
          if (cards.isNotEmpty) SizedBox(height: 10.h),
          _ReviewAndSettleRow(onTap: open),
        ],
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.payment, this.onTap});

  final OrderStatusCount payment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final tone = BoardPalette.payment(payment.status, scheme.brightness);

    return Semantics(
      button: onTap != null,
      label: '${payment.label}: ${payment.count}',
      excludeSemantics: true,
      child: Material(
        color: boardCardColor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 14.h),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ToneIconTile(tone: tone, size: 40.r),
                SizedBox(height: 8.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    payment.count.grouped,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: tone.color,
                    ),
                  ),
                ),
                SizedBox(height: 4.h),
                WordSafeLabel(
                  payment.label,
                  // The card's padding either side and its border.
                  inset: 2 * 8.w + 2,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «مراجعة وتسوية الدفعات»: the two-way arrow on the right, the way in on the left.
class _ReviewAndSettleRow extends StatelessWidget {
  const _ReviewAndSettleRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Semantics(
      button: true,
      label: 'مراجعة وتسوية الدفعات',
      excludeSemantics: true,
      child: Material(
        key: const ValueKey('review-and-settle'),
        color: boardCardColor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(12.w, 12.h, 14.w, 12.h),
            child: Row(
              children: [
                ToneIconTile(
                  tone: BoardTone(scheme.primary, LucideIcons.arrowLeftRight),
                  size: 44.r,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'مراجعة وتسوية الدفعات',
                    style: context.textTheme.bodyLarge?.copyWith(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Icon(LucideIcons.chevronLeft, size: 20.r, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
