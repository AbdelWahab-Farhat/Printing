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
import 'package:dayaa/features/investment_fund/presentation/widgets/fund_detail_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The pieces a withdrawal request is drawn from, on «محفظتي», in the queue and on an employee's
/// wallet page, so the three read alike.

/// «اليوم 3:02 م», «21 ديسمبر 9:00 ص»: the year only when it is not this one.
String withdrawalMoment(DateTime at) {
  final day = at.relativeDayLabel;

  return '${day == at.dayLabel ? at.shortDayLabel : day} ${at.timeLabel}';
}

/// Enough of an account number to recognise it, isolated so that it keeps its order inside an
/// Arabic line.
String accountHint(String number) => '\u2066${LibyanIban.mask(number)}\u2069';

/// Where a transfer goes, on one line: «مصرف الجمهورية · LY83 •••• 0361». Null for cash.
String? _accountOf(WithdrawalRequest request) => switch (request.accountNumber) {
  final number? => [?request.bankName, accountHint(number)].join(' · '),
  null => null,
};

/// How a status is drawn: its glyph on a past request, and the two colours of its chip.
typedef _Look = ({IconData icon, Color ink, Color fill, Color onFill});

_Look _lookOf(ColorScheme scheme, WithdrawalRequest request) {
  _Look failed(IconData icon) =>
      (icon: icon, ink: scheme.error, fill: scheme.errorContainer, onFill: scheme.onErrorContainer);

  return switch (request.status) {
    _ when request.isPayoutReversed => failed(AppIcons.reversePayment),
    'pending' => (
      icon: AppIcons.awaitingReview,
      ink: scheme.warn,
      fill: scheme.warnContainer,
      onFill: scheme.onWarnContainer,
    ),
    'approved' => (
      icon: AppIcons.paymentReviewed,
      ink: scheme.paid,
      fill: scheme.paidContainer,
      onFill: scheme.onPaidContainer,
    ),
    'rejected' => failed(AppIcons.error),
    _ => (
      icon: AppIcons.ordersCancelled,
      ink: scheme.outline,
      fill: scheme.surfaceContainerHighest,
      onFill: scheme.onSurfaceVariant,
    ),
  };
}

/// «قيد المراجعة», «تم الصرف», «مرفوض», «ملغى» — or «أُلغي الصرف» for a payment that was undone.
class WithdrawalStatusChip extends StatelessWidget {
  const WithdrawalStatusChip({required this.request, super.key});

  final WithdrawalRequest request;

  @override
  Widget build(BuildContext context) {
    final look = _lookOf(context.colorScheme, request);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 2.h),
      decoration: BoxDecoration(color: look.fill, borderRadius: BorderRadius.circular(999.r)),
      child: Text(
        request.isPayoutReversed ? 'أُلغي الصرف' : request.statusLabel,
        style: context.textTheme.labelMedium?.copyWith(
          color: look.onFill,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// How much, over [under], at the far end of a row.
///
/// **Never cut and never wrapped**: an amount too long for its place on a narrow phone, or in
/// large text, is drawn smaller and whole.
class _Amount extends StatelessWidget {
  const _Amount({required this.amount, required this.style, this.under});

  final String amount;
  final TextStyle? style;
  final Widget? under;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 168.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            // Read from the left inside a card laid out from the right.
            child: Text('${amount.grouped} د.ل', textDirection: TextDirection.ltr, style: style),
          ),
          if (under case final under?) ...[SizedBox(height: 2.h), under],
        ],
      ),
    );
  }
}

/// What a request is about, facing how much it is for: the top of every card it is drawn on.
class _Heading extends StatelessWidget {
  const _Heading({
    required this.leading,
    required this.title,
    required this.titleStyle,
    required this.subtitle,
    required this.amount,
    required this.under,
  });

  final Widget leading;
  final String title;
  final TextStyle? titleStyle;
  final String subtitle;
  final String amount;

  /// Under the amount: where the request stands, or how it is to be paid.
  final Widget under;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        leading,
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: titleStyle?.copyWith(fontWeight: FontWeight.w800)),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        _Amount(
          amount: amount,
          style: context.textTheme.titleMedium?.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
          under: under,
        ),
      ],
    );
  }
}

