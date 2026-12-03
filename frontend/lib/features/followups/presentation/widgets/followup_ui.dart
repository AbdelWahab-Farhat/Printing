import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/arabic_counts.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/dates.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The shared look of «متابعة العملاء»: one colour per reason and per answer, the chip, the card,
/// the section heading, and the phrases every screen of the feature says the same way.
///
/// **Colours are roles, never hex.** Each tone is a pair out of the generated scheme or out of
/// `app_tones.dart`, so a re-exported palette and the dark theme carry it unchanged. The same
/// answer is the same colour on the task card, the outcome sheet, the log and the board.

/// A pale fill, the ink that reads on it, and the solid colour for a dot or a bar.
typedef FollowupTone = ({Color fill, Color ink, Color solid});

extension FollowupTones on ColorScheme {
  /// Why the task exists: an agreed day is blue, a delivery is the brand teal, a lapsed customer
  /// is amber — the reason a worker scans for before the name.
  FollowupTone reasonTone(String key) => switch (key) {
    'callback' => (
      fill: tertiaryContainer,
      ink: onTertiaryContainer,
      solid: tertiary,
    ),
    'delivered' => (
      fill: primaryContainer,
      ink: onPrimaryContainer,
      solid: primary,
    ),
    'lapsed' => (fill: warnContainer, ink: onWarnContainer, solid: warn),
    _ => (fill: surfaceContainerHighest, ink: onSurfaceVariant, solid: outline),
  };

  /// What the customer said. Keyed by the outcome's wire value, which is also the key the board
  /// sends with each count.
  FollowupTone outcomeTone(String key) => switch (key) {
    'interested' ||
    'order_created' => (fill: paidContainer, ink: onPaidContainer, solid: paid),
    'follow_up_later' => (
      fill: tertiaryContainer,
      ink: onTertiaryContainer,
      solid: tertiary,
    ),
    'complaint' => (fill: warnContainer, ink: onWarnContainer, solid: warn),
    'not_interested' => (
      fill: errorContainer,
      ink: onErrorContainer,
      solid: error,
    ),
    'do_not_contact' => (
      fill: errorContainer,
      ink: onErrorContainer,
      solid: onErrorContainer,
    ),
    _ => (fill: surfaceContainerHighest, ink: onSurfaceVariant, solid: outline),
  };

  FollowupTone get lateTone =>
      (fill: errorContainer, ink: onErrorContainer, solid: error);

  /// The hairline every follow-up card is drawn with.
  Color get followupEdge => outlineVariant.withValues(alpha: 0.7);
}

/// The glyph beside each answer, keyed by its wire value.
IconData followupOutcomeIcon(String key) => switch (key) {
  'no_answer' => Icons.phone_missed_rounded,
  'interested' => Icons.thumb_up_alt_outlined,
  'follow_up_later' => Icons.event_repeat_rounded,
  'order_created' => Icons.add_shopping_cart_rounded,
  'complaint' => Icons.report_gmailerrorred_rounded,
  'not_interested' => Icons.thumb_down_alt_outlined,
  'do_not_contact' => Icons.block_rounded,
  _ => AppIcons.history,
};

/// «متأخرة يوم» · «متأخرة يومين» · «متأخرة 3 أيام» · «متأخرة 11 يوماً».
String followupLateLabel(int days) =>
    'متأخرة ${arabicCount(days, one: 'يوم', two: 'يومين', few: 'أيام', many: 'يوماً')}';

/// «لم يرد مرة» · «لم يرد مرتين» · «لم يرد 3 مرات».
String followupNoAnswerLabel(int times) =>
    'لم يرد ${arabicCount(times, one: 'مرة', two: 'مرتين', few: 'مرات', many: 'مرة')}';

/// «محاولة واحدة» · «محاولتان» · «3 محاولات» · «12 محاولة».
String followupAttemptsCount(int n) => arabicCount(
  n,
  one: 'محاولة واحدة',
  two: 'محاولتان',
  few: 'محاولات',
  many: 'محاولة',
);

/// Arabic day names by ISO weekday, Monday first.
const List<String> followupWeekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

/// «الأحد 29 نوفمبر» — the weekday leads, because «is it a work day?» is the question asked of
/// every follow-up date.
String followupDay(DateTime at) {
  final local = at.toLocal();

  return '${followupWeekdays[local.weekday - 1]} ${AppDates.shortDay(local)}';
}

/// The first letter of a name, for an avatar.
String followupInitial(String name) {
  final trimmed = name.trim();

  return trimmed.isEmpty ? '؟' : trimmed.characters.first;
}

/// A pill: a label on a pale fill, with an optional icon before it.
class FollowupChip extends StatelessWidget {
  const FollowupChip({
    required this.label,
    required this.tone,
    this.icon,
    this.dense = false,
    super.key,
  });

