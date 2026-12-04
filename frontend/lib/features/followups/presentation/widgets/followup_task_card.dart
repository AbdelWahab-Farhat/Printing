import 'dart:async';

import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/customers/models/social_platform.dart';
import 'package:dayaa/features/customers/presentation/widgets/social_platform_icon.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_order_link.dart';
import 'package:dayaa/features/followups/presentation/widgets/followup_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

/// One task: who, why, how late, what happened last time — and the ways to reach them.
///
/// Read top to bottom in the order a worker decides: the customer and the reason (its colour is
/// the reason's), then what was said last time, then the row of ways to reach them ending in
/// the one action the card is for. The rarer actions — a new order, the log, the customer's
/// page — wait behind «المزيد».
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
    this.onOpenLog,
    super.key,
  });

  final FollowupTask task;

  /// «تسجيل النتيجة»; null on a colleague's list, where nothing is recorded.
  final VoidCallback? onRecord;

  /// «طلبية جديدة» — the order form on this customer; null without `orders.manage`.
  final VoidCallback? onNewOrder;

  /// «نقل» — for a manager reading a colleague's list. Takes the action slot when there is
  /// nothing to record.
  final VoidCallback? onMove;
  final VoidCallback? onOpenCustomer;

  /// The customer's «سجل المتابعة».
  final VoidCallback? onOpenLog;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final reason = scheme.reasonTone(task.reason.key);
    final lastAttempt = task.lastAttempt;
    final note = lastAttempt?.note?.trim() ?? '';

    final action = onRecord != null
        ? AppButton(label: 'تسجيل النتيجة', height: 44.h, onPressed: onRecord)
        : onMove != null
        ? AppButton.tonal(
            label: 'نقل',
            icon: AppIcons.transfer,
            height: 44.h,
            onPressed: onMove,
          )
        : null;

    return FollowupPanel(
      edge: task.isLate ? scheme.error.withValues(alpha: 0.35) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FollowupAvatar(name: task.customerName, tone: reason),
              SizedBox(width: 10.w),
              Expanded(
                child: InkWell(
                  onTap: onOpenCustomer,
                  borderRadius: BorderRadius.circular(8.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.customerName,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (_meta.isNotEmpty)
                        Text(
                          _meta.metaLine,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              _MoreMenu(
                onNewOrder: onNewOrder,
                onOpenLog: onOpenLog,
                onOpenCustomer: onOpenCustomer,
                // On a colleague's list the action slot already holds «نقل».
                onMove: onRecord != null ? onMove : null,
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              FollowupChip(label: _reasonLabel, tone: reason),
              if (task.isLate)
                FollowupChip(
                  label: followupLateLabel(task.daysLate),
                  tone: scheme.lateTone,
                ),
              if (task.noAnswerCount > 0)
                FollowupChip(
                  label: followupNoAnswerLabel(task.noAnswerCount),
                  icon: followupOutcomeIcon('no_answer'),
                  tone: scheme.outcomeTone('no_answer'),
                ),
            ],
          ),
          if (task.orderCode != null)
            FollowupOrderLink(
              orderId: task.orderId,
              orderCode: task.orderCode!,
            ),
          if (lastAttempt != null) ...[
            SizedBox(height: 10.h),
            _LastContact(attempt: lastAttempt, note: note),
          ],
          SizedBox(height: 12.h),
          FollowupContactBar(task: task, trailing: action),
        ],
      ),
    );
  }

  /// The customer's code and how long since their last order.
  List<String> get _meta => [
    if (task.customerCode != null && task.customerCode!.isNotEmpty)
      task.customerCode!,
    if (task.lastOrderAt != null)
      'آخر طلبية ${AppDates.ago(task.lastOrderAt!)}',
  ];

  /// An agreed callback carries its day; an off day may have moved it, so the agreed one wins.
  String get _reasonLabel => task.reason.key == 'callback'
      ? '${task.reason.label} · ${followupDay(task.agreedOn ?? task.dueOn)}'
      : task.reason.label;
}

/// What happened the last time, on a tinted strip: the answer, who, when, and the note.
class _LastContact extends StatelessWidget {
  const _LastContact({required this.attempt, required this.note});

