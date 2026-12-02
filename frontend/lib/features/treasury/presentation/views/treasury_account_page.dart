import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/share_files.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_speed_dial.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/core/widgets/paged_list_view.dart';
import 'package:dayaa/core/widgets/search_field.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/presentation/viewmodel/treasury_account_cubit.dart';
import 'package:dayaa/features/treasury/presentation/widgets/currency_exchange_sheet.dart';
import 'package:dayaa/features/treasury/presentation/widgets/receivable_account_header.dart';
import 'package:dayaa/features/treasury/presentation/widgets/receivable_operation_sheet.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_account_sheet.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_dialogs.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_operation_sheet.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_widgets.dart';
import 'package:dayaa/features/treasury/usecases/save_account_statement_pdf.dart';
import 'package:dayaa/features/warehouses/presentation/widgets/day_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

/// حسابٌ واحد: رصيده، وكل حركة — التاريخ، والمبلغ، والنوع، ومن فعلها، والطلبية التي تخصّها،
/// والملاحظة. يُقصر على مال الطلبيات أو المصاريف، ويُبحث فيه برقم الطلبية. TREASURY-DESIGN §٩.
///
/// **يُعيد لمن فتحه ما تغيّر** ([TreasuryAccountCubit.change]) — فلا تعيد اللوحة قراءة نفسها
/// بعد كل زيارة.
class TreasuryAccountPage extends StatelessWidget {
  const TreasuryAccountPage({required this.accountId, super.key});

  final int accountId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => TreasuryAccountCubit(
            accountId: accountId,
            getAccount: sl(),
            getAccounts: sl(),
            recordOperation: sl(),
            saveAccount: sl(),
            getCategories: sl(),
          )..load(),
        ),
        BlocProvider(
          create: (_) => AccountMovementsCubit(
            accountId: accountId,
            getMovements: sl(),
            reverseOperation: sl(),
          )..load(),
        ),
      ],
      child: const _AccountView(),
    );
  }
}

class _AccountView extends StatelessWidget {
  const _AccountView();

