import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «مجموعة G12 · 3 طلبيات» — the bundle an order sits in; a tap opens the bundle.
///
/// The count is said with the app's own [ordersCount] and Latin digits like every figure the
/// app draws. It reads [OrderBundleRef.ordersCount] as the server sent it, so a card in a
/// list may be one write behind the bundle's own page until the list is refreshed.
class BundleChip extends StatelessWidget {
  const BundleChip({required this.ref, this.onTap, super.key});

  final OrderBundleRef ref;

  /// Replaces the default tap (opening the bundle page) — a screen that must re-read after the
  /// trip passes its own.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Material(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.r),
        onTap: onTap ?? () => context.push(Routes.orderBundle(ref.id)).ignore(),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.bundle, size: 16.r, color: scheme.onSecondaryContainer),
              SizedBox(width: 6.w),
              Flexible(
                child: Text(
                  'مجموعة ${ref.code} · ${ordersCount(ref.ordersCount)}',
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.labelMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
