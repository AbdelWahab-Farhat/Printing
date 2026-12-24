import 'dart:async';

import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/core/widgets/counted_entry_row.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/models/libyan_iban.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_action_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/bank_account_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_money_fields.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_wallet_sheet_frame.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_action_sheet.dart';
import 'package:dayaa/features/investment_fund/presentation/widgets/fund_detail_body.dart';
import 'package:dayaa/features/wallet/presentation/widgets/wallet_balance_after.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «طلب سحب»: how much of what is available, in cash or by transfer, and a note to finance.
///
/// A transfer offers the saved account, or another one for this request alone. With none saved, it
/// offers to save one without leaving, and what was typed stays. The sheet stays open on a refusal
/// and answers with the request once it is sent.
Future<WithdrawalAnswer?> showWithdrawalRequestSheet({
  required BuildContext context,
  required MyWalletCubit wallet,
}) {
  return showWithdrawalActionSheet(
    context: context,
    fields: const {'amount', 'bank_name', 'account_name', 'account_number', 'note'},
    sheet: BlocProvider.value(value: wallet, child: const _RequestSheet()),
  );
}

class _RequestSheet extends StatefulWidget {
  const _RequestSheet();

  @override
  State<_RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<_RequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _bankName = TextEditingController();
  final _accountName = TextEditingController();
  final _accountNumber = TextEditingController();
  final _note = TextEditingController();

  EmployeeWalletMethod _method = EmployeeWalletMethod.cash;

  /// «حساب آخر» was picked over the saved one.
  bool _wantsAnother = false;

  @override
  void dispose() {
    _amount.dispose();
    _bankName.dispose();
    _accountName.dispose();
    _accountNumber.dispose();
    _note.dispose();
    super.dispose();
  }

  WithdrawalRequestDraft _draft(EmployeeBankAccount? saved) {
    final note = _note.text.trim();
    final cash = WithdrawalRequestDraft(
      amount: Validators.toWesternDigits(_amount.text.trim()),
      method: _method,
      note: note.isEmpty ? null : note,
    );

    if (_method == EmployeeWalletMethod.cash) return cash;

    if (saved != null && !_wantsAnother) {
      return cash.copyWith(
        bankName: saved.bankName,
        accountName: saved.accountName,
        accountNumber: saved.iban,
      );
    }

    return cash.copyWith(
      bankName: _bankName.text.trim(),
      accountName: _accountName.text.trim(),
      // Digits as the bank writes them; anything else in a one-off number stays as typed.
      accountNumber: Validators.toWesternDigits(_accountNumber.text.trim()),
    );
  }

  void _submit(EmployeeBankAccount? saved) {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    unawaited(context.read<WithdrawalActionCubit>().submit(_draft(saved)));
  }

  Future<void> _saveMine() async {
    final saved = await showBankAccountSheet(
      context: context,
      wallet: context.read<MyWalletCubit>(),
    );

    if (saved && mounted) setState(() => _wantsAnother = false);
  }

  static String? Function(String?) _required(String message, {required int max}) => (value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return message;

    return text.length > max ? 'النص طويل جداً' : null;
  };

  @override
  Widget build(BuildContext context) {
    final wallet = switch (context.watch<MyWalletCubit>().state) {
      MyWalletLoaded(:final wallet) => wallet,
      _ => const EmployeeWallet(balance: '0.00'),
    };
    final saved = wallet.bankAccount;

    return BlocBuilder<WithdrawalActionCubit, WithdrawalActionState>(
      builder: (context, state) {
        final refusal = switch (state) {
          WithdrawalActionFailed(:final failure) => failure,
          _ => null,
        };

        return EmployeeWalletSheetFrame(
          title: 'طلب سحب',
          formKey: _formKey,
          children: [
            EmployeeAmountField(
              controller: _amount,
              ceiling: wallet.spendable,
              ceilingLabel: 'المتاح',
              errorText: refusal?.fieldError('amount'),
              suffix: _WholeAmountButton(
                onPressed: () => _amount.text = trimDecimals(wallet.spendable),
              ),
            ),
            SizedBox(height: 16.h),
            SegmentedButton<EmployeeWalletMethod>(
              segments: [
                for (final (method, icon) in [
                  (EmployeeWalletMethod.cash, AppIcons.cashBox),
                  (EmployeeWalletMethod.bankTransfer, AppIcons.bank),
                ])
                  ButtonSegment(value: method, label: Text(method.label), icon: Icon(icon)),
              ],
              selected: {_method},
              showSelectedIcon: false,
              expandedInsets: EdgeInsets.zero,
              onSelectionChanged: (choice) => setState(() => _method = choice.first),
            ),
            SizedBox(height: 16.h),
            if (_method == EmployeeWalletMethod.bankTransfer) ..._destination(saved, refusal),
            AppTextField(
              controller: _note,
              label: 'ملاحظة',
              prefixIcon: AppIcons.notes,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.newline,
              errorText: refusal?.fieldError('note'),
              validator: (value) =>
                  (value ?? '').trim().length > 500 ? 'الملاحظة طويلة جداً' : null,
            ),
            SizedBox(height: 16.h),
            ValueListenableBuilder(
              valueListenable: _amount,
              builder: (context, typed, _) => WalletBalanceAfter(
                balance: wallet.spendable,
                after: switch (typedEmployeeAmount(typed.text)) {
                  final amount? => subtractDecimals(wallet.spendable, amount),
                  null => null,
                },
                label: 'المتاح الآن',
                afterLabel: 'المتاح بعد الطلب',
              ),
            ),
            SizedBox(height: 24.h),
            AppButton(
              label: 'إرسال الطلب',
              icon: AppIcons.fundWithdraw,
              isLoading: state is WithdrawalActionWorking,
              onPressed: () => _submit(saved),
            ),
            SizedBox(height: 8.h),
            AppButton.outlined(label: 'إلغاء', onPressed: () => Navigator.of(context).pop()),
          ],
        );
      },
    );
  }

