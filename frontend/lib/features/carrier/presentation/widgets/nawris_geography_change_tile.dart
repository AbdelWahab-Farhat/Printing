import 'package:dartz/dartz.dart' hide Order, State;
import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/carrier/models/nawris_geography.dart';
import 'package:dayaa/features/carrier/usecases/nawris_geography.dart';
import 'package:dayaa/features/orders/models/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The Arabic for a finding's kind. The server sends the kind only in the report, so the
/// labels live here; an unknown kind falls back to its own text rather than hiding.
String nawrisGeographyKindLabel(String kind) => switch (kind) {
  'city_renamed' => 'تغيّر اسم مدينة لدى نورس',
  'region_renamed' => 'تغيّر اسم منطقة لدى نورس',
  'city_renumbered' => 'تغيّر رقم مدينة لدى نورس',
  'region_renumbered' => 'تغيّر رقم منطقة لدى نورس',
  'city_linked' => 'رُبطت مدينة بنورس',
  'region_linked' => 'رُبطت منطقة بنورس',
  'city_proposed' => 'ربط مقترح لمدينة',
  'region_proposed' => 'ربط مقترح لمنطقة',
  'city_missing' => 'مدينة اختفت من قائمة نورس',
  'region_missing' => 'منطقة اختفت من قائمة نورس',
  'area_new' => 'منطقة جديدة لدى نورس',
  _ => kind,
};

final RegExp _routingSuffix = RegExp(r'\s*[\(\[][sS]\d+[\)\]]\s*$');

/// Drops a trailing routing suffix like `(s18)` or `[S5]` from a Nawris area name — the same
/// rule the server applies when it creates the region.
String stripRoutingSuffix(String name) => name.replaceFirst(_routingSuffix, '').trim();

/// The line under a change that says how many unsent orders it touches.
String nawrisAffectedOrdersLabel(int count) => '$count طلبيات لم تُرسل بعد تستخدمها';

/// One change: what happened, where, old name to new name, and the review buttons when the
/// caller passes them.
class NawrisGeographyChangeTile extends StatelessWidget {
  const NawrisGeographyChangeTile({
    required this.change,
    this.onApprove,
    this.onReject,
    this.showCity = true,
    super.key,
  });

  final NawrisGeographyChange change;

  /// Null hides the button: the person may read but not decide.
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  /// False inside a city's own section, where the city is already the heading.
  final bool showCity;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final text = context.textTheme;

    final place = [
      if (showCity && change.city?.name != null) change.city!.name!,
      if (change.region?.name != null) change.region!.name!,
    ].join(' — ');

    final names = [
      if (change.oldName != null) change.oldName!,
      if (change.newName != null) change.newName!,
    ];

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(change.kindLabel, style: text.titleSmall),
          if (place.isNotEmpty) Text(place, style: text.bodyMedium),
          if (names.isNotEmpty)
            Text(
              names.join(' ← '),
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          if (change.affectedOrders > 0)
            InkWell(
              key: ValueKey('geo-orders-${change.id}'),
              onTap: () => showNawrisGeographyOrdersSheet(context, change),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 6.h),
                child: Text(
                  nawrisAffectedOrdersLabel(change.affectedOrders),
                  style: text.bodyMedium?.copyWith(color: scheme.error),
                ),
              ),
            ),
          if (onApprove != null || onReject != null)
            Padding(
              padding: EdgeInsets.only(top: 8.h),
              child: Row(
                children: [
                  if (onApprove != null)
                    AppButton(
                      key: ValueKey('geo-approve-${change.id}'),
                      label: 'موافقة',
                      expands: false,
                      onPressed: onApprove,
                    ),
                  if (onApprove != null && onReject != null) SizedBox(width: 8.w),
                  if (onReject != null)
                    AppButton.outlined(
                      key: ValueKey('geo-reject-${change.id}'),
                      label: 'رفض',
                      expands: false,
                      onPressed: onReject,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The unsent orders a change touches, so each one's region can be changed by hand.
Future<void> showNawrisGeographyOrdersSheet(BuildContext context, NawrisGeographyChange change) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _OrdersSheet(change: change),
  );
}

class _OrdersSheet extends StatefulWidget {
  const _OrdersSheet({required this.change});

  final NawrisGeographyChange change;

  @override
  State<_OrdersSheet> createState() => _OrdersSheetState();
}

class _OrdersSheetState extends State<_OrdersSheet> {
  late Future<Either<Failure, List<Order>>> _orders = _load();

  /// Every page, or the first failure: a list cut short by an error must not read as "no
  /// orders".
  Future<Either<Failure, List<Order>>> _load() async {
    final orders = <Order>[];

    for (var page = 1; page <= 20; page++) {
      final answer = await sl<GetNawrisGeographyChangeOrders>()(widget.change.id, page: page);
      final got = answer.fold((_) => null, (value) => value);

      if (got == null) return answer.map((_) => orders);

      orders.addAll(got.items);

      if (!got.meta.hasMore) break;
    }

    return Right(orders);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nawrisAffectedOrdersLabel(widget.change.affectedOrders), style: context.textTheme.titleMedium),
          SizedBox(height: 8.h),
          Flexible(
            child: FutureBuilder<Either<Failure, List<Order>>>(
              future: _orders,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final failure = snapshot.requireData.fold((failure) => failure, (_) => null);

                if (failure != null) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(failure.message, style: TextStyle(color: context.colorScheme.error)),
                      SizedBox(height: 8.h),
                      AppButton.outlined(
                        key: const ValueKey('geo-orders-retry'),
                        label: 'إعادة المحاولة',
                        expands: false,
                        onPressed: () => setState(() {
                          _orders = _load();
                        }),
                      ),
                    ],
                  );
                }

                final orders = snapshot.requireData.getOrElse(() => const <Order>[]);

                if (orders.isEmpty) {
                  return const Text('لا طلبيات');
                }

                return ListView(
                  shrinkWrap: true,
                  children: [
                    for (final order in orders)
                      ListTile(
                        key: ValueKey('geo-order-${order.id}'),
                        title: Text('طلبية ${order.code}'),
                        subtitle: Text(
                          [if (order.customer != null) order.customer!.name, order.statusLabel].join(' — '),
                        ),
                        onTap: () {
                          final router = GoRouter.of(context);
                          Navigator.of(context).pop();
                          router.push(Routes.order(order.id));
                        },
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
