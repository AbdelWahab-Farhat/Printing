import 'dart:async';

import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_action_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_wallet_sheet_frame.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_action_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_parts.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_account_picker.dart';
import 'package:dayaa/features/wallet/presentation/widgets/wallet_receipt_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «اعتماد وصرف»: pays [request] in full, by the method it asked for.
///
/// The treasury's own choice of account is named and may be changed. A transfer shows the account
/// it goes to, ready to copy, and needs its receipt.
Future<WithdrawalAnswer?> showApproveWithdrawalSheet({
  required BuildContext context,
  required WithdrawalRequest request,
}) {
  return showWithdrawalActionSheet(
    context: context,
    fields: const {'treasury_account_id', 'reference'},
    sheet: _ApproveSheet(request: request),
  );
}

class _ApproveSheet extends StatefulWidget {
  const _ApproveSheet({required this.request});

  final WithdrawalRequest request;

  @override
  State<_ApproveSheet> createState() => _ApproveSheetState();
}

class _ApproveSheetState extends State<_ApproveSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reference = TextEditingController();

  int? _accountId;
  PickedFile? _receipt;
  bool _receiptWasMissed = false;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  Future<void> _pickReceipt() async {
    final file = await pickWalletReceipt(context);

    if (file != null && mounted) setState(() => _receipt = file);
  }

  void _submit() {
    final needsReceipt = widget.request.isTransfer && _receipt == null;

    if (needsReceipt) setState(() => _receiptWasMissed = true);

    if (!(_formKey.currentState?.validate() ?? false) || needsReceipt) return;

    final reference = _reference.text.trim();

    unawaited(
      context.read<WithdrawalActionCubit>().approve(
        widget.request.id,
        WithdrawalApprovalDraft(
          treasuryAccountId: _accountId,
          reference: reference.isEmpty ? null : reference,
          receiptPath: _receipt?.path,
          receiptFilename: _receipt?.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;

    return BlocBuilder<WithdrawalActionCubit, WithdrawalActionState>(
      builder: (context, state) {
        final refusal = switch (state) {
          WithdrawalActionFailed(:final failure) => failure,
          _ => null,
        };

        return EmployeeWalletSheetFrame(
          title: 'اعتماد وصرف',
          formKey: _formKey,
          children: [
            _Payee(request: request),
            SizedBox(height: 16.h),
            TreasuryAccountPicker(
              method: request.method,
              incoming: false,
              value: _accountId,
              onChanged: (id) => setState(() => _accountId = id),
              errorText: refusal?.fieldError('treasury_account_id'),
            ),
            if (request.isTransfer) ...[
              SizedBox(height: 16.h),
              WalletReceiptRow(
                receipt: _receipt,
                isMissing: _receiptWasMissed && _receipt == null,
                onPick: _pickReceipt,
                onClear: () => setState(() => _receipt = null),
              ),
            ],
            SizedBox(height: 16.h),
            AppTextField(
              controller: _reference,
              label: 'رقم المرجع',
              prefixIcon: AppIcons.tag,
              errorText: refusal?.fieldError('reference'),
              validator: (value) =>
                  (value ?? '').trim().length > 100 ? 'رقم المرجع طويل جداً' : null,
            ),
            SizedBox(height: 24.h),
            AppButton(
              label: 'اعتماد وصرف',
              icon: AppIcons.fundWithdraw,
              isLoading: state is WithdrawalActionWorking,
              onPressed: _submit,
            ),
            SizedBox(height: 8.h),
            AppButton.outlined(label: 'إلغاء', onPressed: () => Navigator.of(context).pop()),
          ],
        );
      },
    );
  }
}

/// Who is paid, how much and how, and the account a transfer goes to.
class _Payee extends StatelessWidget {
  const _Payee({required this.request});

  final WithdrawalRequest request;

  @override
  Widget build(BuildContext context) {
    final employee = request.employee?.name;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // On an employee's own wallet page the name is already the page's title.
        WithdrawalHeadline(
          title: employee ?? request.methodLabel,
          subtitle: employee == null ? null : request.methodLabel,
          amount: request.amount,
        ),
        if (request.accountNumber != null) ...[
          SizedBox(height: 12.h),
          WithdrawalAccount(request: request),
        ],
      ],
    );
  }
}
