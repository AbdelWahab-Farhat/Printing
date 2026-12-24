import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/approve_withdrawal_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/reject_withdrawal_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_action_sheet.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «رفض» and «اعتماد وصرف» under a request, in the queue and on an employee's wallet page.
///
/// **The server says who may decide** (`can_decide`). To an approver it refuses their own request,
/// and this says so instead of leaving them to look for the buttons.
class WithdrawalDecision extends StatelessWidget {
  const WithdrawalDecision({required this.request, required this.onAnswer, super.key});

  final WithdrawalRequest request;

  /// The page draws what came of it: it outlives this row, which may be gone by then.
  final ValueChanged<WithdrawalAnswer> onAnswer;

  /// Whether there is anything to draw, so a card leaves no gap for nothing.
  static bool showFor(WithdrawalRequest request) => request.canDecide || _isOwn(request);

  static bool _isOwn(WithdrawalRequest request) {
    final session = sl<Session>();

    return request.isPending &&
        session.isSelf(request.userId) &&
        session.can(AppPermission.approveEmployeeWithdrawals);
  }

  Future<void> _ask(Future<WithdrawalAnswer?> sheet) async {
    final answer = await sheet;

    if (answer != null) onAnswer(answer);
  }

  @override
  Widget build(BuildContext context) {
    if (!request.canDecide) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: WithdrawalLine(icon: AppIcons.awaitingReview, text: 'طلبك أنت، ويبتّ فيه شخص آخر'),
      );
    }

    return Row(
      children: [
        Expanded(
          child: AppButton.outlined(
            label: 'رفض',
            height: 44.h,
            onPressed: () =>
                unawaited(_ask(showRejectWithdrawalSheet(context: context, request: request))),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          flex: 2,
          child: AppButton(
            label: 'اعتماد وصرف',
            height: 44.h,
            onPressed: () =>
                unawaited(_ask(showApproveWithdrawalSheet(context: context, request: request))),
          ),
        ),
      ],
    );
  }
}
