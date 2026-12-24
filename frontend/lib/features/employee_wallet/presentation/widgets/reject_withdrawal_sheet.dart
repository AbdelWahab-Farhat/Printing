import 'dart:async';

import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/core/widgets/app_text_field.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/withdrawal_action_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_wallet_sheet_frame.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_action_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «رفض الطلب»: whose it is and how much, then a reason, because the employee reads it.
Future<WithdrawalAnswer?> showRejectWithdrawalSheet({
  required BuildContext context,
  required WithdrawalRequest request,
}) {
  return showWithdrawalActionSheet(
    context: context,
    fields: const {'reason'},
    sheet: _RejectSheet(request: request),
  );
}

class _RejectSheet extends StatefulWidget {
  const _RejectSheet({required this.request});

  final WithdrawalRequest request;

  @override
  State<_RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<_RejectSheet> {
  final _formKey = GlobalKey<FormState>();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  static String? _validate(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'سبب الرفض مطلوب';

    return text.length > 500 ? 'السبب طويل جداً' : null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    unawaited(
      context.read<WithdrawalActionCubit>().reject(widget.request.id, reason: _reason.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WithdrawalActionCubit, WithdrawalActionState>(
      builder: (context, state) => EmployeeWalletSheetFrame(
        title: 'رفض طلب السحب',
        formKey: _formKey,
        children: [
          WalletSurface(child: WithdrawalPersonHeading(request: widget.request)),
          SizedBox(height: 16.h),
          AppTextField(
            controller: _reason,
            label: 'سبب الرفض',
            prefixIcon: AppIcons.notes,
            autofocus: true,
            maxLines: 3,
            textInputAction: TextInputAction.newline,
            errorText: switch (state) {
              WithdrawalActionFailed(:final failure) => failure.fieldError('reason'),
              _ => null,
            },
            validator: _validate,
          ),
          SizedBox(height: 24.h),
          AppButton(
            label: 'رفض الطلب',
            icon: AppIcons.close,
            isLoading: state is WithdrawalActionWorking,
            onPressed: _submit,
          ),
          SizedBox(height: 8.h),
          AppButton.outlined(label: 'رجوع', onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}