/// The glyph a card opens with, in the tile every entry row of the app has.
class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.fill, required this.ink});

  final IconData icon;
  final Color fill;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44.w,
      height: 44.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(12.r)),
      child: Icon(icon, size: 22.sp, color: ink),
    );
  }
}

/// The first letter of an employee's name. A request carries no photo.
class _Initial extends StatelessWidget {
  const _Initial({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return ExcludeSemantics(
      child: Container(
        width: 44.w,
        height: 44.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
        child: Text(
          name.trim().characters.firstOrNull ?? '؟',
          // A letter in a fixed circle: large text would push it out.
          textScaler: TextScaler.noScaling,
          style: context.textTheme.titleMedium?.copyWith(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
      ),
    );
  }
}

/// Who asked, for how much and how it is paid, as finance reads it: in the queue and at the top of
/// the two sheets that answer.
///
/// An answered request says where it stands instead, and names its account in short.
class WithdrawalPersonHeading extends StatelessWidget {
  const WithdrawalPersonHeading({required this.request, super.key});

  final WithdrawalRequest request;

  String get _subtitle => [
    ?request.employee?.code,
    if (!request.isPending) ...[
      request.methodLabel,
      if (request.accountNumber case final number?) accountHint(number),
    ] else if (request.createdAt case final at?)
      'أُرسل ${withdrawalMoment(at)}',
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final employee = request.employee;
    final methodIcon = request.isTransfer ? AppIcons.bank : AppIcons.cashBox;

    return _Heading(
      leading: switch (employee) {
        final employee? => _Initial(name: employee.name),
        // On an employee's own wallet page the name is already the page's title.
        null => _Tile(
          icon: methodIcon,
          fill: scheme.primaryContainer,
          ink: scheme.onPrimaryContainer,
        ),
      },
      title: employee?.name ?? 'طلب سحب',
      titleStyle: context.textTheme.titleMedium,
      subtitle: _subtitle,
      amount: request.amount,
      under: request.isPending
          ? _Method(icon: methodIcon, label: request.methodLabel)
          : WithdrawalStatusChip(request: request),
    );
  }
}

class _Method extends StatelessWidget {
  const _Method({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ink = context.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14.sp, color: ink),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            label,
            style: context.textTheme.labelMedium?.copyWith(color: ink, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// A glyph, then a line of quiet text that may wrap.
class WithdrawalLine extends StatelessWidget {
  const WithdrawalLine({required this.icon, required this.text, super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = context.colorScheme.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: Icon(icon, size: 15.sp, color: color),
        ),
        SizedBox(width: 6.w),
        Flexible(
          child: Text(text, style: context.textTheme.bodySmall?.copyWith(color: color)),
        ),
      ],
    );
  }
}

/// «سبب الرفض: …», which the employee is owed word for word.
class WithdrawalRefusal extends StatelessWidget {
  const WithdrawalRefusal({required this.reason, super.key});

  final String reason;

  @override
  Widget build(BuildContext context) {
    return Text(
      'سبب الرفض: $reason',
      style: context.textTheme.bodySmall?.copyWith(
        color: context.colorScheme.error,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

/// The last line of an answered request: when, and «عرض الواصل» where there is one.
class WithdrawalFooter extends StatelessWidget {
  const WithdrawalFooter({required this.request, required this.text, super.key});

  final WithdrawalRequest request;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (request.hasReceipt) ...[
          SizedBox(width: 8.w),
          WalletReceiptButton(
            receipt: Receipt(
              cacheKey: 'withdrawal-request-receipt-${request.id}',
              url: request.receiptUrl,
              isImage: request.receiptIsImage,
              filename: request.receiptFilename,
            ),
          ),
        ],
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
        color: scheme.surfaceContainerLow,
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
              icon: Icon(AppIcons.copy, size: 20.sp, color: scheme.primary),
              onPressed: () => _copy(context, number),
            ),
        ],
      ),
    );
  }
}

/// The surface a request is drawn on.
class WalletSurface extends StatelessWidget {
  const WalletSurface({required this.child, this.onTap, this.bottom, super.key});

  final Widget child;
  final VoidCallback? onTap;

  /// Less than the other sides where the last thing on the card is a text button, which carries
  /// its own space.
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final corner = BorderRadius.circular(18.r);

    return Material(
      color: scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: corner,
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: corner,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, bottom ?? 14.h),
          child: child,
        ),
      ),
    );
  }
}

