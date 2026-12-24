import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/core/widgets/search_field.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_queue_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_action_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_decision.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_history.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «طلبات السحب» in «المعاملات المالية»: what the employees asked for, paid or refused from here.
/// It has no app bar: the screen that carries it names it. EMPLOYEE-WALLET-DESIGN.md §16.
class WithdrawalQueue extends StatelessWidget {
  const WithdrawalQueue({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<WithdrawalQueueCubit>()..load(),
      child: const _QueueView(),
    );
  }
}

class _QueueView extends StatelessWidget {
  const _QueueView();

  void _answered(BuildContext context, WithdrawalAnswer answer) {
    if (!context.mounted) return;

    final cubit = context.read<WithdrawalQueueCubit>();

    answer.fold(
      (failure) {
        if (failure != null) context.showFailure(failure);
        unawaited(cubit.refresh());
      },
      (write) {
        cubit.settle(write.request);
        context.showSuccess(write.request.decisionMessage);
      },
    );
  }

  /// The wallet behind the request. What is written there changes what waits here.
  Future<void> _openWallet(BuildContext context, WithdrawalRequest request) async {
    final cubit = context.read<WithdrawalQueueCubit>();
    final wallet = await context.pushForResult<EmployeeWallet>(
      Routes.employeeWallet(request.userId),
      extra: request.employee?.name,
    );

    if (wallet != null && !cubit.isClosed) await cubit.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WithdrawalQueueCubit>();
    final opensWallets = sl<Session>().can(AppPermission.viewEmployeeWallets);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: SearchField(hint: 'ابحث باسم الموظف أو هاتفه أو رمزه', onChanged: cubit.search),
        ),
        BlocBuilder<WithdrawalQueueCubit, WithdrawalQueueState>(
          builder: (context, _) => WithdrawalStatusFilters(
            filters: WithdrawalRequestFilter.queue,
            selected: cubit.filter,
            onSelect: cubit.narrowTo,
            countOf: (filter) =>
                filter == WithdrawalRequestFilter.pending ? cubit.pendingCount : null,
          ),
        ),
        Expanded(
          child: BlocBuilder<WithdrawalQueueCubit, WithdrawalQueueState>(
            builder: (context, state) => PagedListView<WithdrawalRequest>(
              state: state,
              emptyMessage: cubit.filter == WithdrawalRequestFilter.pending
                  ? 'لا طلبات معلّقة'
                  : 'لا طلبات بهذه الحالة',
              onLoadMore: cubit.loadMore,
              onRefresh: cubit.refresh,
              skeletonHeight: 180.h,
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
              itemBuilder: (_, request, index) => _QueueCard(
                key: ValueKey(request.id),
                request: request,
                onOpen: opensWallets ? () => unawaited(_openWallet(context, request)) : null,
                // The view's context, not the row's: answering takes the row away.
                onAnswer: (answer) => _answered(context, answer),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QueueCard extends StatelessWidget {
  const _QueueCard({required this.request, required this.onAnswer, this.onOpen, super.key});

  final WithdrawalRequest request;
  final ValueChanged<WithdrawalAnswer> onAnswer;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return WalletSurface(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          WithdrawalHeadline(
            title: request.employee?.name ?? 'الموظف',
            subtitle: [?request.employee?.code, request.methodLabel].join(' · '),
            amount: request.amount,
          ),
          // The chip above the list already says that everything on it waits.
          if (!request.isPending) ...[
            SizedBox(height: 8.h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: WithdrawalStatusChip(request: request),
            ),
          ],
          SizedBox(height: 10.h),
          WithdrawalRequestFacts(request: request, showAccount: false),
          if (request.accountNumber != null) ...[
            SizedBox(height: 10.h),
            WithdrawalAccount(request: request),
          ],
          if (WithdrawalDecision.showFor(request)) ...[
            SizedBox(height: 14.h),
            WithdrawalDecision(request: request, onAnswer: onAnswer),
          ],
        ],
      ),
    );
  }
}
