import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:flutter/material.dart';

/// The schedule's confirmation dialogs, one function each.
///
/// Each answers `true` only on an explicit confirm: a dismissed dialog is a no.

/// Asks before closing the schedule and opening the next with what is unfinished.
///
/// [carried] is how many incomplete entries still on the press road go over; [leftBehind] are
/// those that left it and stay in the closed schedule. Each is named with its status, so no
/// order drops out unseen; with none, the dialog reads as one sentence.
Future<bool> confirmRollOver(
  BuildContext context, {
  required int carried,
  required List<PrintScheduleEntry> leftBehind,
}) async {
  final confirmed = await showCustomDialog(
    context: context,
    title: 'جدول جديد وترحيل المتبقي؟',
    description: [
      'ستُرحّل $carried طلبية غير مكتملة إلى الجدول الجديد بنفس ترتيبها.',
      if (leftBehind.isNotEmpty) '${leftBehind.length} طلبية خرجت من مسار الطباعة لن تُرحّل:',
      for (final entry in leftBehind)
        '${entry.orderCode ?? '#${entry.orderId}'} — '
            '${entry.archived ? 'محذوفة' : entry.status?.label ?? 'غير معروفة'}',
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