  final FollowupAttempt attempt;
  final String note;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final muted = context.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.history,
                size: 16.sp,
                color: scheme.onSurfaceVariant,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  [
                    'آخر تواصل',
                    if (attempt.userName != null) attempt.userName!,
                    AppDates.shortDay(attempt.contactedAt),
                  ].metaLine,
                  style: muted,
                ),
              ),
              SizedBox(width: 6.w),
              FollowupChip(
                label: attempt.outcome.label,
                tone: scheme.outcomeTone(attempt.outcome.key),
                dense: true,
              ),
            ],
          ),
          if (note.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              note,
              style: context.textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
          ],
        ],
      ),
    );
  }
}

/// «المزيد»: the actions a worker reaches for less often than the call.
class _MoreMenu extends StatelessWidget {
  const _MoreMenu({
    this.onNewOrder,
    this.onMove,
    this.onOpenLog,
    this.onOpenCustomer,
  });

  final VoidCallback? onNewOrder;
  final VoidCallback? onMove;
  final VoidCallback? onOpenLog;
  final VoidCallback? onOpenCustomer;

  @override
  Widget build(BuildContext context) {
    final items = [
      if (onNewOrder != null) ('طلبية جديدة', AppIcons.addOrder, onNewOrder!),
      if (onMove != null) ('نقل إلى موظف آخر', AppIcons.transfer, onMove!),
      if (onOpenLog != null) ('سجل المتابعة', AppIcons.history, onOpenLog!),
      if (onOpenCustomer != null)
        ('ملف العميل', AppIcons.person, onOpenCustomer!),
    ];

    if (items.isEmpty) return const SizedBox.shrink();

    return PopupMenuButton<VoidCallback>(
      tooltip: 'المزيد',
      icon: Icon(
        Icons.more_vert_rounded,
        color: context.colorScheme.onSurfaceVariant,
      ),
      onSelected: (run) => run(),
      itemBuilder: (_) => [
        for (final (label, icon, run) in items)
          PopupMenuItem<VoidCallback>(
            value: run,
            child: Row(
              children: [
                Icon(icon, size: 20.sp),
                SizedBox(width: 12.w),
                Text(label),
              ],
            ),
          ),
      ],
    );
  }
}

/// Call, WhatsApp, Facebook, and «نسخ الرسالة» as round icon buttons, each with its name as the
/// tooltip, and each shown only when there is something to open. [trailing] fills the rest of
/// the row — the card's one action.
class FollowupContactBar extends StatelessWidget {
  const FollowupContactBar({required this.task, this.trailing, super.key});

  final FollowupTask task;
  final Widget? trailing;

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
    final scheme = context.colorScheme;
    final phone = task.phone;
    final whatsapp = _whatsapp();
    final facebook = _facebook();

    final buttons = [
      if (phone != null && phone.isNotEmpty)
        _RoundButton(
          tooltip: 'اتصال',
          onPressed: () =>
              unawaited(_open(context, Uri(scheme: 'tel', path: phone))),
          child: Icon(AppIcons.phone, size: 20.sp, color: scheme.primary),
        ),
      if (whatsapp != null)
        _RoundButton(
          tooltip: 'واتساب',
          onPressed: () => unawaited(_open(context, whatsapp)),
          child: SocialPlatformIcon(SocialPlatform.whatsapp, size: 20.sp),
        ),
      if (facebook != null)
        _RoundButton(
          tooltip: 'فيسبوك',
          onPressed: () => unawaited(_open(context, facebook)),
          child: SocialPlatformIcon(SocialPlatform.facebook, size: 20.sp),
        ),
      if (task.message.isNotEmpty)
        _RoundButton(
          tooltip: 'نسخ الرسالة',
          onPressed: () => _copy(context),
          child: Icon(
            AppIcons.copy,
            size: 20.sp,
            color: scheme.onSurfaceVariant,
          ),
        ),
    ];

    return Row(
      children: [
        for (final button in buttons) ...[button, SizedBox(width: 8.w)],
        if (trailing != null) Expanded(child: trailing!) else const Spacer(),
      ],
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.tooltip,
    required this.onPressed,
    required this.child,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: scheme.surfaceContainerLowest,
        shape: CircleBorder(side: BorderSide(color: scheme.outlineVariant)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 42.r,
            height: 42.r,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
