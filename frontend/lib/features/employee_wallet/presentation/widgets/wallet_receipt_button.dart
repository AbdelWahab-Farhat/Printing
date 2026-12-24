import 'dart:async';

import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/widgets/receipt_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «عرض الواصل»: a picture opens full screen here, a PDF in whatever the phone opens PDFs with.
///
/// Drawn only where the server sent a receipt. Who may see one is the server's to say.
class WalletReceiptButton extends StatelessWidget {
  const WalletReceiptButton({required this.receipt, super.key});

  final Receipt receipt;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => unawaited(showReceipt(context, receipt)),
      icon: Icon(receipt.isImage ? AppIcons.photos : AppIcons.pdf, size: 16.sp),
      label: const Text('عرض الواصل'),
      style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: EdgeInsets.zero),
    );
  }
}
