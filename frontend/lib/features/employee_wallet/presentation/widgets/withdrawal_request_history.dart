import 'dart:async';

import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_withdrawal_requests_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_parts.dart';
import 'package:dayaa/features/investment_fund/presentation/widgets/fund_detail_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The status chips: they wrap rather than scroll, like the movements' chips beside them.
class WithdrawalStatusFilters extends StatelessWidget {
  const WithdrawalStatusFilters({
    required this.filters,
    required this.selected,
    required this.onSelect,
    this.countOf,
    super.key,
  });

  final List<WithdrawalRequestFilter> filters;
  final WithdrawalRequestFilter selected;
  final Future<void> Function(WithdrawalRequestFilter filter) onSelect;

  /// How many wait under a chip, where the server said so.
  final int? Function(WithdrawalRequestFilter filter)? countOf;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 6.h),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final filter in filters)
              FilterOptionChip(
                label: filter.label,
                count: countOf?.call(filter),
                isSelected: filter == selected,
                onTap: () => unawaited(onSelect(filter)),
              ),
          ],
        ),
      ),
    );
  }
}

/// «طلبات السحب» on «محفظتي», under [header].
class MyWithdrawalRequestList extends StatelessWidget {
  const MyWithdrawalRequestList({required this.header, required this.onRefresh, super.key});

  final Widget header;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MyWithdrawalRequestsCubit>();

    return BlocBuilder<MyWithdrawalRequestsCubit, MyWithdrawalRequestsState>(
      builder: (context, state) => PagedListView<WithdrawalRequest>(
        state: state,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            header,
            WithdrawalStatusFilters(
              filters: WithdrawalRequestFilter.values,
              selected: cubit.filter,
              onSelect: cubit.narrowTo,
            ),
          ],
        ),
        headerFloats: false,
        emptyMessage: cubit.filter == WithdrawalRequestFilter.all
            ? 'لم تطلب سحباً بعد'
            : 'لا طلبات بهذه الحالة',
        onLoadMore: cubit.loadMore,
        onRefresh: onRefresh,
        skeletonHeight: 96.h,
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
        separatorBuilder: (context, index) => const FundHairline(),
        itemBuilder: (context, request, index) =>
            WithdrawalRequestRow(key: ValueKey(request.id), request: request),
      ),
    );
  }
}
