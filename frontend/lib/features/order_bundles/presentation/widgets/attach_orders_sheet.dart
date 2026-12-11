import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:dayaa/features/orders/presentation/widgets/send_together.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Picks existing orders to add to a bundle. Pops with the ids picked, or null when dismissed.
///
/// [loadCandidates] answers the orders on offer — which of a customer's orders may join is the
/// Cubit's to decide, so this sheet only lists and picks.
Future<List<int>?> showAttachOrdersSheet({
  required BuildContext context,
  required Future<Either<Failure, List<Order>>> Function() loadCandidates,
}) {
  return showModalBottomSheet<List<int>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
    builder: (_) => AttachOrdersSheet(loadCandidates: loadCandidates),
  );
}

class AttachOrdersSheet extends StatefulWidget {
  const AttachOrdersSheet({required this.loadCandidates, super.key});

  final Future<Either<Failure, List<Order>>> Function() loadCandidates;

  @override
  State<AttachOrdersSheet> createState() => _AttachOrdersSheetState();
}

class _AttachOrdersSheetState extends State<AttachOrdersSheet> {
  late final Future<Either<Failure, List<Order>>> _candidates = widget.loadCandidates();

  final Set<int> _picked = {};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 12.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('إضافة طلبيات موجودة', style: context.textTheme.titleMedium),
            SizedBox(height: 12.h),
            Flexible(
              child: FutureBuilder<Either<Failure, List<Order>>>(
                future: _candidates,
                builder: (context, snapshot) {
                  final result = snapshot.data;
                  if (result == null) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: const Center(child: CircularProgressIndicator()),
                    );
                  }

                  return result.fold(
                    (failure) => Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.h),
                      child: Center(child: Text(failure.message)),
                    ),
                    _list,
                  );
                },
              ),
            ),
            SizedBox(height: 12.h),
            AppButton(
              label: _picked.isEmpty ? 'إضافة' : 'إضافة (${_picked.length.grouped})',
              onPressed: _picked.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(_picked.toList(growable: false)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<Order> orders) {
    if (orders.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 32.h),
        child: const Center(child: Text('لا توجد طلبيات متاحة للإضافة')),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      itemCount: orders.length,
      separatorBuilder: (_, _) => SizedBox(height: 8.h),
      itemBuilder: (context, index) {
        final order = orders[index];

        return PickableOrderCard(
          order: order,
          picked: _picked.contains(order.id),
          blockedBecause: null,
          onToggle: () => setState(() {
            if (!_picked.remove(order.id)) _picked.add(order.id);
          }),
        );
      },
    );
  }
}