  @override
  Widget build(BuildContext context) {
    final movements = context.read<AccountMovementsCubit>();

    return BlocConsumer<TreasuryAccountCubit, TreasuryAccountState>(
      listener: (context, state) {
        // كل قراءةٍ تمرّ هنا: ما تغيّر يُسلَّم لمن فتح الصفحة، كيفما أُغلقت.
        context.handBack(context.read<TreasuryAccountCubit>().change);

        if (state case TreasuryAccountLoaded(:final refreshFailure?)) {
          context.showFailure(refreshFailure);
        }
      },
      builder: (context, state) {
        final detail = state is TreasuryAccountLoaded ? state.detail : null;

        return Scaffold(
          appBar: AppBar(
            title: Text(detail?.account.name ?? 'الحساب'),
            actions: [
              // Every account prints its statement, for the period chosen on screen.
              if (detail != null)
                Builder(
                  builder: (context) => IconButton(
                    key: const ValueKey('print-statement'),
                    tooltip: 'طباعة كشف الحساب',
                    icon: Icon(AppIcons.print),
                    onPressed: () => unawaited(_printStatement(context, detail.account)),
                  ),
                ),
              if (detail != null && sl<Session>().can(AppPermission.manageTreasury))
                IconButton(
                  tooltip: 'تعديل الحساب',
                  icon: Icon(AppIcons.edit),
                  onPressed: () => _edit(context, detail.account),
                ),
            ],
          ),
          // A vendor's «علينا» moves by its purchase orders and payments alone (§٢٠). و«علينا»
          // النظام تحرّكه المحافظ والطلبيات وحدها، فكلُّ زرٍّ هنا كان سينتهي برفض الخادم.
          floatingActionButton:
              detail == null || detail.account.isVendorPayable || detail.account.isSystemPayable
              ? null
              : _Actions(account: detail.account),
          body: switch (state) {
            TreasuryAccountLoading() => const Center(child: CircularProgressIndicator()),
            TreasuryAccountFailed(:final failure) => _Failed(
              failure: failure,
              onRetry: context.read<TreasuryAccountCubit>().load,
            ),
            // A party's receivable: its balance as «لنا / علينا», the four operations, and its
            // statement by period (§٢٦).
            TreasuryAccountLoaded(:final detail) when detail.account.isReceivable => Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 4.h),
                  child: ReceivableHeader(account: detail.account),
                ),
                const _StatementTitle(),
                Expanded(child: _History(account: detail.account)),
              ],
            ),
            TreasuryAccountLoaded(:final detail) => Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 4.h),
                  // A debt is said as what is owed — «علينا 1,000» — not as −1,000.
                  child: TreasuryTotalCard(
                    label: !detail.account.isPayable
                        ? 'الرصيد الحالي'
                        : detail.account.owed.startsWith('-')
                        ? 'لنا عنده'
                        : 'المستحق علينا',
                    amount: !detail.account.isPayable
                        ? detail.account.balance ?? '0'
                        : detail.account.owed.replaceFirst('-', ''),
                    currency: detail.account.currency,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                  child: SearchField(
                    hint: 'ابحث برقم الطلبية',
                    keyboardType: TextInputType.number,
                    onChanged: movements.search,
                  ),
                ),
                const _Filters(),
                Expanded(child: _History(account: detail.account)),
              ],
            ),
          },
        );
      },
    );
  }

  /// Draws the statement for the period on screen and hands the PDF to the share sheet, where
  /// it is printed, saved or sent. Every line of the period is read, not just the loaded ones.
  Future<void> _printStatement(BuildContext context, TreasuryAccount account) async {
    final movements = context.read<AccountMovementsCubit>();

    // An iPad's share sheet is a popover anchored to the button; measured before the await.
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;

    context.showInfo('جارٍ تجهيز كشف الحساب…');

    final result = await sl<SaveAccountStatementPdf>()(
      account,
      from: movements.from,
      to: movements.to,
    );

    if (!context.mounted) return;

    await result.fold(
      (failure) async => context.showFailure(failure),
      (file) async => shareFiles(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          fileNameOverrides: [file.fileName],
          subject: 'كشف حساب ${account.name}',
          sharePositionOrigin: origin,
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, TreasuryAccount account) async {
    final cubit = context.read<TreasuryAccountCubit>();

    await showTreasuryAccountSheet(
      context: context,
      account: account,
      // The currency is fixed once the account exists, so an edit never sends it.
      onSubmit: ({required name, kind, isDefault, isActive, holderUserId, notes, currency}) =>
          cubit.save(
        name: name,
        isDefault: isDefault,
        isActive: isActive,
        holderUserId: holderUserId,
        notes: notes,
      ),
    );
  }
}

/// «الكل · الطلبيات · المصاريف» — صفٌّ ثابت لا يمرَّر. حلّ محلَّ صفّ المجاميع بطلب المستخدم
/// (2026-10-01): «داخل خارج هذي كلها ماليهاش فائدة».
class _Filters extends StatelessWidget {
  const _Filters();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AccountMovementsCubit>();

    return BlocBuilder<AccountMovementsCubit, AccountMovementsState>(
      builder: (context, _) => Padding(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final filter in MovementFilter.values) ...[
                if (filter != MovementFilter.values.first) SizedBox(width: 8.w),
                FilterOptionChip(
                  label: filter.label,
                  isSelected: cubit.filter == filter,
                  onTap: () => unawaited(cubit.narrowTo(filter)),
                ),
              ],
              SizedBox(width: 8.w),
              const PeriodChip(),
            ],
          ),
        ),
      ),
    );
  }
}

