import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/core/widgets/search_field.dart';
import 'package:dayaa/features/order_bundles/models/bundle_filter.dart';
import 'package:dayaa/features/order_bundles/models/order_bundle.dart';
import 'package:dayaa/features/order_bundles/presentation/viewmodel/order_bundles_cubit.dart';
import 'package:dayaa/features/order_bundles/presentation/widgets/bundle_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// المجموعات — every bundle of orders, searchable and filtered by how ready it is.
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

    return Scaffold(
      appBar: AppBar(title: const Text('المجموعات')),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
            child: SearchField(
              hint: 'رقم المجموعة · العميل · الهاتف · رقم طلبية',
              onChanged: cubit.search,
            ),
          ),
          // Rebuilt with the list, so the chosen filter cannot disagree with what is on screen.
          BlocBuilder<OrderBundlesCubit, OrderBundlesState>(
            builder: (context, _) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 12.h),
              child: Row(
                spacing: 8.w,
                children: [
                  for (final filter in BundleFilter.values)
                    FilterOptionChip(
                      label: filter.label,
                      isSelected: cubit.filter == filter,
                      onTap: () => cubit.showFilter(filter).ignore(),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<OrderBundlesCubit, OrderBundlesState>(
              builder: (context, state) => PagedListView<OrderBundle>(
                state: state,
                emptyMessage: 'لا توجد مجموعات',
                emptyAction: _mayBeCompleted(state, cubit.filter)
                    ? _SearchInAll(onPressed: () => cubit.showFilter(BundleFilter.all).ignore())
                    : null,
                onLoadMore: cubit.loadMore,
                onRefresh: cubit.refresh,
                skeletonHeight: 84.h,
                itemBuilder: (_, bundle, _) => BundleRow(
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

  /// Whether an empty answer is worth asking again without the filter: something was searched for,
  /// and the bundle it names may be one the filter leaves out.
  static bool _mayBeCompleted(OrderBundlesState state, BundleFilter filter) =>
      filter != BundleFilter.all && state is OrderBundlesLoaded && (state.search ?? '').isNotEmpty;

  /// Opens bundle [id] and reads the list again on the way back: the bundle may have been
  /// deleted there, or its orders and what is owed on it changed.
  Future<void> _open(BuildContext context, int id) async {
    await context.push<void>(Routes.orderBundle(id));

    if (context.mounted) await context.read<OrderBundlesCubit>().refresh();
  }
}

/// Under a search that found nothing: where the bundle may be, and one tap to look there.
class _SearchInAll extends StatelessWidget {
  const _SearchInAll({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'قد تكون المجموعة ضمن المكتملة',
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 14.h),
        AppButton.outlined(label: 'ابحث في الكل', expands: false, onPressed: onPressed),
      ],
    );
  }
}
