import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/widgets/counted_entry_row.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/withdrawal_request_parts.dart';
import 'package:flutter/material.dart';

/// «الحساب المصرفي» on «محفظتي»: one row that names the saved account and opens it, or invites
/// the employee to add one.
class BankAccountSection extends StatelessWidget {
  const BankAccountSection({required this.account, required this.onManage, super.key});

  final EmployeeBankAccount? account;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return CountedEntryRow(
      icon: AppIcons.bank,
      tone: CountedEntryTone.primary,
      title: 'الحساب المصرفي',
      subtitle: switch (account) {
        final account? => '${account.bankName} · ${accountHint(account.iban)}',
        null => 'أضف حسابك المصرفي',
      },
      count: null,
      trailing: account == null ? AppIcons.add : null,
      onTap: onManage,
    );
  }
}
