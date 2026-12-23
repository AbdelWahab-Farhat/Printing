import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_readiness_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «مجموعة G12 · 2/3 جاهزة» — the bundle an order sits in and how ready it is, in the colour of
/// its state; a tap opens the bundle.
///
/// Without readiness, which only an older server leaves out, it is grey and says how many orders
/// the bundle holds.
class BundleChip extends StatelessWidget {
  const BundleChip({required this.ref, this.onTap, super.key});

  final OrderBundleRef ref;

  /// Replaces the default tap (opening the bundle page) — a screen that must re-read after the
  /// trip passes its own.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tone = bundleTone(ref.readiness?.state, context.colorScheme);
    final style = context.textTheme.labelMedium?.copyWith(
      color: tone.text,
      fontWeight: FontWeight.w700,
    );

    return Material(
      color: tone.fill,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: onTap ?? () => context.push(Routes.orderBundle(ref.id)).ignore(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.bundle, size: 16.r, color: tone.text),
              SizedBox(width: 6.w),
              // Separate texts on purpose: in one string «G12 · 2/3» is a single left-to-right
              // run, which draws the count on the wrong side of the code.
              Text('مجموعة ${ref.code}', style: style),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text('·', style: style),
              ),
              Flexible(
                child: Text(
                  ref.readiness?.label ?? ordersCount(ref.ordersCount),
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
