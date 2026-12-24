import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/features/employee_wallet/models/libyan_iban.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_parts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «الحساب المصرفي» on «محفظتي»: the saved account with «إدارة» beside the title, or the
/// invitation to add one.
class BankAccountSection extends StatelessWidget {
  const BankAccountSection({required this.account, required this.onManage, super.key});

  final EmployeeBankAccount? account;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(minHeight: 44.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'الحساب المصرفي',
                  style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              if (account != null) TextButton(onPressed: onManage, child: const Text('إدارة')),
            ],
          ),
        ),
        if (account case final account?)
          _Saved(account: account)
        else
          WalletSurface(
            onTap: onManage,
            child: Row(
              children: [
                Icon(AppIcons.add, size: 20.sp, color: context.colorScheme.primary),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'أضف حسابك المصرفي',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Saved extends StatelessWidget {
  const _Saved({required this.account});

  final EmployeeBankAccount account;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return WalletSurface(
      child: Row(
        children: [
          Icon(AppIcons.bank, size: 22.sp, color: scheme.primary),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  account.bankName,
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 2.h),
                Text(
                  account.accountName,
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                SizedBox(height: 2.h),
                Text(
                  LibyanIban.mask(account.iban),
                  textDirection: TextDirection.ltr,
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
