import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/core/widgets/search_field.dart';
import 'package:dayaa/features/cities/presentation/widgets/place_card.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundles_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// المجموعات — every bundle of orders, searchable, with an «open only» switch.
///
/// A row says what the staff look for first: the bundle's code and whose it is, how many orders
/// it holds, and what is still owed on it. The figure is the server's string, shown as sent.
class OrderBundlesPage extends StatelessWidget {
  const OrderBundlesPage({this.customerId, super.key});

  /// Narrows the list to one customer's bundles.
  final int? customerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrderBundlesCubit>(
      create: (_) => sl<OrderBundlesCubit>(param1: customerId)..load(),
      child: const _OrderBundlesView(),
    );
  }
}

class _OrderBundlesView extends StatelessWidget {
  const _OrderBundlesView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<OrderBundlesCubit>();
    final scheme = context.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('المجموعات')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
            child: SearchField(hint: 'رقم المجموعة · اسم العميل', onChanged: cubit.search),
          ),
          // Rebuilt with the list, so the switch cannot disagree with what is on screen.
          BlocBuilder<OrderBundlesCubit, OrderBundlesState>(
            builder: (context, _) => SwitchListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 20.w),
              title: const Text('المجموعات المفتوحة فقط'),
              subtitle: Text(
                'التي فيها طلبية لم تُسلَّم بعد',
                style: context.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              value: cubit.openOnly,
              onChanged: (_) => cubit.toggleOpenOnly().ignore(),
            ),
          ),
          Expanded(
            child: BlocBuilder<OrderBundlesCubit, OrderBundlesState>(
              builder: (context, state) => PagedListView<OrderBundle>(
                state: state,
                emptyMessage: 'لا توجد مجموعات',
                onLoadMore: cubit.loadMore,
                onRefresh: cubit.refresh,
                skeletonHeight: 68.h,
                itemBuilder: (_, bundle, _) => _BundleRow(
                  key: ValueKey(bundle.id),
                  bundle: bundle,
                  onTap: () => _open(context, bundle.id).ignore(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Opens bundle [id] and reads the list again on the way back: the bundle may have been
  /// deleted there, or its orders and what is owed on it changed.
  Future<void> _open(BuildContext context, int id) async {
    await context.push<void>(Routes.orderBundle(id));

    if (context.mounted) await context.read<OrderBundlesCubit>().refresh();
  }
}

class _BundleRow extends StatelessWidget {
  const _BundleRow({required this.bundle, required this.onTap, super.key});

  final OrderBundle bundle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final customer = bundle.customer?.name;

    return PlaceCard(
      // The code is the title so a long customer name can never truncate it.
      title: bundle.code,
      subtitle: [?customer, '${bundle.ordersCount.grouped} طلبيات'].join(' · '),
      icon: AppIcons.bundle,
      iconTone: PlaceTone.delivery,
      // Nothing owed reads as muted; an amount still owed carries the accent.
      badge: 'المتبقي ${bundle.totals.remainingAmount}',
      badgeTone: _isOwed(bundle.totals.remainingAmount) ? PlaceTone.delivery : PlaceTone.muted,
      onTap: onTap,
    );
  }

  /// Whether the server's decimal string holds any non-zero digit — read without parsing it to
  /// a number, so no float ever touches the money.
  static bool _isOwed(String amount) => RegExp(r'[1-9]').hasMatch(amount);
}
