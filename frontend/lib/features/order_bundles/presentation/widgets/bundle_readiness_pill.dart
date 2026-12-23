import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/order_bundles/models/bundle_readiness.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The only place a bundle's state becomes a colour. Null is an answer without readiness, which
/// an older server sends.
TonePair bundleTone(BundleState? state, ColorScheme scheme) => switch (state) {
  BundleState.partiallyReady => scheme.bundleYellow,
  BundleState.ready => scheme.bundleGreen,
  BundleState.delivered => scheme.bundleBlue,
  BundleState.notReady ||
  BundleState.empty ||
  BundleState.allCancelled ||
  BundleState.unknown ||
  null => scheme.bundleGrey,
};

/// «2/3 جاهزة» on the colour of the bundle's state, for a place that already names the bundle.
class BundleReadinessPill extends StatelessWidget {
  const BundleReadinessPill({required this.readiness, super.key});

  final BundleReadiness readiness;

  @override
  Widget build(BuildContext context) {
    final tone = bundleTone(readiness.state, context.colorScheme);

    return DecoratedBox(
      decoration: BoxDecoration(color: tone.fill, borderRadius: BorderRadius.circular(20.r)),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        child: Text(
          readiness.label,
          style: context.textTheme.labelMedium?.copyWith(
            color: tone.text,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
