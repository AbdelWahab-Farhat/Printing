import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:flutter/material.dart';

/// Asks before a debit that leaves a wallet below zero — reachable only by someone holding
/// `customers.wallet.below_zero` or `users.wallet.below_zero`.
///
/// [after] is the balance the debit would leave. Returns `true` when it stays at or above zero,
/// or when the person confirmed. The debt is named as «دَين» with a positive figure, not a minus
/// sign inside Arabic text, which the bidi algorithm would move to the wrong side.
Future<bool> confirmBelowZero(BuildContext context, String? after) async {
  if (after == null || !after.startsWith('-')) return true;

  final confirmed = await showCustomDialog(
    context: context,
    title: 'الرصيد سيصبح تحت الصفر',
    description: 'سيصبح على المحفظة دَين ${after.substring(1).grouped} د.ل. متأكد؟',
    severity: DialogSeverity.warning,
    confirmLabel: 'متابعة',
  );

  return confirmed ?? false;
}
