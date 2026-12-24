import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A quiet red action beside what it undoes: «إلغاء الطلب», «إزالة». What it does is always
/// confirmed first.
///
/// Busy, it keeps its colour and takes no tap, like the app's other buttons: one that greys out
/// halfway looks broken.
class WalletDangerButton extends StatelessWidget {
  const WalletDangerButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final IconData icon;

  /// Null when it is not available at all.
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final ink = context.colorScheme.error;

    return IgnorePointer(
      ignoring: isLoading,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: isLoading
            ? SizedBox.square(
                dimension: 18.sp,
                child: CircularProgressIndicator(strokeWidth: 2, color: ink),
              )
            : Icon(icon, size: 18.sp),
        label: Text(label),
        style: TextButton.styleFrom(
          foregroundColor: ink,
          padding: EdgeInsets.symmetric(horizontal: 4.w),
          textStyle: context.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