/// The open request over the history: how much, how and where to. The employee cancels it with
/// [trailing], beside the account; finance pays or refuses with [actions], under everything.
class OpenWithdrawalCard extends StatelessWidget {
  const OpenWithdrawalCard({required this.request, this.trailing, this.actions, super.key});

  final WithdrawalRequest request;
  final Widget? trailing;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final look = _lookOf(context.colorScheme, request);
    final lines = [
      if (_accountOf(request) case final account?)
        WithdrawalLine(icon: AppIcons.bank, text: account),
      if (request.note case final note?) WithdrawalLine(icon: AppIcons.notes, text: note),
    ];

    return WalletSurface(
      bottom: trailing != null && actions == null ? 6.h : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _Heading(
            leading: _Tile(icon: look.icon, fill: look.fill, ink: look.onFill),
            title: 'طلب سحب · ${request.methodLabel}',
            titleStyle: context.textTheme.titleSmall,
            subtitle: switch (request.createdAt) {
              final at? => 'أُرسل ${withdrawalMoment(at)}',
              null => '',
            },
            amount: request.amount,
            under: WithdrawalStatusChip(request: request),
          ),
          if (lines.isNotEmpty || trailing != null) ...[
            SizedBox(height: 12.h),
            const FundHairline(),
            SizedBox(height: trailing == null ? 10.h : 4.h),
            // Side by side while both fit; a long note, or large text, sends the button under it.
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: 8.w,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, line) in lines.indexed) ...[
                      if (index > 0) SizedBox(height: 4.h),
                      line,
                    ],
                  ],
                ),
                ?trailing,
              ],
            ),
          ],
          if (actions case final actions?) ...[SizedBox(height: 12.h), actions],
        ],
      ),
    );
  }
}

/// One past request on «محفظتي», in the shape of the movements beside it (`WalletLedgerRow`).
class WithdrawalRequestRow extends StatelessWidget {
  const WithdrawalRequestRow({required this.request, super.key});

  final WithdrawalRequest request;

  /// «أُرسل 18 ديسمبر · صُرف 21 ديسمبر». Nobody decides a cancelled request, and the server sends
  /// no time for it.
  String get _days {
    final decided = switch (request.status) {
      'approved' => 'صُرف',
      'rejected' => 'رُفض',
      _ => null,
    };

    return [
      if (request.createdAt case final at?)
        'أُرسل ${request.isPending ? withdrawalMoment(at) : at.shortDayLabel}',
      if (request.decidedAt case final at? when decided != null) '$decided ${at.shortDayLabel}',
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final look = _lookOf(scheme, request);
    final quiet = context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    // Money that did not leave, or came back, is quieter than money that did.
    final wasPaid = request.status == 'approved' && !request.isPayoutReversed;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Icon(look.icon, size: 20.sp, color: look.ink),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      request.methodLabel,
                      style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (_accountOf(request) case final account?) ...[
                      SizedBox(height: 4.h),
                      Text(account, style: quiet),
                    ],
                    if (request.note case final note?) ...[
                      SizedBox(height: 4.h),
                      Text(note, style: quiet?.copyWith(fontStyle: FontStyle.italic)),
                    ],
                    if (request.rejectionReason case final reason?) ...[
                      SizedBox(height: 4.h),
                      WithdrawalRefusal(reason: reason),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              _Amount(
                amount: request.amount,
                style: context.textTheme.titleLarge?.copyWith(
                  color: wasPaid || request.isPending ? scheme.onSurface : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w800,
                ),
                under: WithdrawalStatusChip(request: request),
              ),
            ],
          ),
          SizedBox(height: request.hasReceipt ? 0 : 6.h),
          Padding(
            // Under the text, not under the glyph.
            padding: EdgeInsetsDirectional.only(start: 20.sp + 12.w),
            child: WithdrawalFooter(request: request, text: _days),
          ),
        ],
      ),
    );
  }
}
