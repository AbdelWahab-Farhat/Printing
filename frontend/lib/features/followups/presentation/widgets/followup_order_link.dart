import 'dart:async';

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// «الطلبية 1338» on a follow-up line — the order a «تم إنشاء طلب» is linked to.
///
/// A link to the order for somebody who may see orders; plain text for anybody else, whom the
/// order screen would only refuse. Used on «سجل المتابعة» and on «المنجزة اليوم», so the number
/// behaves the same wherever it shows. Inside a tappable card the link wins the tap; the rest of
/// the card keeps its own.
class FollowupOrderLink extends StatelessWidget {
  const FollowupOrderLink({required this.orderCode, this.orderId, super.key});

  final String orderCode;

  /// Null on a line the server sent without it — the number is then shown, not offered.
  final int? orderId;

  @override
  Widget build(BuildContext context) {
    final id = orderId;
    final label = 'الطلبية $orderCode';
    final style = context.textTheme.bodySmall;

    if (id == null || !sl<Session>().can(AppPermission.viewOrders)) {
      return Text(
        label,
        style: style?.copyWith(color: context.colorScheme.onSurfaceVariant),
      );
    }

    return InkWell(
      onTap: () => unawaited(context.push<void>(Routes.order(id))),
      borderRadius: BorderRadius.circular(6.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        child: Text(
          label,
          style: style?.copyWith(
            color: context.colorScheme.primary,
            fontWeight: FontWeight.w700,
            decoration: TextDecoration.underline,
            decorationColor: context.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
