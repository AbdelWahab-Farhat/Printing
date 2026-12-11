import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the sheet answered: an existing bundle, or «مجموعة جديدة» ([bundleId] null).
class PickedBundle {
  const PickedBundle.existing(int this.bundleId);

  const PickedBundle.created() : bundleId = null;

  final int? bundleId;
}

/// Lets the user choose which bundle an order joins. Pops with a [PickedBundle], or null when
/// dismissed.
///
/// [loadBundles] answers the customer's open bundles — which ones may take the order is the
/// Cubit's to ask, so this sheet only lists and picks.
Future<PickedBundle?> showPickBundleSheet({
  required BuildContext context,
  required Future<Either<Failure, List<OrderBundle>>> Function() loadBundles,
}) {
  return showModalBottomSheet<PickedBundle>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
    builder: (_) => PickBundleSheet(loadBundles: loadBundles),
  );
}

class PickBundleSheet extends StatefulWidget {
  const PickBundleSheet({required this.loadBundles, super.key});

  final Future<Either<Failure, List<OrderBundle>>> Function() loadBundles;

  @override
  State<PickBundleSheet> createState() => _PickBundleSheetState();
}

class _PickBundleSheetState extends State<PickBundleSheet> {
  late final Future<Either<Failure, List<OrderBundle>>> _bundles = widget.loadBundles();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('إضافة إلى مجموعة', style: context.textTheme.titleMedium),
            SizedBox(height: 12.h),
            Flexible(
              child: FutureBuilder<Either<Failure, List<OrderBundle>>>(
                future: _bundles,
                builder: (context, snapshot) {
                  final result = snapshot.data;
                  if (result == null) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.h),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  return result.fold(
                    (failure) => Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.h),
                      child: Center(child: Text(failure.message)),
                    ),
                    _list,
                  );
                },
              ),
            ),
            SizedBox(height: 12.h),
            AppButton.tonal(
              label: 'مجموعة جديدة',
              icon: AppIcons.add,
              onPressed: () => Navigator.of(context).pop(const PickedBundle.created()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<OrderBundle> bundles) {
    if (bundles.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        child: Center(
          child: Text(
            'لا مجموعات مفتوحة لهذا الزبون',
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: bundles.length,
      separatorBuilder: (_, _) => SizedBox(height: 8.h),
      itemBuilder: (context, index) {
        final bundle = bundles[index];

        return ListTile(
          leading: Icon(AppIcons.bundle, color: context.colorScheme.primary),
          title: Text('مجموعة ${bundle.code}'),
          subtitle: Text(ordersCount(bundle.ordersCount)),
          onTap: () => Navigator.of(context).pop(PickedBundle.existing(bundle.id)),
        );
      },
    );
  }
}
