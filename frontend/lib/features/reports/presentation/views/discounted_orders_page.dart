import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/features/reports/models/discounted_order.dart';
import 'package:dayaa/features/reports/presentation/viewmodel/discounted_orders_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «الطلبيات المخصومة» — where the period's discounts went, largest first.
///
/// Opened from the «الخصومات» row of the profit report, for the period that report was showing.
/// Each row is one order: who it was for, what it came to before the discount, what was taken
/// off, and how much of the order that was. Tapping a row opens the order.
class DiscountedOrdersPage extends StatelessWidget {
  const DiscountedOrdersPage({required this.from, required this.to, super.key});

  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DiscountedOrdersCubit>(
      create: (_) => DiscountedOrdersCubit(getOrders: sl(), from: from, to: to)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('الطلبيات المخصومة')),
        body: SafeArea(
          child: BlocBuilder<DiscountedOrdersCubit, DiscountedOrdersState>(
            builder: (context, state) {
              final cubit = context.read<DiscountedOrdersCubit>();

              return PagedListView<DiscountedOrder>(
                state: state,
                emptyMessage: 'لا خصومات في هذه الفترة',
                onLoadMore: cubit.loadMore,
                onRefresh: cubit.refresh,
                skeletonHeight: 76.h,
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                header: Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Text(
                    'من $from إلى $to · الأكبر خصماً أولاً',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                itemBuilder: (context, order, index) => _DiscountedOrderCard(
                  key: ValueKey(order.id),
                  order: order,
                  onTap: () => unawaited(context.push(Routes.order(order.id))),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DiscountedOrderCard extends StatelessWidget {
  const _DiscountedOrderCard({required this.order, required this.onTap, super.key});

  final DiscountedOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final share = order.discountShare;

    return Material(
      color: scheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'طلبية #${order.id}',
                      style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      [?order.customerName, ?order.recognizedOn].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'قبل الخصم ${order.gross.grouped} · بعده ${order.grandTotal.grouped}',
                      style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '-${order.discount.grouped}',
                    textDirection: TextDirection.ltr,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: scheme.error,
                    ),
                  ),
                  if (share != null)
                    Text(
                      '$share٪ من الطلبية',
                      style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
