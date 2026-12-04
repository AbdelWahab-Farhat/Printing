import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// «1,250 د.ل» / «−80 د.ل». الإشارة تُفصل قبل التجميع فلا يقع سالبٌ بين الأرقام، والسالبُ
/// الطباعي هو الذي تطبعه دفاتر التطبيق.
///
/// **Dollars read «$1,250» and are isolated left-to-right** (U+2066 … U+2069): inside an Arabic
/// sentence — «الرصيد $1,250» — the bidi algorithm would otherwise carry a leading minus or the
/// sign to the far side of the figure. USD-ACCOUNTS §٩.
String treasuryMoney(String amount, {bool signed = false, Currency currency = Currency.lyd}) {
  final negative = amount.startsWith('-');
  final digits = (negative ? amount.substring(1) : amount).grouped;
  final sign = negative ? '−' : (signed ? '+' : '');

  return switch (currency) {
    Currency.lyd => '$sign$digits د.ل',
    Currency.usd => '$_isolateLtr$sign\$$digits$_endIsolate',
  };
}

/// An already-formatted, unsigned figure with its currency: «1,250 د.ل», or «$1,250» held
/// left-to-right so Arabic text around it cannot flip the symbol and the digits
/// (USD-ACCOUNTS.md §٩).
String withCurrency(String figure, Currency currency) => switch (currency) {
  Currency.lyd => '$figure د.ل',
  Currency.usd => '$_isolateLtr\$$figure$_endIsolate',
};

/// LEFT-TO-RIGHT ISOLATE and POP DIRECTIONAL ISOLATE, by code point so no raw control character
/// sits in the source.
final _isolateLtr = String.fromCharCode(0x2066);
final _endIsolate = String.fromCharCode(0x2069);

IconData accountKindIcon(AccountKind kind) => switch (kind) {
  AccountKind.cash => AppIcons.cashBox,
  AccountKind.bank => AppIcons.bank,
  AccountKind.wallet => AppIcons.mobileWallet,
  AccountKind.custody => AppIcons.custody,
  AccountKind.payable => AppIcons.payable,
  AccountKind.unknown => AppIcons.treasury,
};

/// ما في الحساب كما يقوله الناس: «1,250 د.ل» للمال، و«علينا 1,000 د.ل» للدَّين — لا «−1,000»
/// أبداً، فهي تُقرأ خطأً. و«لنا عنده» حين يكون عند الدائن مالٌ للشركة. TREASURY-DESIGN §٢٠.
String treasuryBalanceLabel(TreasuryAccount account) {
  if (!account.isPayable) return treasuryMoney(account.balance ?? '0', currency: account.currency);

  return owedLabel(account.owed, holder: 'عنده', currency: account.currency);
}

/// ما علينا كما يقوله الناس: «علينا 1,000 د.ل»، أو — حين يكون عند الدائن مالٌ للشركة — «لنا
/// عنده 50 د.ل». [holder] «عنده» لدائنٍ واحد و«عندهم» لأكثر. لا سالبَ عارياً أبداً.
String owedLabel(String owed, {String holder = 'عندهم', Currency currency = Currency.lyd}) =>
    owed.startsWith('-')
    ? 'لنا $holder ${treasuryMoney(owed.substring(1), currency: currency)}'
    : 'علينا ${treasuryMoney(owed, currency: currency)}';

/// الرقم أعلى شاشة الخزينة — كل ما في الحسابات، أو رصيد حسابٍ واحد.
class TreasuryTotalCard extends StatelessWidget {
  const TreasuryTotalCard({
    required this.label,
    required this.amount,
    this.footnote,
    this.inline = false,
    this.currency = Currency.lyd,
    super.key,
  });

  final String label;
  final String amount;
  final String? footnote;

  /// One account's balance is in its own currency; the dashboard's total is dinars.
  final Currency currency;

