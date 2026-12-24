import 'dart:async';

import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/employee_avatar.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Who is signed in, as the first thing on the screen.
///
/// It answers the question a shared workstation raises twenty times a day — *whose account is
/// this?* — before the numbers below it are read as anyone's.
///
/// The code is tappable because it is the one thing here that gets *typed somewhere else*: into
/// a paper form, a message, another system. Copying it beats re-reading it off the screen.
///
/// **[bottom] sits under the head, on the card itself**, as on Primula's: «محفظتي»
/// (`HomeWalletPanel`), and the staff tickets waiting for an answer
/// (`InternalTicketsCardSection`). The owner's call, 2026-10-23.
class EmployeeCard extends StatelessWidget {
  const EmployeeCard({
    required this.user,
    this.action,
    this.bottom,
    this.onChangePhoto,
    super.key,
  });

  final AuthUser user;

  /// Tapping the face — «الصورة الشخصية». The avatar shows a spinner until it completes, and
  /// draws no camera badge when this is null.
  final Future<void> Function()? onChangePhoto;

  /// في آخر سطر الرأس بجانب الدور — جرسُ الإشعارات، كبطاقة بريمولا (٢٠٢٦-١٠-٢٣).
  final Widget? action;

  /// يُرسم بحبر البطاقة (`onPrimary`) — البطاقةُ تدرّجُ العلامة في الوضعين.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final corner = BorderRadius.circular(24.r);

    return DecoratedBox(
      // The shadow is on the outside of the clip, because a shadow inside one is not drawn.
      decoration: BoxDecoration(
        borderRadius: corner,
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: corner,
        child: Container(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, bottom == null ? 20.h : 12.h),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [scheme.primary, scheme.tertiary],
            ),
          ),
          // The mark is *behind* the row, not a cell in it: it bleeds off the corner and the
          // card's height stays whatever the name and the code need. [bottom] sits under that
          // Stack, not in it — the Stack clips to the header, and the tickets' highlight reaches
          // into the card's padding.
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  const PositionedDirectional(bottom: -34, end: -22, child: _BrandMark()),
                  Row(
                    children: [
                      _Avatar(name: user.name, photoUrl: user.photoUrl, onTap: onChangePhoto),
                      SizedBox(width: 14.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.titleLarge?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 8.h),
                            _EmployeeCode(code: user.employeeCode),
                          ],
                        ),
                      ),
                      if (user.roles.isNotEmpty) _RoleChip(label: user.roles.first.label),
                      if (action case final action?) ...[SizedBox(width: 10.w), action],
                    ],
                  ),
                ],
              ),
              ?bottom,
            ],
          ),
        ),
      ),
    );
  }
}

/// The company's mark, watermarked into the corner of the card.
///
/// **Flattened to one colour, not printed as the logo file is.** The mark is three shapes in
/// purple, green and yellow — over a teal gradient at any opacity that reads as a sticker
/// somebody put there. Tinted to the card's own foreground it becomes what a logo on an employee
/// badge is: an emboss, seen without being looked at.
///
/// **Behind the text and off the edge**, so it is never something the eye has to get past on the
/// way to whose account this is — which is the question the card exists to answer.
///
/// Excluded from semantics: a screen reader has nothing to gain from «شعار» on every visit to the
/// home screen, and the same mark is already on the splash, the login screen and the drawer.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: Image.asset(
          'assets/images/logo.png',
          height: 132.w,
          width: 132.w,
          color: context.colorScheme.onPrimary.withValues(alpha: 0.16),
          // Every non-transparent pixel takes the tint above, so the three colours collapse into
          // one silhouette rather than being washed towards it.
          colorBlendMode: BlendMode.srcIn,
        ),
      ),
    );
  }
}

class _Avatar extends StatefulWidget {
  const _Avatar({required this.name, required this.photoUrl, required this.onTap});

  final String name;
  final String? photoUrl;
  final Future<void> Function()? onTap;

  @override
  State<_Avatar> createState() => _AvatarState();
}

class _AvatarState extends State<_Avatar> {
  bool _busy = false;

  Future<void> _tap() async {
    final onTap = widget.onTap;
    if (onTap == null || _busy) return;

    setState(() => _busy = true);
    try {
      await onTap();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final side = 56.w;

    final face = EmployeeAvatar(
      photoUrl: widget.photoUrl,
      size: side,
      fallback: _Initial(name: widget.name),
    );

    if (widget.onTap == null) return face;

    return Semantics(
      button: true,
      label: 'تغيير الصورة الشخصية',
      child: GestureDetector(
        onTap: _tap,
        child: SizedBox.square(
          dimension: side,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              face,
              if (_busy)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.35),
                    ),
                    child: Center(
                      child: SizedBox.square(
                        dimension: 22.w,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: scheme.onPrimary),
                      ),
                    ),
                  ),
                ),
              // The badge says the face can be changed, the way every messaging app does.
              PositionedDirectional(
                end: -2,
                bottom: -2,
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.onPrimary,
                    border: Border.all(color: scheme.primary, width: 1.5),
                  ),
                  child: Icon(AppIcons.camera, size: 12.sp, color: scheme.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The first letter of the name in the card's ink — what the card showed before photos, and
/// still shows for anybody without one.
class _Initial extends StatelessWidget {
  const _Initial({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    // `characters` rather than `[0]`: an Arabic letter with a mark on it, or an emoji, is more
    // than one code unit and slicing it produces a broken glyph.
    final initial = name.trim().isEmpty ? '؟' : name.trim().characters.first;

    return Container(
      height: 56.w,
      width: 56.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.colorScheme.onPrimary.withValues(alpha: 0.18),
        border: Border.all(color: context.colorScheme.onPrimary.withValues(alpha: 0.35)),
      ),
      // Scaled down inside the circle, so a large text size cannot push the letter out of it.
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            initial,
            style: context.textTheme.titleLarge?.copyWith(
              color: context.colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmployeeCode extends StatelessWidget {
  const _EmployeeCode({required this.code});

  final String? code;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final foreground = scheme.onPrimary.withValues(alpha: 0.92);

    // An account created before the column existed. Saying so is better than showing "#null"
    // or an empty chip nobody can explain.
    if (code == null) {
      return Text(
        'لا يوجد كود موظف',
        style: context.textTheme.bodySmall?.copyWith(
          color: scheme.onPrimary.withValues(alpha: 0.7),
        ),
      );
    }

    return InkWell(
      onTap: () {
        unawaited(Clipboard.setData(ClipboardData(text: code!)));
        context.showSuccess('تم نسخ كود الموظف');
      },
      borderRadius: BorderRadius.circular(30.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: scheme.onPrimary.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // يُقصّ أوّلاً حين يضيق السطر — الجرسُ بجانب الدور منذ ٢٠٢٦-١٠-٢٣ — والكودُ يبقى كاملاً.
            Flexible(
              child: Text(
                'كود الموظف',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(color: foreground),
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              '#$code',
              // The number reads left-to-right even inside this right-to-left card.
              textDirection: TextDirection.ltr,
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(width: 6.w),
            Icon(AppIcons.copy, size: 14.sp, color: foreground),
          ],
        ),
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: context.colorScheme.onPrimary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        label,
        style: context.textTheme.labelMedium?.copyWith(
          color: context.colorScheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
