import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/filter_option_chip.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/presentation/viewmodel/account_groups.dart';
import 'package:dayaa/features/treasury/presentation/viewmodel/treasury_account_cubit.dart';
import 'package:dayaa/features/treasury/presentation/widgets/receivable_operation_sheet.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_account_groups.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A party's receivable at the top of its page — TREASURY-DESIGN §٢٦: «رصيد الذمة المالية» said
/// as «لنا / علينا», then the four operations for whoever holds `treasury.receivables`.
class ReceivableHeader extends StatelessWidget {
  const ReceivableHeader({required this.account, super.key});

  final TreasuryAccount account;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final balance = account.balance ?? '0.00';
    final canAct = sl<Session>().can(AppPermission.manageReceivables) && account.isActive;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const ValueKey('receivable-balance'),
          padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Column(
            children: [
              Text(
                'رصيد الذمة المالية',
                style: context.textTheme.bodyMedium?.copyWith(color: scheme.onPrimaryContainer),
              ),
              SizedBox(height: 6.h),
              Text(
                isZeroAmount(balance)
                    ? 'لا رصيد مستحق'
                    : receivableLabel(balance, currency: account.currency),
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isZeroAmount(balance)
                      ? scheme.onPrimaryContainer
                      : balance.startsWith('-')
                      ? scheme.error
                      : scheme.paid,
                ),
              ),
            ],
          ),
        ),
        if (canAct) ...[
          SizedBox(height: 12.h),
          Row(
            children: [
              _tile(context, OperationKind.receivableReceipt, AppIcons.receiveFrom, 'اقتراض أو استرداد'),
              SizedBox(width: 10.w),
              _tile(context, OperationKind.receivablePayment, AppIcons.sendTo, 'إقراض أو تسديد'),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              _tile(context, OperationKind.receivableCharge, AppIcons.debtToUs, 'استحقاق غير نقدي'),
              SizedBox(width: 10.w),
              _tile(context, OperationKind.receivableCredit, AppIcons.debtOnUs, 'استحقاق غير نقدي'),
            ],
          ),
        ],
      ],
    );
  }

  Widget _tile(BuildContext context, OperationKind kind, IconData icon, String hint) {
    final scheme = context.colorScheme;
    final tone = kind.receivableSign == 1 ? scheme.paid : scheme.error;

    return Expanded(
      child: Material(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          key: ValueKey('receivable-action-${kind.wire}'),
          borderRadius: BorderRadius.circular(14.r),
          onTap: () => unawaited(_open(context, kind)),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
            child: Column(
              children: [
                Icon(icon, color: tone),
                SizedBox(height: 6.h),
                Text(
                  kind.label,
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  hint,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Reads the other side the sheet offers, then opens it. What the operation wrote is added to
  /// the top of the statement, and the balance read again.
  Future<void> _open(BuildContext context, OperationKind kind) async {
    final header = context.read<TreasuryAccountCubit>();
    final movements = context.read<AccountMovementsCubit>();
    final choices = await header.receivableChoices(kind, account);

    if (!context.mounted) return;

    final found = choices.fold<ReceivableChoices?>((failure) {
      context.showFailure(failure);

      return null;
    }, (found) => found);

    if (found == null) return;

    if (kind.movesMoney && found.accounts.isEmpty) {
      context.showError('لا يوجد حساب نقدي مفعّل بعملة هذه الذمة');

      return;
    }

    if (!kind.movesMoney && found.accounts.isEmpty && found.categories.isEmpty) {
      context.showError('لا يوجد طرف مقابل: أضف ذمة أخرى أو تصنيفاً');

      return;
    }

    await showReceivableOperationSheet(
      context: context,
      kind: kind,
      fixed: account,
      choices: found.accounts,
      categories: found.categories,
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
              categoryId: categoryId,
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
}

/// «الفترة» — narrows the statement to a range of days, or opens it again (§٢٦).
class PeriodChip extends StatelessWidget {
  const PeriodChip({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AccountMovementsCubit>();

    return BlocBuilder<AccountMovementsCubit, AccountMovementsState>(
      builder: (context, _) {
        final from = cubit.from;
        final to = cubit.to;
        final set = from != null || to != null;

        return FilterOptionChip(
          key: const ValueKey('statement-period'),
          label: set ? '${from?.shortDayLabel ?? '…'} – ${to?.shortDayLabel ?? '…'}' : 'الفترة',
          isSelected: set,
          onTap: () => unawaited(_pick(context, cubit, set)),
        );
      },
    );
  }

  Future<void> _pick(BuildContext context, AccountMovementsCubit cubit, bool set) async {
    if (set) {
      await cubit.narrowToPeriod(null, null);

      return;
    }

    final today = DateUtils.dateOnly(DateTime.now());
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: today,
      initialDateRange: DateTimeRange(start: DateTime(today.year, today.month), end: today),
      helpText: 'فترة كشف الحساب',
    );

    if (range == null || !context.mounted) return;

    await cubit.narrowToPeriod(range.start, range.end);
  }
}
