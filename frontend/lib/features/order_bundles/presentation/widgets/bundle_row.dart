import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/text_direction.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_readiness_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One bundle in the list: its code, whose it is, how ready it is and what is still owed.
///
/// `PlaceCard`'s measurements with a third line. Only the icon and the readiness line take the
/// colour of the bundle's state; what is owed keeps its own, so the two are never read as one.
class BundleRow extends StatelessWidget {
  const BundleRow({required this.bundle, required this.onTap, super.key});

  final OrderBundle bundle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final radius = BorderRadius.circular(16.r);
    final tone = bundleTone(bundle.readiness?.state, scheme);
    final small = context.textTheme.labelSmall;

    return Material(
      color: scheme.surfaceContainerLowest,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(width: 1.5, color: scheme.outlineVariant.withValues(alpha: 0.55)),
          ),
          child: Row(
            children: [
              _IconTile(tone: tone),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // The code alone, so a long customer name can never cut it.
                    Text(
                      bundle.code,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    // Isolated: after a Latin name the count would join it, away from its word.
                    Text(
                      [?bundle.customer?.name.isolated, ordersCount(bundle.ordersCount)].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: small?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    if (bundle.readiness case final readiness?) ...[
                      SizedBox(height: 2.h),
                      Text(
                        readiness.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: small?.copyWith(fontWeight: FontWeight.w700, color: tone.text),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              // Shrunk rather than cut when the figure is long: half an amount is a wrong amount.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 150.w),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _Remaining(amount: bundle.totals.remainingAmount),
                ),
              ),
              SizedBox(width: 4.w),
              Icon(AppIcons.forward, size: 18.sp, color: scheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.tone});

  final TonePair tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36.w,
      width: 36.w,
      decoration: BoxDecoration(color: tone.fill, borderRadius: BorderRadius.circular(11.r)),
      child: Icon(AppIcons.bundle, size: 18.sp, color: tone.text),
    );
  }
}

/// «المتبقي 60.00», the server's string as sent: muted when nothing is owed.
class _Remaining extends StatelessWidget {
  const _Remaining({required this.amount});

  final String amount;

  /// Whether the server's decimal string holds any non-zero digit — read without parsing it to
  /// a number, so no float ever touches the money.
  bool get _isOwed => RegExp('[1-9]').hasMatch(amount);

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: _isOwed ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(100.r),
      ),
      child: Text(
        'المتبقي $amount',
        style: context.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: _isOwed ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