  final String label;
  final FollowupTone tone;
  final IconData? icon;

  /// Smaller, for a chip inside a line of text.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final style =
        (dense ? context.textTheme.labelSmall : context.textTheme.labelMedium)
            ?.copyWith(color: tone.ink, fontWeight: FontWeight.w700);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8.w : 10.w,
        vertical: dense ? 1.h : 3.h,
      ),
      decoration: BoxDecoration(
        color: tone.fill,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 12.sp : 14.sp, color: tone.ink),
            SizedBox(width: 4.w),
          ],
          Flexible(
            child: Text(label, style: style, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

/// A round initial on a tone's fill.
class FollowupAvatar extends StatelessWidget {
  const FollowupAvatar({
    required this.name,
    required this.tone,
    this.size = 40,
    super.key,
  });

  final String name;
  final FollowupTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size.r,
        height: size.r,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: tone.fill, shape: BoxShape.circle),
        child: Text(
          followupInitial(name),
          style: context.textTheme.titleMedium?.copyWith(
            color: tone.ink,
            fontWeight: FontWeight.w800,
            fontSize: (size * 0.4).sp,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}

/// The card every follow-up screen is built from: the lightest surface, a hairline, rounded
/// corners. [edge] replaces the hairline — the late cards draw theirs in the error colour.
class FollowupPanel extends StatelessWidget {
  const FollowupPanel({
    required this.child,
    this.onTap,
    this.padding,
    this.edge,
    this.fill,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? edge;
  final Color? fill;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final radius = BorderRadius.circular(16.r);

    return Material(
      color: fill ?? scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: edge ?? scheme.followupEdge),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding ?? EdgeInsets.all(14.w), child: child),
      ),
    );
  }
}

/// A meta line: its parts joined by « · ». Spaces inside a part don't break, so a narrow line
/// wraps between parts and never splits a date such as «السبت 5 ديسمبر».
extension FollowupMetaLine on Iterable<String> {
  String get metaLine =>
      map((part) => part.replaceAll(' ', '\u00A0')).join(' · ');
}

/// A list heading: an optional coloured dot, the title, and a count in a pill.
class FollowupSectionHeader extends StatelessWidget {
  const FollowupSectionHeader({
    required this.title,
    this.count,
    this.dot,
    this.trailing,
    super.key,
  });

  final String title;
  final int? count;
  final Color? dot;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    // The title and its count share one group that takes the free space, so a trailing note
    // lands at the far end however short the title is.
    final heading = Row(
      children: [
        if (dot != null) ...[
          Container(
            width: 8.r,
            height: 8.r,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          SizedBox(width: 8.w),
        ],
        Flexible(
          child: Text(
            title,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (count != null) ...[
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: context.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ],
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(4.w, 4.h, 4.w, 0),
      child: trailing == null
          ? heading
          : Row(
              children: [
                Expanded(child: heading),
                SizedBox(width: 8.w),
                trailing!,
              ],
            ),
    );
  }
}

/// A tinted note across the width: an icon and a sentence, with an optional link under it.
class FollowupBanner extends StatelessWidget {
  const FollowupBanner({
    required this.text,
    required this.icon,
    required this.tone,
    this.action,
    this.onAction,
    super.key,
  });

  final String text;
  final IconData icon;
  final FollowupTone tone;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: tone.fill,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20.sp, color: tone.ink),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: tone.ink,
                    height: 1.6,
                  ),
                ),
                if (action != null && onAction != null)
                  InkWell(
                    onTap: onAction,
                    borderRadius: BorderRadius.circular(6.r),
                    child: Padding(
                      padding: EdgeInsets.only(top: 4.h, bottom: 2.h),
                      child: Text(
                        action!,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: tone.ink,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.underline,
                          decorationColor: tone.ink,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A failed load: what went wrong, and a way to try again.
class FollowupRetry extends StatelessWidget {
  const FollowupRetry({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 40.sp,
              color: context.colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge,
            ),
            SizedBox(height: 16.h),
            AppButton(
              label: 'إعادة المحاولة',
              onPressed: onRetry,
              expands: false,
            ),
          ],
        ),
      ),
    );
  }
}

/// Nothing to show: an icon, a line, and maybe a second line under it.
class FollowupEmpty extends StatelessWidget {
  const FollowupEmpty({
    required this.title,
    required this.icon,
    this.subtitle,
    super.key,
  });

  final String title;
  final IconData icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 24.w),
      child: Column(
        children: [
          Container(
            width: 64.r,
            height: 64.r,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 30.sp, color: scheme.onSecondaryContainer),
          ),
          SizedBox(height: 14.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: 4.h),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A bottom bar for the one action a screen is for, above the safe area.
class FollowupBottomBar extends StatelessWidget {
  const FollowupBottomBar({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.followupEdge)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
          child: child,
        ),
      ),
    );
  }
}