/// «سجل الحركات المالية» over a receivable's statement, with its period.
class _StatementTitle extends StatelessWidget {
  const _StatementTitle();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 4.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'سجل الحركات المالية',
              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          const PeriodChip(),
        ],
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.account});

  /// The ledger's account — every line is in its currency, and a receivable's balances are
  /// said as «لنا / علينا».
  final TreasuryAccount account;

  Currency get currency => account.currency;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AccountMovementsCubit>();
    final session = sl<Session>();
    final canReverse = session.can(AppPermission.reverseTreasuryOperations);
    // «تصحيح حركة مالية» — money that came into a cash box, a bank or a wallet but reached a
    // party (§٢٦).
    final canCorrect = session.can(AppPermission.manageReceivables) && account.isSpendable;

    return BlocBuilder<AccountMovementsCubit, AccountMovementsState>(
      builder: (context, state) {
        final items = state is PagedLoaded<TreasuryMovement>
            ? state.page.items
            : const <TreasuryMovement>[];
        return PagedListView<TreasuryMovement>(
          state: state,
          emptyMessage: switch (cubit.filter) {
            MovementFilter.all => 'لم يتحرّك هذا الحساب بعد',
            MovementFilter.orders => 'لا مال طلبيات في هذا الحساب',
            MovementFilter.expenses => 'لا مصاريف من هذا الحساب',
          },
          onLoadMore: cubit.loadMore,
          onRefresh: cubit.refresh,
          skeletonHeight: 84.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, movement, index) {
            final previous = index > 0 && index - 1 < items.length ? items[index - 1] : null;
            final row = TreasuryMovementRow(
              key: ValueKey(movement.id),
              movement: movement,
              currency: currency,
              asReceivable: account.isReceivable,
              // اللمسة تفتح مصدر المال حين يكون له باب — الطلبية — ولا شيء غير ذلك.
              onTap: switch (movement.orderId) {
                final orderId? => () => context.push(Routes.order(orderId)),
                null => null,
              },
              // العكس والتصحيح في «...» وحده، وحين يقول الخادم إن السطر يُعكس أو يُصحَّح.
              onOptions:
                  (canReverse && movement.isReversible && movement.operationId != null) ||
                      (canCorrect && movement.isCorrectable)
                  ? () => _options(
                      context,
                      movement,
                      reversible:
                          canReverse && movement.isReversible && movement.operationId != null,
                      correctable: canCorrect && movement.isCorrectable,
                    )
                  : null,
            );

            if (movement.occurredAt case final at? when startsNewDay(previous?.occurredAt, at)) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DayHeader(at: at, first: index == 0),
                  row,
                ],
              );
            }

            return row;
          },
        );
      },
    );
  }

  Future<void> _options(
    BuildContext context,
    TreasuryMovement movement, {
    required bool reversible,
    required bool correctable,
  }) {
    return showTreasuryOptions(
      context,
      title: movement.kindLabel,
      subtitle: [
        treasuryMoney(movement.signedAmount, signed: true, currency: currency),
        if (movement.occurredAt case final at?) at.timeLabel,
      ].join(' · '),
      options: [
        if (correctable)
          TreasuryOption(
            icon: AppIcons.correctMovement,
            label: 'تصحيح: المال وصل إلى ذمة طرف',
            onSelected: () => unawaited(_correct(context, movement)),
          ),
        if (reversible)
          TreasuryOption(
            icon: AppIcons.undo,
            label: 'عكس العملية',
            isDestructive: true,
            onSelected: () => unawaited(_reverse(context, movement)),
          ),
      ],
    );
  }

  /// «تصحيح حركة مالية»: the money on [movement] reached a party, not this account. The party is
  /// chosen, the amount opens on the whole line, and the reason is required. The line is marked
  /// corrected in place, and the account's new line read (§٢٦).
  Future<void> _correct(BuildContext context, TreasuryMovement movement) async {
    final header = context.read<TreasuryAccountCubit>();
    final movements = context.read<AccountMovementsCubit>();
    final choices = await header.receivableChoices(OperationKind.reclassification, account);

    if (!context.mounted) return;

    final parties = choices.fold<List<TreasuryAccount>?>((failure) {
      context.showFailure(failure);

      return null;
    }, (found) => found.accounts);

    if (parties == null) return;

    if (parties.isEmpty) {
      context.showError('لا توجد ذمة مالية لطرف — أنشئ حساب «ذمة مالية» أولاً');

      return;
    }

    await showReceivableOperationSheet(
      context: context,
      kind: OperationKind.reclassification,
      fixed: account,
      choices: parties,
      initialAmount: movement.signedAmount.replaceFirst('+', ''),
      correctsMovementId: movement.id,
      onSubmit:
          ({
            required kind,
            required amount,
            required notes,
            required clientToken,
            fromAccountId,
            toAccountId,
            categoryId,
            correctsMovementId,
          }) async {
            final result = await header.record(
              kind: kind,
              amount: amount,
              fromAccountId: fromAccountId,
              toAccountId: toAccountId,
              notes: notes,
              clientToken: clientToken,
              correctsMovementId: correctsMovementId,
            );

            return result.fold((failure) => failure, (operation) {
              unawaited(
                movements.markCorrected(
                  movement,
                  operation,
                  partyName: parties.where((p) => p.id == toAccountId).firstOrNull?.name,
                ),
              );

              return null;
            });
          },
    );
  }

  /// يعكس العملية بسببٍ إجباري. السجلُّ يُرقَّع (الأصل مشطوب وسطرُ العكس فوقه)، والرأسُ يُقرأ.
  Future<void> _reverse(BuildContext context, TreasuryMovement movement) async {
    final header = context.read<TreasuryAccountCubit>();
    final movements = context.read<AccountMovementsCubit>();

    final reason = await askForReason(
      context,
      title: 'عكس «${movement.kindLabel}»',
      confirmLabel: 'عكس العملية',
    );

    if (reason == null || !context.mounted) return;

    final failure = await movements.reverse(movement, reason: reason);

    if (!context.mounted) return;

    if (failure != null) {
      context.showFailure(failure);

      return;
    }

    unawaited(header.moneyMoved());
    context.showSuccess('تم عكس العملية');
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.account});

  final TreasuryAccount account;

  @override
  Widget build(BuildContext context) {
    final header = context.read<TreasuryAccountCubit>();
    final movements = context.read<AccountMovementsCubit>();

    Future<void> open(
      BuildContext context,
      OperationKind kind, {
      bool into = false,
      String? title,
    }) async {
      var accounts = [account];

      // الطرف الآخر في التحويل يحتاج كل الحسابات — وفشلُ قراءتها يُقال، فلا يُفتح التحويل على
      // هذا الحساب وحده.
      if (kind == OperationKind.transfer) {
        final targets = await header.transferTargets();

        if (!context.mounted) return;

        final list = targets.fold<List<TreasuryAccount>?>((failure) {
          context.showFailure(failure);

          return null;
        }, (list) => list);

        if (list == null) return;

        accounts = list;
      }

      await showTreasuryOperationSheet(
        context: context,
        kind: kind,
        accounts: accounts,
        // This account is fixed in the sheet — only the other side is chosen.
        account: account,
        into: into,
        title: title,
        onSubmit:
            ({
              required kind,
              amount,
              fromAccountId,
              toAccountId,
              categoryId,
              employeeId,
              countedBalance,
              notes,
              clientToken,
              rate,
              occurredAt,
              confirmBeforeCount,
              owedToUs,
            }) async {
              final result = await header.record(
                kind: kind,
                amount: amount,
                fromAccountId: fromAccountId,
                toAccountId: toAccountId,
                categoryId: categoryId,
                employeeId: employeeId,
                countedBalance: countedBalance,
                notes: notes,
                clientToken: clientToken,
                rate: rate,
                occurredAt: occurredAt,
                confirmBeforeCount: confirmBeforeCount ?? false,
                owedToUs: owedToUs,
              );

              return result.fold((failure) => failure, (operation) {
                // السطر الذي كتبته العملية يُضاف أعلى السجل — لا يُعاد السجل كله.
                unawaited(movements.addWrittenBy(operation));

                return null;
              });
            },
      );
    }

    /// «صرف عملة» — the other side is any account in the other currency, so every account is
    /// read first, as for a transfer.
    Future<void> exchange(BuildContext context) async {
      final targets = await header.transferTargets();

      if (!context.mounted) return;

      final list = targets.fold<List<TreasuryAccount>?>((failure) {
        context.showFailure(failure);

        return null;
      }, (list) => list);

      if (list == null) return;

      await showCurrencyExchangeSheet(
        context: context,
        accounts: list,
        account: account,
        onUpdateSystemRate: systemRateUpdater(sl<Session>()),
        onSubmit:
            ({
              required fromAccountId,
              required toAccountId,
              amount,
              counterAmount,
              rate,
              notes,
              clientToken,
            }) async {
              final result = await header.recordExchange(
                fromAccountId: fromAccountId,
                toAccountId: toAccountId,
                amount: amount,
                counterAmount: counterAmount,
                rate: rate,
                notes: notes,
                clientToken: clientToken,
              );

              return result.fold((failure) => failure, (operation) {
                unawaited(movements.addWrittenBy(operation));

                return null;
              });
            },
      );
    }

    AppAction operation(OperationKind kind, IconData icon, AppPermission permission) => AppAction(
      label: kind.label,
      icon: icon,
      permission: permission,
      onTap: (context) => open(context, kind),
    );

    return AppSpeedDial(
      actions: [
        // A receivable's four operations are the tiles under its balance (§٢٦); here it keeps
        // its count and its opening alone. A payable kept by hand before §٢٦ took an expense on
        // credit and the two transfers — every such account is a receivable now.
        if (account.isPayable && !account.isReceivable) ...[
          operation(
            OperationKind.expense,
            AppIcons.expense,
            AppPermission.recordTreasuryOperations,
          ),
          // The two directions a transfer takes on a debt, each with the loan fixed on its side.
          AppAction(
            label: 'اقتراض',
            icon: AppIcons.fundDeposit,
            permission: AppPermission.recordTreasuryOperations,
            onTap: (context) => open(context, OperationKind.transfer, title: 'اقتراض — من الالتزام إلى حساب'),
          ),
          AppAction(
            label: 'سداد',
            icon: AppIcons.fundWithdraw,
            permission: AppPermission.recordTreasuryOperations,
            onTap: (context) => open(
              context,
              OperationKind.transfer,
              into: true,
              title: 'سداد — من حساب إلى الالتزام',
            ),
          ),
        ],
        if (account.isSpendable) ...[
          operation(
            OperationKind.deposit,
            AppIcons.fundDeposit,
            AppPermission.recordTreasuryOperations,
          ),
          operation(
            OperationKind.withdrawal,
            AppIcons.fundWithdraw,
            AppPermission.recordTreasuryOperations,
          ),
          // From dollars too: the sheet asks the rate it is counted at in dinars (USD-ACCOUNTS §٨).
          operation(
            OperationKind.expense,
            AppIcons.expense,
            AppPermission.recordTreasuryOperations,
          ),
          operation(
            OperationKind.transfer,
            AppIcons.transfer,
            AppPermission.recordTreasuryOperations,
          ),
          if (account.isDollar)
            AppAction(
              label: OperationKind.exchange.label,
              icon: AppIcons.exchange,
              permission: AppPermission.recordTreasuryOperations,
              onTap: exchange,
            ),
        ],
        operation(
          OperationKind.adjustment,
          AppIcons.countBalance,
          AppPermission.adjustTreasuryBalances,
        ),
        operation(OperationKind.opening, AppIcons.treasury, AppPermission.manageTreasury),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.failure, required this.onRetry});

  final Failure failure;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(failure.message, textAlign: TextAlign.center),
            SizedBox(height: 16.h),
            AppButton.tonal(label: 'إعادة المحاولة', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