  /// Where a transfer goes: the saved account or another, or the way to save one.
  List<Widget> _destination(EmployeeBankAccount? saved, Failure? refusal) => [
    if (saved != null)
      _Choices(
        children: [
          _Choice(
            title: saved.bankName,
            number: LibyanIban.mask(saved.iban),
            isChosen: !_wantsAnother,
            onTap: () => setState(() => _wantsAnother = false),
          ),
          _Choice(
            title: 'حساب آخر',
            isChosen: _wantsAnother,
            onTap: () => setState(() => _wantsAnother = true),
          ),
        ],
      )
    else
      CountedEntryRow(
        icon: AppIcons.bank,
        tone: CountedEntryTone.primary,
        title: 'حفظ حسابي المصرفي',
        subtitle: 'أو اكتب حساباً لهذا الطلب وحده',
        count: null,
        trailing: AppIcons.add,
        onTap: () => unawaited(_saveMine()),
      ),
    SizedBox(height: 16.h),
    if (saved == null || _wantsAnother) ...[
      AppTextField(
        controller: _bankName,
        label: 'اسم المصرف',
        prefixIcon: AppIcons.bank,
        errorText: refusal?.fieldError('bank_name'),
        validator: _required('اسم المصرف مطلوب للحوالة', max: 100),
      ),
      SizedBox(height: 16.h),
      AppTextField(
        controller: _accountName,
        label: 'اسم صاحب الحساب',
        prefixIcon: AppIcons.person,
        errorText: refusal?.fieldError('account_name'),
        validator: _required('اسم صاحب الحساب مطلوب للحوالة', max: 150),
      ),
      SizedBox(height: 16.h),
      AppTextField(
        controller: _accountNumber,
        label: 'رقم الحساب أو الآيبان',
        prefixIcon: AppIcons.tag,
        textDirection: TextDirection.ltr,
        errorText: refusal?.fieldError('account_number'),
        validator: _required('رقم الحساب مطلوب للحوالة', max: 50),
      ),
      SizedBox(height: 16.h),
    ],
  ];
}

/// «كامل المتاح», inside the amount field: it fills in everything that can be asked for.
class _WholeAmountButton extends StatelessWidget {
  const _WholeAmountButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Padding(
      padding: EdgeInsetsDirectional.only(start: 8.w, end: 8.w),
      // Its own height: the field would stretch it from edge to edge.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            backgroundColor: scheme.secondaryContainer,
            foregroundColor: scheme.onSecondaryContainer,
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            textStyle: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          child: const Text('كامل المتاح'),
        ),
      ),
    );
  }
}

/// The accounts a transfer may go to, in one box.
class _Choices extends StatelessWidget {
  const _Choices({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14.r),
        side: BorderSide(color: context.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, choice) in children.indexed) ...[
            if (index > 0) const FundHairline(),
            choice,
          ],
        ],
      ),
    );
  }
}

/// One of the accounts a transfer may go to.
class _Choice extends StatelessWidget {
  const _Choice({required this.title, required this.isChosen, required this.onTap, this.number});

  final String title;
  final String? number;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: isChosen,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: 56.h),
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
            child: Row(
              children: [
                Icon(
                  isChosen
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 22.sp,
                  color: isChosen ? scheme.primary : scheme.outline,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (number case final number?)
                        Text(
                          number,
                          textDirection: TextDirection.ltr,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
