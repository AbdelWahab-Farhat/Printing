import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/presentation/widgets/board_parts.dart';
import 'package:dayaa/features/orders/models/order_payment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
/// Rendered from the list the server sent, in its order, so a state added to the business
/// appears here without an app release. The Arabic travels with the number for the same reason.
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
        const BoardTitle('حالات الدفع'),
        SizedBox(height: 12.h),
        if (cards.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) => BoardCellWidth(
              width: (constraints.maxWidth - 10.w * (cards.length - 1)) / cards.length,
              // Every card as tall as the tallest, so a label that wraps on a small phone does
              // not leave its neighbours short.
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
          _ReviewAndSettleCard(onTap: open),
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

    // **Two of the three are coloured, and only while they count something.** A mark that
    // appears while counting zero is a claim about nothing, and it teaches the reader to stop
    // believing the mark.
    //
    // Red for the debt and green for the settled — «مدفوعة جزئياً» keeps the plain ink, because
    // it is the state in between and colouring all three would leave nothing standing out.
    final counts = payment.count > 0;
    final tone = switch (payment.status) {
      _ when !counts => scheme.onSurface,
      final status when status == PaymentStatus.unpaid.wire => scheme.error,
      final status when status == PaymentStatus.paid.wire => scheme.paid,
      _ => scheme.onSurface,
    };
    final radius = BorderRadius.circular(boardRadius);

    return Semantics(
      button: onTap != null,
      label: '${payment.label}: ${payment.count}',
      excludeSemantics: true,
      child: Material(
        color: scheme.surfaceContainerLowest,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 14.h),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(AppIcons.payment, size: 20.sp, color: tone.withValues(alpha: 0.8)),
                SizedBox(height: 8.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    payment.count.grouped,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: tone,
                    ),
                  ),
                ),
                SizedBox(height: 4.h),
                WordSafeLabel(
                  // The server's own Arabic — this app holds no translation table, and the title
                  // of the screen the card opens can only come from the card that opened it.
                  payment.label,
                  // The card's padding either side and its border.
                  inset: 2 * 8.w + 2,
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «مراجعة وتسوية الدفعات» — a wide row on the payment cards' own surface: an icon, the name,
/// and an arrow forward.
class _ReviewAndSettleCard extends StatelessWidget {
  const _ReviewAndSettleCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final radius = BorderRadius.circular(boardRadius);

    return Semantics(
      button: true,
      label: 'مراجعة وتسوية الدفعات',
      excludeSemantics: true,
      child: Material(
        key: const ValueKey('review-and-settle'),
        color: scheme.surfaceContainerLowest,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: kBoardMinTouch),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
            ),
            child: Row(
              children: [
                Icon(AppIcons.transfer, size: 22.sp, color: scheme.primary),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'مراجعة وتسوية الدفعات',
                    style: context.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                Icon(AppIcons.forward, size: 18.sp, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
