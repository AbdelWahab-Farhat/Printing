import 'dart:async';

import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/customers/models/social_platform.dart';
import 'package:dayaa/features/customers/presentation/widgets/social_platform_icon.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

/// One task: who, why, how late, what happened last time — and the ways to reach them.
///
/// **Reaching the customer records nothing.** Calling, opening WhatsApp and copying the message
/// are conveniences; only «تسجيل النتيجة» writes to the log (R5).
class FollowupTaskCard extends StatelessWidget {
  const FollowupTaskCard({
    required this.task,
    this.onRecord,
    this.onNewOrder,
    this.onMove,
    this.onOpenCustomer,
    super.key,
  });

  final FollowupTask task;

  /// «تسجيل النتيجة»; null on a colleague's list, where nothing is recorded.
  final VoidCallback? onRecord;

  /// «طلبية جديدة» — the order form on this customer; null without `orders.manage`.
  final VoidCallback? onNewOrder;

  /// «نقل» — for a manager reading a colleague's list.
  final VoidCallback? onMove;
  final VoidCallback? onOpenCustomer;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final lastAttempt = task.lastAttempt;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(14.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onOpenCustomer,
                    child: Text(
                      task.customerName,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                _Chip(label: task.reason.label, color: scheme.primaryContainer),
                if (task.isLate) ...[
                  SizedBox(width: 6.w),
                  _Chip(
                    label: task.daysLate == 1
                        ? 'متأخرة يوم'
                        : 'متأخرة ${task.daysLate} أيام',
                    color: scheme.errorContainer,
                  ),
                ],
              ],
            ),
            SizedBox(height: 6.h),
            ..._facts(context),
            if (lastAttempt != null)
              _Fact(
                icon: AppIcons.history,
                text:
                    'آخر تواصل: ${lastAttempt.outcome.label} — '
                    '${AppDates.day(lastAttempt.contactedAt)}'
                    '${lastAttempt.userName == null ? '' : ' (${lastAttempt.userName})'}',
              ),
            if (lastAttempt?.note != null &&
                lastAttempt!.note!.trim().isNotEmpty)
              _Fact(icon: AppIcons.comments, text: lastAttempt.note!),
            SizedBox(height: 10.h),
            FollowupContactBar(task: task),
            if (onRecord != null || onNewOrder != null || onMove != null)
              SizedBox(height: 10.h),
            Row(
              children: [
                if (onRecord != null)
                  Expanded(
                    child: AppButton(
                      label: 'تسجيل النتيجة',
                      onPressed: onRecord,
                    ),
                  ),
                if (onRecord != null && onNewOrder != null)
                  SizedBox(width: 8.w),
                if (onNewOrder != null)
                  Expanded(
                    child: AppButton.tonal(
                      label: 'طلبية جديدة',
                      onPressed: onNewOrder,
                    ),
                  ),
                if (onMove != null)
                  Expanded(
                    child: AppButton.tonal(label: 'نقل', onPressed: onMove),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _facts(BuildContext context) => [
    if (task.phone != null && task.phone!.isNotEmpty)
      _Fact(icon: AppIcons.phone, text: task.phone!),
    if (task.orderCode != null)
      _Fact(icon: AppIcons.orders, text: 'الطلبية ${task.orderCode}'),
    if (task.agreedOn != null)
      _Fact(
        icon: AppIcons.today,
        text: 'الموعد المتفق عليه ${AppDates.day(task.agreedOn!)}',
      ),
    if (task.lastOrderAt != null)
      _Fact(
        icon: AppIcons.elapsed,
        text: 'آخر طلبية ${AppDates.ago(task.lastOrderAt!)}',
      ),
    if (task.noAnswerCount > 0)
      _Fact(icon: AppIcons.phone, text: 'لم يرد ${task.noAnswerCount} مرة'),
  ];
}

/// Call, WhatsApp, Facebook, and «نسخ الرسالة». Each shows only when there is something to open.
class FollowupContactBar extends StatelessWidget {
  const FollowupContactBar({required this.task, super.key});

  final FollowupTask task;

  /// A WhatsApp chat on the customer's number: their WhatsApp link if they gave one, else
  /// `wa.me` on the phone written internationally (0912345678 → 218912345678).
  Uri? _whatsapp() {
    final link = task.linkOn(SocialPlatform.whatsapp);
    if (link != null) {
      return Uri.tryParse(link.startsWith('http') ? link : 'https://$link');
    }

    final digits = task.phone?.replaceAll(RegExp(r'\D'), '') ?? '';
    if (digits.isEmpty) return null;

    final international = digits.startsWith('0') && digits.length == 10
        ? '218${digits.substring(1)}'
        : digits;

    return Uri.parse('https://wa.me/$international');
  }

  Uri? _facebook() {
    final link = task.linkOn(SocialPlatform.facebook);

    return link == null
        ? null
        : Uri.tryParse(link.startsWith('http') ? link : 'https://$link');
  }

  Future<void> _open(BuildContext context, Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (opened || !context.mounted) return;

    context.showError('تعذّر الفتح');
  }

  void _copy(BuildContext context) {
    unawaited(Clipboard.setData(ClipboardData(text: task.message)));
    context.showSuccess('تم نسخ الرسالة — عدّلها قبل الإرسال إن شئت');
  }

  @override
  Widget build(BuildContext context) {
    final phone = task.phone;
    final whatsapp = _whatsapp();
    final facebook = _facebook();

    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        if (phone != null && phone.isNotEmpty)
          OutlinedButton.icon(
            onPressed: () =>
                unawaited(_open(context, Uri(scheme: 'tel', path: phone))),
            icon: Icon(AppIcons.phone, size: 18.sp),
            label: const Text('اتصال'),
          ),
        if (whatsapp != null)
          OutlinedButton.icon(
            onPressed: () => unawaited(_open(context, whatsapp)),
            icon: SocialPlatformIcon(SocialPlatform.whatsapp, size: 18.sp),
            label: const Text('واتساب'),
          ),
        if (facebook != null)
          OutlinedButton.icon(
            onPressed: () => unawaited(_open(context, facebook)),
            icon: SocialPlatformIcon(SocialPlatform.facebook, size: 18.sp),
            label: const Text('فيسبوك'),
          ),
        if (task.message.isNotEmpty)
          OutlinedButton.icon(
            onPressed: () => _copy(context),
            icon: Icon(AppIcons.copy, size: 18.sp),
            label: const Text('نسخ الرسالة'),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = context.colorScheme.onSurfaceVariant;

    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16.sp, color: muted),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              text,
              style: context.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: context.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