  /// سطر واحد: العنوان في جهة القراءة والرقم مقابله — للوحة الحسابات، حيث المساحة لما تحت
  /// الرقم. صفحة الحساب تبقى على البطاقة الطويلة.
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final overdrawn = amount.startsWith('-');

    if (inline) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 16.w),
        decoration: BoxDecoration(
          color: overdrawn ? scheme.errorContainer : scheme.primaryContainer,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              treasuryMoney(amount, currency: currency),
              textDirection: TextDirection.ltr,
              style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: overdrawn ? scheme.errorContainer : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Text(label, style: context.textTheme.bodyMedium),
          SizedBox(height: 6.h),
          Text(
            treasuryMoney(amount, currency: currency),
            textDirection: TextDirection.ltr,
            style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (footnote case final note?) ...[
            SizedBox(height: 4.h),
            Text(note, style: context.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// The dollars under a dinar total: what the dollar accounts hold, and what that is worth in it
/// at «سعر النظام» — or, with no rate written, that they are not in it. USD-ACCOUNTS §٣.
class TreasuryDollarLine extends StatelessWidget {
  const TreasuryDollarLine({required this.dollars, this.owed = false, super.key});

  final DollarHoldings dollars;

  /// What is owed in dollars — the vendors' dollar «علينا» (USD-ACCOUNTS §٤) — rather than
  /// what is held.
  final bool owed;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final rate = dollars.rate;
    final inLyd = dollars.inLyd;
    final figure = treasuryMoney(dollars.held, currency: Currency.usd);

    final text = switch ((rate != null && inLyd != null, owed)) {
      (true, false) => 'منها بالدولار $figure = ${treasuryMoney(inLyd!)} بسعر النظام ${rate!.grouped}',
      (true, true) =>
        'من «علينا» بالدولار $figure = ${treasuryMoney(inLyd!)} بسعر النظام ${rate!.grouped}',
      (false, false) =>
        'وبالدولار $figure — خارج المجموع حتى يُكتب «سعر النظام» في إعدادات المالية',
      (false, true) =>
        'وعلينا بالدولار $figure — خارج المجموع حتى يُكتب «سعر النظام» في إعدادات المالية',
    };

    return Padding(
      key: ValueKey(owed ? 'owed-dollar-line' : 'dollar-line'),
      padding: EdgeInsets.only(top: 6.h),
      child: Row(
        children: [
          Icon(AppIcons.exchange, size: 16.sp, color: rate == null ? scheme.tertiary : scheme.onSurfaceVariant),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              text,
              style: context.textTheme.bodySmall?.copyWith(
                color: rate == null ? scheme.tertiary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One account on the dashboard: what it is, whose it is, and what it holds.
class TreasuryAccountTile extends StatelessWidget {
  const TreasuryAccountTile({required this.account, required this.onTap, super.key});

  final TreasuryAccount account;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final quiet = context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    final subtitle = [
      account.kindLabel,
      if (account.holder case final holder?) 'باسم ${holder.name}',
      if (account.isDefault) 'الافتراضي',
      if (!account.isActive) 'معطَّل',
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Opacity(
        opacity: account.isActive ? 1 : 0.55,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 4.w),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20.r,
                backgroundColor: scheme.secondaryContainer,
                child: Icon(
                  accountKindIcon(account.kind),
                  size: 20.sp,
                  color: scheme.onSecondaryContainer,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.name,
                      style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    SizedBox(height: 2.h),
                    Text(subtitle, style: quiet),
                  ],
                ),
              ),
              Text(
                treasuryBalanceLabel(account),
                // A bare figure reads left to right; «علينا …» is a sentence and reads as Arabic.
                textDirection: account.isPayable ? null : TextDirection.ltr,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: account.isOverdrawn ? scheme.error : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «مرجع التصحيح» on a statement line — TREASURY-DESIGN §٢٦. On a correction: the line it moved
/// money off («يصحّح: 630.00 د.ل · مصرف دعاية · 28/11»). On a corrected line: the party its money
/// went to. Null on every other line.
String? correctionReference(TreasuryMovement movement, {Currency currency = Currency.lyd}) {
  if (movement.correctsLine case final line?) {
    return [
      'يصحّح: ${treasuryMoney(line.amount, currency: currency)}',
      ?line.accountName,
      if (line.occurredAt case final at?) at.shortDayLabel,
    ].join(' · ');
  }

  if (movement.isCorrected) {
    return switch (movement.correctedIntoParty) {
      final party? => 'نُقل مالها إلى ذمة $party',
      null => 'نُقل مالها إلى ذمة طرف',
    };
  }

  return null;
}

/// سطرٌ من سجلّ الحساب — ما حدث، ومن فعله، والرصيد الذي تركه.
///
/// على شكل سطر نقد الصندوق، وهو شكل كل سطر دفترٍ في التطبيق: الحدث وقصّته على جهة القراءة،
/// والمبلغ بإشارته والرصيد بعده على الجهة الأخرى. **المعكوس يبقى ظاهراً مشطوباً**، وسطرُ عكسه
/// فوقه.
class TreasuryMovementRow extends StatelessWidget {
  const TreasuryMovementRow({
    required this.movement,
    this.onTap,
    this.onOptions,
    this.currency = Currency.lyd,
    this.asReceivable = false,
    super.key,
  });

  final TreasuryMovement movement;

  /// A receivable's statement (§٢٦): the balance before and after the line, said as «لنا /
  /// علينا» rather than with a sign.
  final bool asReceivable;

  /// The ledger's account's currency — every line on it is in it.
  final Currency currency;

  /// يفتح مصدر المال حين يكون له باب — الطلبية اليوم. فارغٌ: لا شيء يُفتح.
  final VoidCallback? onTap;

  /// «...» — العكس. فارغٌ حين لا يُعكس السطر أو لا يملك القارئ ذلك، فلا يُرسم الزر.
  final VoidCallback? onOptions;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final tone = movement.isReversed
        ? scheme.onSurfaceVariant
        : movement.isIn
        ? scheme.primary
        : scheme.error;
    final quiet = context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant);
    final struck = movement.isReversed ? TextDecoration.lineThrough : null;
    // «المصاريف» names each line's account, and so its currency; a ledger has its own.
    final lineCurrency = movement.accountCurrency ?? currency;

    final story = [
      // «المصاريف» تجمع الحسابات كلها، فيقول كل سطرٍ من أيّها خرج.
      if (movement.accountName case final account?) 'من $account',
      if (movement.counterpartName case final other?) movement.isIn ? 'من $other' : 'إلى $other',
      ?movement.categoryName,
      ?movement.employeeName,
      if (movement.orderId case final order?) 'الطلبية #$order',
      if (movement.recorderName case final who?) 'سجّلها $who',
    ].join(' · ');

    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movement.isReversal ? 'إلغاء: ${movement.kindLabel}' : movement.kindLabel,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: struck,
                  ),
                ),
                if (story.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(story, maxLines: 2, overflow: TextOverflow.ellipsis, style: quiet),
                ],
                if (movement.notes case final notes? when notes.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Text(notes, style: quiet?.copyWith(fontStyle: FontStyle.italic)),
                ],
                // «مرجع التصحيح» — which line a correction fixed, and where a corrected line's
                // money went (§٢٦).
                if (correctionReference(movement, currency: lineCurrency) case final reference?) ...[
                  SizedBox(height: 4.h),
                  Text(reference, key: const ValueKey('movement-correction'), style: quiet),
                ],
                if (movement.occurredAt case final at?) ...[
                  SizedBox(height: 4.h),
                  Text(at.timeLabel, style: quiet),
                ],
                // دفعة الزبون أو ردّه وراء السطر: هل راجعها أحد؟ تُقرأ هنا، وتُراجَع من دفعات
                // الطلبية أو تبويب «المراجعة».
                if (movement.paymentReview case final review?) ...[
                  SizedBox(height: 4.h),
                  _ReviewBadge(review: review),
                ],
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                treasuryMoney(movement.signedAmount, signed: true, currency: lineCurrency),
                textDirection: TextDirection.ltr,
                style: context.textTheme.titleLarge?.copyWith(
                  color: tone,
                  fontWeight: FontWeight.w800,
                  decoration: struck,
                ),
              ),
              // A dollar expense, in the dinars it is counted at (USD-ACCOUNTS §٨).
              if (movement.dinarAmount case final dinars?) ...[
                SizedBox(height: 2.h),
                Text(
                  '≈ ${treasuryMoney(dinars)}',
                  key: const ValueKey('movement-in-dinars'),
                  textDirection: TextDirection.ltr,
                  style: quiet,
                ),
              ],
              if (movement.balanceAfter case final after? when asReceivable) ...[
                SizedBox(height: 2.h),
                Text(
                  _partyBalance(after, currency),
                  key: const ValueKey('movement-balance-after'),
                  style: quiet,
                ),
                if (movement.balanceBefore case final before?)
                  Text(
                    'قبل: ${_partyBalance(before, currency)}',
                    key: const ValueKey('movement-balance-before'),
                    style: quiet,
                  ),
              ] else if (movement.balanceAfter case final after?) ...[
                SizedBox(height: 2.h),
                Text('الرصيد ${treasuryMoney(after, currency: currency)}', style: quiet),
              ],
            ],
          ),
          if (onOptions case final options?)
            TreasuryOptionsButton(tooltip: 'خيارات الحركة', onPressed: options),
        ],
      ),
    );

    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

/// A receivable's balance on a statement line: «لنا 630 د.ل», «علينا 4,370 د.ل», or «0 د.ل».
String _partyBalance(String balance, Currency currency) {
  if (RegExp(r'^-?0*(\.0*)?$').hasMatch(balance)) return treasuryMoney('0', currency: currency);

  return balance.startsWith('-')
      ? 'علينا ${treasuryMoney(balance.substring(1), currency: currency)}'
      : 'لنا ${treasuryMoney(balance, currency: currency)}';
}

/// «غير مراجَعة» أو «تمت المراجعة — فلان · التاريخ» تحت سطرٍ حرّكته دفعةُ زبون — بالكلمات والألوان
/// نفسها التي في دفعات الطلبية، فلا يُقرأ الشيءُ الواحد في مكانين بلغتين.
class _ReviewBadge extends StatelessWidget {
  const _ReviewBadge({required this.review});

  final MovementPaymentReview review;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final tone = review.isReviewed ? scheme.primary : scheme.tertiary;
    final text = review.isReviewed
        ? [
            'تمت المراجعة',
            if (review.reviewerName case final who?) '— $who',
            if (review.reviewedAt case final at?) '· ${at.stampLabel}',
          ].join(' ')
        : 'غير مراجَعة';

    return Row(
      key: const ValueKey('movement-review'),
      children: [
        Icon(
          review.isReviewed ? AppIcons.paymentReviewed : AppIcons.awaitingReview,
          size: 14.sp,
          color: tone,
        ),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            text,
            style: context.textTheme.bodySmall?.copyWith(color: tone, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// A titled card of label–amount lines — «لمن المال» and «قيمة المخزون».
class TreasuryFiguresCard extends StatelessWidget {
  const TreasuryFiguresCard({
    required this.title,
    required this.icon,
    required this.lines,
    this.emphasis,
    this.currency = Currency.lyd,
    super.key,
  });

  final String title;
  final IconData icon;
  final List<(String, String)> lines;

  /// The line the card exists to say, drawn bold under the rest.
  final (String, String)? emphasis;

  /// Of every figure on the card — a dollar purchase order's are dollars.
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 20.sp, color: scheme.primary),
                SizedBox(width: 8.w),
                Text(
                  title,
                  style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            TreasuryFigures(lines: lines, emphasis: emphasis, currency: currency),
          ],
        ),
      ),
    );
  }
}

/// أسطر «البيان — المبلغ» وتحتها السطر الذي تُقال لأجله، بلا بطاقة ولا عنوان: داخل تبويب
/// يكون اسم التبويب هو العنوان.
class TreasuryFigures extends StatelessWidget {
  const TreasuryFigures({
    required this.lines,
    this.emphasis,
    this.currency = Currency.lyd,
    super.key,
  });

  final List<(String, String)> lines;
  final (String, String)? emphasis;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (label, amount) in lines)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Row(
              children: [
                Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
                Text(treasuryMoney(amount, currency: currency), textDirection: TextDirection.ltr),
              ],
            ),
          ),
        if (emphasis case (final label, final amount)) ...[
          const Divider(),
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                treasuryMoney(amount, currency: currency),
                textDirection: TextDirection.ltr,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: amount.startsWith('-') ? scheme.error : scheme.primary,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// زرُّ «...» على صفّ — بابُ التعديل والعكس، لا اللمسة التي تفتح الصف.
class TreasuryOptionsButton extends StatelessWidget {
  const TreasuryOptionsButton({required this.tooltip, required this.onPressed, super.key});

  /// اسمٌ يقرؤه قارئ الشاشة ويجده الاختبار.
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      icon: Icon(AppIcons.more, color: context.colorScheme.onSurfaceVariant),
      onPressed: onPressed,
    );
  }
}

