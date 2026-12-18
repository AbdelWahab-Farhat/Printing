import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:flutter/material.dart';

/// The schedule's confirmation dialogs, one function each.
///
/// Each answers `true` only on an explicit confirm: a dismissed dialog is a no.

/// Asks before closing the schedule and opening the next with what is unfinished.
///
/// [carried] is how many incomplete entries still on the press road go over; [leftBehind] is
/// how many left it and stay in the closed schedule. The second line appears only when it is
/// not zero, so the common case reads as one sentence.
Future<bool> confirmRollOver(
  BuildContext context, {
  required int carried,
  required int leftBehind,
}) async {
  final confirmed = await showCustomDialog(
    context: context,
    title: 'جدول جديد وترحيل المتبقي؟',
    description: [
      'ستُرحّل $carried طلبية غير مكتملة إلى الجدول الجديد بنفس ترتيبها.',
      if (leftBehind > 0) '$leftBehind طلبية خرجت من مسار الطباعة لن تُرحّل.',
    ].join('\n'),
    confirmLabel: 'تأكيد',
    cancelLabel: 'إلغاء',
  );

  return confirmed ?? false;
}

/// Asks before taking an entry out of the schedule. The order itself is not touched.
Future<bool> confirmRemove(BuildContext context, {required String orderCode}) async {
  final confirmed = await showCustomDialog(
    context: context,
    title: 'إزالة الطلبية $orderCode من الجدول؟',
    description: 'تبقى على حالتها ويمكن إضافتها مجدداً.',
    confirmLabel: 'تأكيد',
    cancelLabel: 'إلغاء',
  );

  return confirmed ?? false;
}

/// Asks before closing the schedule for good.
///
/// [incomplete] is how many entries are not finished; they leave the schedule and keep their
/// status. At zero the body says so instead of announcing none.
Future<bool> confirmClose(
  BuildContext context, {
  required String displayNumber,
  required int incomplete,
}) async {
  final confirmed = await showCustomDialog(
    context: context,
    title: 'إغلاق الجدول #$displayNumber؟',
    description: incomplete > 0
        ? '$incomplete طلبية غير مكتملة ستخرج من الجدول وتبقى على حالتها.'
        : 'كل الطلبيات مكتملة.',
    confirmLabel: 'تأكيد',
    cancelLabel: 'إلغاء',
  );

  return confirmed ?? false;
}
