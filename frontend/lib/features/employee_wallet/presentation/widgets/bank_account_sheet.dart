import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/employee_wallet/models/libyan_iban.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/bank_account_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_wallet_sheet_frame.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/wallet_danger_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The reader's own bank account: saved, changed or removed.
///
/// What the server answers goes to [wallet] at once, so whatever is behind the sheet already
/// carries the account when it closes. Answers whether something was written.
///
/// **A sheet left while its write is on its way still tells [wallet]**: an account changed and
/// never shown would leave the next transfer going to the one it replaced. After a failure the
/// wallet is read again, because an answer that was lost may have been a yes.
Future<bool> showBankAccountSheet({
  required BuildContext context,
  required MyWalletCubit wallet,
}) async {
  final account = sl<BankAccountCubit>();

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider.value(
      value: account,
      child: _BankAccountSheet(wallet: wallet),
    ),
  );

  final wasLeft = account.state.isBusy;
  final ended = wasLeft ? await account.stream.firstWhere((state) => !state.isBusy) : account.state;

  await account.close();

  switch (ended) {
    case BankAccountDone(wallet: final written):
      wallet.show(written);

      return true;
    case BankAccountFailed(:final failure):
      if (wasLeft && context.mounted) context.showFailure(failure);
      if (!wallet.isClosed) unawaited(wallet.load());

      return false;
    case _:
      return false;
  }
}

class _BankAccountSheet extends StatefulWidget {
  const _BankAccountSheet({required this.wallet});

  final MyWalletCubit wallet;

  @override
  State<_BankAccountSheet> createState() => _BankAccountSheetState();
}

class _BankAccountSheetState extends State<_BankAccountSheet> {
  static const Set<String> _fields = {'account_name', 'bank_name', 'iban'};

  final _formKey = GlobalKey<FormState>();

  late final EmployeeBankAccount? _saved = switch (widget.wallet.state) {
    MyWalletLoaded(:final wallet) => wallet.bankAccount,
    _ => null,
  };

  late final _accountName = TextEditingController(text: _saved?.accountName);
  late final _bankName = TextEditingController(text: _saved?.bankName);
  late final _iban = TextEditingController(
    text: switch (_saved) {
      final saved? => LibyanIban.grouped(saved.iban),
      null => null,
    },
  );

  @override
  void dispose() {
    _accountName.dispose();
    _bankName.dispose();
    _iban.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    unawaited(
      context.read<BankAccountCubit>().save(
        EmployeeBankAccount(
          accountName: _accountName.text.trim(),
          bankName: _bankName.text.trim(),
          iban: _iban.text,
        ),
      ),
    );
  }

  Future<void> _remove() async {
    final cubit = context.read<BankAccountCubit>();
    final confirmed = await showDestructiveDialog(
      context: context,
      title: 'إزالة الحساب المصرفي',
      description: 'لن يتغيّر أي طلب سحب أُرسل من قبل.',
      confirmLabel: 'إزالة',
    );

    if (confirmed ?? false) await cubit.remove();
  }

  void _listen(BuildContext context, BankAccountState state) {
    final route = ModalRoute.of(context);
    // On its way out already: closing again would close the page under it.
    if (route == null || !route.isActive) return;

    switch (state) {
      case BankAccountDone(:final wallet):
        widget.wallet.show(wallet);
        Navigator.of(context)
          ..popUntil((above) => above == route)
          ..pop();
      case BankAccountFailed(:final failure) when failure.hasErrorsBeyond(_fields):
        context.showFailure(failure);
      case _:
        break;
    }
  }

  static String? Function(String?) _required(String message, {required int max}) => (value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return message;

    return text.length > max ? 'النص طويل جداً' : null;
  };

  static String? _checkIban(String? value) {
    final iban = LibyanIban.normalize(value ?? '');
    if (iban.isEmpty) return 'رقم الآيبان مطلوب';

    return LibyanIban.isValid(iban) ? null : 'رقم الآيبان غير صحيح، راجعه رقماً رقماً';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BankAccountCubit, BankAccountState>(
      listener: _listen,
      builder: (context, state) {
        final refusal = switch (state) {
          BankAccountFailed(:final failure) => failure,
          _ => null,
        };

        return EmployeeWalletSheetFrame(
          title: 'الحساب المصرفي',
          titleAction: _saved == null
              ? null
              : WalletDangerButton(
                  label: 'إزالة',
                  icon: AppIcons.delete,
                  isLoading: state is BankAccountRemoving,
                  onPressed: state is BankAccountSaving ? null : () => unawaited(_remove()),
                ),
          formKey: _formKey,
          children: [
            AppTextField(
              controller: _accountName,
              label: 'اسم صاحب الحساب',
              prefixIcon: AppIcons.person,
              errorText: refusal?.fieldError('account_name'),
              validator: _required('اسم صاحب الحساب مطلوب', max: 150),
            ),
            SizedBox(height: 16.h),
            AppTextField(
              controller: _bankName,
              label: 'اسم المصرف',
              prefixIcon: AppIcons.bank,
              errorText: refusal?.fieldError('bank_name'),
              validator: _required('اسم المصرف مطلوب', max: 100),
            ),
            SizedBox(height: 16.h),
            ValueListenableBuilder(
              valueListenable: _iban,
              builder: (context, typed, _) => AppTextField(
                controller: _iban,
                label: 'رقم الآيبان (IBAN)',
                hint: 'LY',
                prefixIcon: AppIcons.tag,
                suffix: LibyanIban.isValid(LibyanIban.normalize(typed.text))
                    ? Icon(
                        AppIcons.numberIsRight,
                        size: 22.sp,
                        color: context.colorScheme.paid,
                        semanticLabel: 'رقم صحيح',
                      )
                    : null,
                textDirection: TextDirection.ltr,
                textInputAction: TextInputAction.done,
                errorText: refusal?.fieldError('iban'),
                validator: _checkIban,
                onSubmitted: (_) => _save(),
              ),
            ),
            SizedBox(height: 24.h),
            AppButton(
              label: 'حفظ الحساب',
              isLoading: state is BankAccountSaving,
              onPressed: state is BankAccountRemoving ? null : _save,
            ),
            SizedBox(height: 8.h),
            AppButton.outlined(label: 'رجوع', onPressed: () => Navigator.of(context).pop()),
          ],
        );
      },
    );
  }
}