/// صفٌّ واحد في ورقة «...».
class TreasuryOption {
  const TreasuryOption({
    required this.icon,
    required this.label,
    required this.onSelected,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onSelected;

  /// يكتب ما لا يُمحى — عكسٌ: بلون الخطأ.
  final bool isDestructive;
}

/// ورقة «...» لصفّ: عنوانه، ثم ما يُفعل به.
///
/// **على شكل ورقة خيارات التصميم** (`customer_designs_page.dart`): رأسٌ يسمّي الصف، ثم صفوفٌ
/// بأيقوناتها، والهدّامُ بلون الخطأ — **داخل `SingleChildScrollView`** لأن الورقة لا تتجاوز
/// نصف الشاشة، وعلى هاتفٍ قصير وقع صفٌّ خارج ما يُرسم.
///
/// الصفّ المختار يُنفَّذ بعد أن تُغلق الورقة، بسياق الصفحة لا بسياقها.
Future<void> showTreasuryOptions(
  BuildContext context, {
  required String title,
  String? subtitle,
  required List<TreasuryOption> options,
}) async {
  final chosen = await showModalBottomSheet<TreasuryOption>(
    context: context,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24.r))),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 8.h),
            ListTile(
              title: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: sheetContext.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              subtitle: subtitle == null ? null : Text(subtitle),
            ),
            const Divider(height: 1),
            for (final option in options)
              ListTile(
                leading: Icon(
                  option.icon,
                  color: option.isDestructive ? sheetContext.colorScheme.error : null,
                ),
                title: Text(
                  option.label,
                  style: option.isDestructive
                      ? TextStyle(color: sheetContext.colorScheme.error)
                      : null,
                ),
                onTap: () => Navigator.of(sheetContext).pop(option),
              ),
            SizedBox(height: 8.h),
          ],
        ),
      ),
    ),
  );

  chosen?.onSelected();
}

/// رفضُ الخادم تحت عنصرٍ لا مربّع خطأ له — مفتاحٌ أو زرّ — بلون الخطأ وحجم رسالة الحقل.
class TreasuryFieldError extends StatelessWidget {
  const TreasuryFieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 12.w, top: 4.h),
      child: Text(
        message,
        style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.error),
      ),
    );
  }
}
