import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:flutter/material.dart';

/// Asks before a change moves orders of a bundle from «استلام مكتب» to «إعادة إرسال».
///
/// The server refused the change only to ask (ORDER-BUNDLES-DESIGN.md §11); [codes] are the
/// orders it named. Answers true when the clerk goes on, and the caller sends the same change
/// again with the yes.
Future<bool> confirmBundleResend(BuildContext context, List<String> codes) async {
  final answer = await showCustomDialog(
    context: context,
    title: 'ستنتقل طلبيات من المجموعة إلى «إعادة إرسال»',
    description:
        'تغيير مكان الاستلام إلى مدينة توصيل سينقل هذه الطلبيات من «استلام مكتب» إلى'
        ' «إعادة إرسال»:\n${codes.map((code) => '• $code').join('\n')}',
    confirmLabel: 'متابعة',
    cancelLabel: 'تراجع',
    severity: DialogSeverity.warning,
  );

  return answer ?? false;
}
