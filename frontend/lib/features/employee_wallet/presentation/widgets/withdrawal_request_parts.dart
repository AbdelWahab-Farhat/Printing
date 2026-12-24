import 'dart:async';

import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/receipt_viewer.dart';
import 'package:dayaa/features/employee_wallet/models/libyan_iban.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/wallet_receipt_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The pieces a withdrawal request is drawn from, on «محفظتي», in the queue and on an employee's
/// wallet page, so the three read alike.

/// «قيد المراجعة», «تم الصرف», «مرفوض», «ملغى» — or «أُلغي الصرف» for a payment that was undone.
class WithdrawalStatusChip extends StatelessWidget {
  const WithdrawalStatusChip({required this.request, super.key});

  final WithdrawalRequest request;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final (fill, ink) = switch (request.status) {
      _ when request.isPayoutReversed => (scheme.errorContainer, scheme.onErrorContainer),
      'pending' => (scheme.warnContainer, scheme.onWarnContainer),
      'approved' => (scheme.paidContainer, scheme.onPaidContainer),
      'rejected' => (scheme.errorContainer, scheme.onErrorContainer),
      _ => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(999.r)),
      child: Text(
        request.isPayoutReversed ? 'أُلغي الصرف' : request.statusLabel,
        style: context.textTheme.labelMedium?.copyWith(color: ink, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Whose request it is, or how it is paid, facing how much. When the two do not fit side by side —
/// a long name, a large amount, large text — the amount goes on its own line, whole.
class WithdrawalHeadline extends StatelessWidget {
  const WithdrawalHeadline({required this.title, required this.amount, this.subtitle, super.key});

  final String title;
  final String amount;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10.w,
          runSpacing: 2.h,
          children: [
            Text(title, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            // Read from the left inside a card laid out from the right.
            Text(
              '${amount.grouped} د.ل',
              textDirection: TextDirection.ltr,
              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        if (subtitle case final subtitle?)
          Text(
            subtitle,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// A glyph, then a line of quiet text that may wrap.
class WithdrawalLine extends StatelessWidget {
  const WithdrawalLine({required this.icon, required this.text, this.ink, super.key});

  final IconData icon;
  final String text;
  final Color? ink;

  @override
  Widget build(BuildContext context) {
    final color = ink ?? context.colorScheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: Icon(icon, size: 15.sp, color: color),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(text, style: context.textTheme.bodySmall?.copyWith(color: color)),
        ),
      ],
    );
  }
}

/// «أُرسل اليوم 10:42 ص», then what was decided and why, and the receipt of what was paid.
class WithdrawalRequestFacts extends StatelessWidget {
  const WithdrawalRequestFacts({required this.request, this.showAccount = true, super.key});

  final WithdrawalRequest request;

  /// Off where the account is drawn on its own, with a copy button.
  final bool showAccount;

  static String _when(DateTime at) => '${at.relativeDayLabel} ${at.timeLabel}';

  String? get _account {
    final number = request.accountNumber;
    if (!showAccount || number == null) return null;

    // Isolated, so the number keeps its order inside the Arabic line.
    return [?request.bankName, '\u2066${LibyanIban.mask(number)}\u2069'].join(' · ');
  }

  String? get _decided {
    final at = request.decidedAt;
    if (at == null || request.isPending) return null;

    return [?request.decider?.name, _when(at)].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final lines = [
      if (request.createdAt case final at?)
        WithdrawalLine(icon: AppIcons.elapsed, text: 'أُرسل ${_when(at)}'),
      if (_account case final account?) WithdrawalLine(icon: AppIcons.bank, text: account),
      if (request.note case final note?) WithdrawalLine(icon: AppIcons.notes, text: note),
      if (_decided case final decided?)
        WithdrawalLine(icon: AppIcons.paymentReviewed, text: decided),
      if (request.rejectionReason case final reason?)
        WithdrawalLine(
          icon: AppIcons.error,
          text: 'سبب الرفض: $reason',
          ink: context.colorScheme.error,
        ),
      if (request.hasReceipt)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: WalletReceiptButton(
            receipt: Receipt(
              cacheKey: 'withdrawal-request-receipt-${request.id}',
              url: request.receiptUrl,
              isImage: request.receiptIsImage,
              filename: request.receiptFilename,
            ),
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, line) in lines.indexed) ...[if (index > 0) SizedBox(height: 5.h), line],
      ],
    );
  }
}

/// Where a transfer goes, for whoever sends it: the whole number, in fours, with a copy button.
///
/// A reader who does not pay is sent a masked number, and there is nothing to copy in it.
class WithdrawalAccount extends StatelessWidget {
  const WithdrawalAccount({required this.request, super.key});

  final WithdrawalRequest request;

  void _copy(BuildContext context, String number) {
    unawaited(Clipboard.setData(ClipboardData(text: number)));
    context.showSuccess('نُسخ رقم الحساب');
  }

  @override
  Widget build(BuildContext context) {
    final number = request.accountNumber;
    if (number == null) return const SizedBox.shrink();

    final scheme = context.colorScheme;
    final isWhole = LibyanIban.mask(number) != number;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 8.h, isWhole ? 2.w : 12.w, 8.h),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  [?request.bankName, ?request.accountName].join(' · '),
                  style: context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                SizedBox(height: 2.h),
                // Wraps on a narrow phone: a number cut short would be read out wrong.
                Text(
                  LibyanIban.grouped(number),
                  textDirection: TextDirection.ltr,
                  style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          if (isWhole)
            IconButton(
              tooltip: 'نسخ رقم الحساب',
              icon: Icon(AppIcons.copy, size: 18.sp, color: scheme.primary),
              onPressed: () => _copy(context, number),
            ),
        ],
      ),
    );
  }
}

/// The surface a request, or the bank account, is drawn on.
class WalletSurface extends StatelessWidget {
  const WalletSurface({required this.child, this.onTap, super.key});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final corner = BorderRadius.circular(18.r);

    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: corner,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: corner,
        child: Padding(padding: EdgeInsets.all(14.w), child: child),
      ),
    );
  }
}

/// The open request over the history: how much and how, then [actions] — the employee cancels,
/// finance pays or refuses.
class OpenWithdrawalCard extends StatelessWidget {
  const OpenWithdrawalCard({required this.request, this.actions, super.key});

  final WithdrawalRequest request;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return WalletSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          WithdrawalHeadline(title: 'طلب سحب · ${request.methodLabel}', amount: request.amount),
          SizedBox(height: 8.h),
          WithdrawalRequestFacts(request: request),
          if (actions case final actions?) ...[SizedBox(height: 12.h), actions],
        ],
      ),
    );
  }
}

/// One past request on «محفظتي».
class WithdrawalRequestRow extends StatelessWidget {
  const WithdrawalRequestRow({required this.request, super.key});

  final WithdrawalRequest request;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          WithdrawalHeadline(title: request.methodLabel, amount: request.amount),
          SizedBox(height: 6.h),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: WithdrawalStatusChip(request: request),
          ),
          SizedBox(height: 8.h),
          WithdrawalRequestFacts(request: request),
        ],
      ),
    );
  }
}
