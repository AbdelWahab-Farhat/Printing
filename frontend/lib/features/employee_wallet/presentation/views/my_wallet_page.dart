import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/core/widgets/app_tab_bar.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/employee_wallet_entries_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_withdrawal_requests_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_action_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/bank_account_section.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/bank_account_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_wallet_history.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/my_wallet_card.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/wallet_danger_button.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_history.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_parts.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «محفظتي»: the employee's own wallet, with no permission needed. EMPLOYEE-WALLET-DESIGN §10, §16.
///
/// They ask for a withdrawal here, follow it, cancel it while it is open, and keep their bank
/// account. **Money itself moves only when finance pays**: there is no reversal here, no name of
/// the treasury account and none of whoever recorded a movement — the server does not send them.
///
/// **It hands the wallet back to whoever opened it**, so the panel on the home card and above the
/// designer's queue matches what was read here.
class MyWalletPage extends StatelessWidget {
  const MyWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<MyWalletCubit>()..load()),
        BlocProvider(
          create: (_) =>
              sl<EmployeeWalletEntriesCubit>(param1: const EmployeeWalletLedger.mine())..load(),
        ),
        // Read when its tab is first opened.
        BlocProvider(create: (_) => sl<MyWithdrawalRequestsCubit>()..load()),
        // Cancelling the open request. On the page rather than on the card, so changing tabs
        // while it is on its way does not lose the answer.
        BlocProvider(create: (_) => sl<WithdrawalActionCubit>()),
      ],
      child: const DefaultTabController(length: 2, child: _MyWalletView()),
    );
  }
}

class _MyWalletView extends StatelessWidget {
  const _MyWalletView();

  static const int _movements = 0;

  static Future<void> _refresh(BuildContext context, {required bool movements}) async {
    await Future.wait([
      if (movements)
        context.read<EmployeeWalletEntriesCubit>().refresh()
      else
        context.read<MyWithdrawalRequestsCubit>().refresh(),
      context.read<MyWalletCubit>().load(),
    ]);
  }

  void _onCancelled(BuildContext context, WithdrawalActionState state) {
    switch (state) {
      case WithdrawalActionDone(:final write):
        context.read<MyWalletCubit>().show(write.wallet);
        context.read<MyWithdrawalRequestsCubit>().put(write.request);
        context.showSuccess('أُلغي طلبك');
      case WithdrawalActionFailed(:final failure):
        context.showFailure(failure);
        // Finance answered first: everything on the page may have changed with it.
        if (failure.isAlreadyDecided) {
          unawaited(_refresh(context, movements: true));
          unawaited(context.read<MyWithdrawalRequestsCubit>().refresh());
        }
      case _:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = DefaultTabController.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<MyWalletCubit, MyWalletState>(
          listener: (context, state) {
            if (state case MyWalletLoaded(:final wallet, :final refreshFailure)) {
              context.handBack(wallet);

              if (refreshFailure != null) context.showFailure(refreshFailure);
            }
          },
        ),
        BlocListener<WithdrawalActionCubit, WithdrawalActionState>(listener: _onCancelled),
      ],
      child: BlocBuilder<MyWalletCubit, MyWalletState>(
        builder: (context, state) => ListenableBuilder(
          listenable: tabs,
          builder: (context, _) {
            final onMovements = tabs.index == _movements;

            return Scaffold(
              appBar: AppBar(
                title: const Text('محفظتي'),
                // The range narrows the movements alone.
                actions: [if (onMovements) const EmployeeWalletRangeButton()],
              ),
              body: switch (state) {
                MyWalletLoading() => const Center(child: CircularProgressIndicator()),
                MyWalletFailed(:final failure) => EmployeeWalletFailedView(
                  failure: failure,
                  onRetry: context.read<MyWalletCubit>().load,
                ),
                MyWalletLoaded(:final wallet) when onMovements => EmployeeWalletEntryList(
                  emptyMessage: 'لم تتحرّك محفظتك بعد',
                  header: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [_Head(wallet: wallet), const EmployeeWalletFilters()],
                  ),
                  onRefresh: () => _refresh(context, movements: true),
                ),
                MyWalletLoaded(:final wallet) => MyWithdrawalRequestList(
                  header: _Head(wallet: wallet),
                  onRefresh: () => _refresh(context, movements: false),
                ),
              },
            );
          },
        ),
      ),
    );
  }
}

/// Everything above the two histories. It scrolls away with them: on a small phone it is taller
/// than half the screen.
class _Head extends StatelessWidget {
  const _Head({required this.wallet});

  final EmployeeWallet wallet;

  Future<void> _request(BuildContext context) async {
    final cubit = context.read<MyWalletCubit>();
    final requests = context.read<MyWithdrawalRequestsCubit>();
    final answer = await showWithdrawalRequestSheet(context: context, wallet: cubit);

    if (answer == null || cubit.isClosed) return;

    answer.fold(
      // It may have arrived all the same: both readings are taken again.
      (failure) {
        if (failure != null && context.mounted) context.showFailure(failure);
        unawaited(cubit.load());
        unawaited(requests.refresh());
      },
      (write) {
        cubit.show(write.wallet);
        requests.put(write.request);

        if (context.mounted) context.showSuccess('أُرسل طلبك');
      },
    );
  }

  Future<void> _cancel(BuildContext context, WithdrawalRequest request) async {
    final action = context.read<WithdrawalActionCubit>();
    final confirmed = await showCustomDialog(
      context: context,
      title: 'إلغاء طلب السحب',
      description: 'يعود المبلغ المحجوز إلى رصيدك المتاح.',
      severity: DialogSeverity.warning,
      confirmLabel: 'إلغاء الطلب',
      cancelLabel: 'رجوع',
    );

    if (confirmed ?? false) await action.cancel(request.id);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                MyWalletCard(wallet: wallet, onRequest: () => unawaited(_request(context))),
                if (wallet.pendingRequest case final request?) ...[
                  SizedBox(height: 12.h),
                  OpenWithdrawalCard(
                    request: request,
                    trailing: BlocBuilder<WithdrawalActionCubit, WithdrawalActionState>(
                      builder: (context, state) => WalletDangerButton(
                        label: 'إلغاء الطلب',
                        icon: AppIcons.close,
                        isLoading: state is WithdrawalActionWorking,
                        onPressed: request.canCancel
                            ? () => unawaited(_cancel(context, request))
                            : null,
                      ),
                    ),
                  ),
                ],
                if (wallet.knowsAvailable) ...[
                  SizedBox(height: 12.h),
                  BankAccountSection(
                    account: wallet.bankAccount,
                    onManage: () => unawaited(
                      showBankAccountSheet(
                        context: context,
                        wallet: context.read<MyWalletCubit>(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (wallet.knowsAvailable) ...[
            SizedBox(height: 14.h),
            const AppTabBar(labels: ['الحركات', 'طلبات السحب']),
          ],
        ],
      ),
    );
  }
}
