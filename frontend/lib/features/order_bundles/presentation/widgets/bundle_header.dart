import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_readiness_pill.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_totals_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Whose bundle it is, how ready it is, its note and its money, in one card.
///
/// The bundle's number is not here: the title bar already says it.
class BundleHeader extends StatelessWidget {
  const BundleHeader({
    required this.bundle,
    required this.onEditNotes,
    this.canEditNotes = false,
    super.key,
  });

  final OrderBundle bundle;

  /// Whether the edit button is drawn at all.
  final bool canEditNotes;

  /// Its tap; null while another move on the bundle is under way, which disables it in place.
  final VoidCallback? onEditNotes;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final notes = bundle.notes;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _Customer(bundle: bundle)),
              if (bundle.readiness case final readiness?) ...[
                SizedBox(width: 8.w),
                BundleReadinessPill(readiness: readiness),
              ],
            ],
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  notes == null || notes.isEmpty ? 'لا ملاحظات' : notes,
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
              if (canEditNotes)
                IconButton(
                  tooltip: 'تعديل الملاحظات',
                  icon: Icon(AppIcons.edit),
                  onPressed: onEditNotes,
                ),
            ],
          ),
          Divider(height: 20.h, color: scheme.outlineVariant),
          BundleTotalsCard(totals: bundle.totals),
        ],
      ),
    );
  }
}

/// The name and the code as separate texts, so an Arabic name and a Latin code never fuse into
/// one run read in the wrong order.
class _Customer extends StatelessWidget {
  const _Customer({required this.bundle});

  final OrderBundle bundle;

  @override
  Widget build(BuildContext context) {
    final customer = bundle.customer;
    final name = context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700);
    final muted = context.textTheme.bodyMedium?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    if (customer == null) return Text('عميل #${bundle.customerId}', style: name);

    return Wrap(
      spacing: 6.w,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(customer.name, style: name),
        Text('·', style: muted),
        Text(customer.code, style: muted),
      ],
    );
  }
}
