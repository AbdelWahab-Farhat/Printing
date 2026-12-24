import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_money_fields.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_wallet_sheet_frame.dart';
import 'package:dayaa/features/wallet/presentation/widgets/confirm_below_zero.dart';
import 'package:dayaa/features/wallet/presentation/widgets/wallet_balance_after.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

typedef EmployeeWithdrawSubmit = Future<Failure?> Function(EmployeeMoneyDraft draft);

/// «سحب» — مالٌ قبضه الموظف. لا يتجاوز رصيد المحفظة، ويُقال ذلك قبل الإرسال.
///
/// **وما في الحساب لا يُقال هنا**: يرفضه الخادم والورقة تبقى مفتوحة، فمن يسحب قد لا يملك رؤية
/// الرصيد. والرصيدُ بعد السحب يتبع كلَّ حرف. تعود `true` حين سُحب.
///
/// [mayGoBelowZero]: the person holds `users.wallet.below_zero`, so the withdrawal may exceed
/// the wallet — an advance. One that leaves the wallet negative is confirmed first.
///
/// [someIsReserved]: [balance] is then what is left beside an open request, and is called so.
Future<bool?> showEmployeeWithdrawSheet({
  required BuildContext context,
  required String balance,
  required EmployeeWithdrawSubmit onSubmit,
  bool mayGoBelowZero = false,
  bool someIsReserved = false,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _WithdrawSheet(
      balance: balance,
      onSubmit: onSubmit,
      mayGoBelowZero: mayGoBelowZero,
      someIsReserved: someIsReserved,
    ),
  );
}

class _WithdrawSheet extends StatefulWidget {
  const _WithdrawSheet({
    required this.balance,
    required this.onSubmit,
    required this.mayGoBelowZero,
    required this.someIsReserved,
  });

  /// الرصيدُ كما قرأته الصفحة. والخادمُ هو الحَكَم إن تغيّر في الأثناء.
  final String balance;
  final EmployeeWithdrawSubmit onSubmit;
  final bool mayGoBelowZero;
  final bool someIsReserved;

  @override
  State<_WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends State<_WithdrawSheet> {
  final _formKey = GlobalKey<FormState>();
  final _money = EmployeeMoneyForm();

  bool _isSaving = false;

  @override
  void dispose() {
    _money.dispose();
    super.dispose();
  }

  /// الرصيدُ لو حُفظ ما كُتب — على السلاسل لا `double`.
  String? get _after => switch (typedEmployeeAmount(_money.amount.text)) {
    final amount? => subtractDecimals(widget.balance, amount),
    null => null,
  };

  Future<void> _submit() async {
    if (_isSaving) return;

    final needsReceipt = _money.needsReceipt;

    if (needsReceipt) _money.markReceiptMissed();

    if (!(_formKey.currentState?.validate() ?? false) || needsReceipt) return;

    if (!await confirmBelowZero(context, _after)) return;
    if (!mounted) return;

    setState(() => _isSaving = true);

    final failure = await widget.onSubmit(_money.draft());

    if (!mounted) return;

    if (failure != null) {
      setState(() => _isSaving = false);
      context.showFailure(failure);

      return;
    }

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return EmployeeWalletSheetFrame(
      title: 'سحب',
      formKey: _formKey,
      children: [
        EmployeeMoneyFields(
          form: _money,
          incoming: false,
          ceiling: widget.mayGoBelowZero ? null : widget.balance,
          ceilingLabel: widget.someIsReserved ? 'المتاح' : 'في المحفظة',
        ),
        SizedBox(height: 16.h),
        ListenableBuilder(
          listenable: _money.amount,
          builder: (context, _) => WalletBalanceAfter(
            balance: widget.balance,
            after: _after,
            label: widget.someIsReserved ? 'المتاح الآن' : 'الرصيد الحالي',
            afterLabel: widget.someIsReserved ? 'المتاح بعد السحب' : 'الرصيد بعد السحب',
          ),
        ),
        SizedBox(height: 24.h),
        AppButton(
          label: 'سحب',
          icon: AppIcons.fundWithdraw,
          isLoading: _isSaving,
          onPressed: _submit,
        ),
        SizedBox(height: 8.h),
        AppButton.outlined(label: 'إلغاء', onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}
