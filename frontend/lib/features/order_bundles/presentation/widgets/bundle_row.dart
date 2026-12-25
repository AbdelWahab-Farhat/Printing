import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_readiness_pill.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_readiness_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One bundle in the list: how ready it is, its code, whose it is, and what is still owed.
///
/// Only the ring and the readiness line take the colour of the bundle's state; what is owed keeps
/// its own, so the two are never read as one. The card has no outline: its fill sets it apart.
class BundleRow extends StatelessWidget {
  const BundleRow({required this.bundle, required this.onTap, super.key});

  final OrderBundle bundle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(20.r);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark ? scheme.surfaceContainerLow : scheme.surfaceContainerLowest,
        borderRadius: radius,
        // White on near-white needs an edge; on the dark surface the fill is enough.
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: scheme.shadow.withValues(alpha: 0.05),
              blurRadius: 18.r,
              offset: Offset(0, 6.h),
            ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                BundleReadinessRing(readiness: bundle.readiness),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Title(bundle: bundle),
                      _Standing(bundle: bundle),
                    ],
                  ),
                ),
                SizedBox(width: 10.w),
                // Shrunk rather than cut when the figure is long: half an amount is a wrong one.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 120.w),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _Remaining(totals: bundle.totals),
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

/// The code, then the customer.
///
/// Two texts, so a long name is cut without ever taking the code with it, and a Latin name never
/// joins the code into one left-to-right run.
class _Title extends StatelessWidget {
  const _Title({required this.bundle});

  final OrderBundle bundle;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final style = context.textTheme.titleMedium;

    return Row(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 90.w),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              bundle.code,
              maxLines: 1,
              style: style?.copyWith(fontWeight: FontWeight.w700, color: scheme.onSurface),
            ),
          ),
        ),
        if (bundle.customer case final customer?) ...[
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              customer.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style?.copyWith(fontWeight: FontWeight.w500, color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ],
    );
  }
}

/// «2/3 جاهزة», and the number of orders when that is not the number after the slash.
class _Standing extends StatelessWidget {
  const _Standing({required this.bundle});

  final OrderBundle bundle;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final readiness = bundle.readiness;
    final style = context.textTheme.labelLarge?.copyWith(fontSize: 13);

    return Row(
      children: [
        if (readiness != null)
          Flexible(
            child: Text(
              readiness.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style?.copyWith(
                fontWeight: FontWeight.w600,
                color: bundleTone(readiness.state, scheme).text,
              ),
            ),
          ),
        // A cancelled order is still in the bundle and does not count towards readiness.
        if (readiness == null || readiness.activeCount != bundle.ordersCount)
          Flexible(
            child: Text(
              [if (readiness != null) ' · ', ordersCount(bundle.ordersCount)].join(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

/// What is still owed over its word, or that nothing is. A bundle that costs nothing, being empty
/// or all cancelled, has no money to speak of.
class _Remaining extends StatelessWidget {
  const _Remaining({required this.totals});

  final OrderBundleTotals totals;

  /// Whether the server's decimal string holds any non-zero digit, read without parsing it to a
  /// number, so no float ever touches the money.
  static bool _isSome(String amount) => RegExp('[1-9]').hasMatch(amount);

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final quiet = context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    if (!_isSome(totals.remainingAmount)) {
      return _isSome(totals.grandTotal)
          ? Text('مدفوعة بالكامل', style: quiet)
          : const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          totals.remainingAmount.grouped,
          textDirection: TextDirection.ltr,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
        Text('المتبقي', style: quiet),
      ],
    );
  }
}
