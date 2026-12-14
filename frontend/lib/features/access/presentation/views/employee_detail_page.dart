import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/pagination/changes.dart';
import 'package:dayaa/core/permissions/app_permission.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/session/session.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/amount_sheet.dart';
import 'package:dayaa/core/widgets/app_dialog.dart';
import 'package:dayaa/core/widgets/app_speed_dial.dart';
import 'package:dayaa/core/widgets/card_pressable.dart';
import 'package:dayaa/core/widgets/copy_text.dart';
import 'package:dayaa/core/widgets/employee_avatar.dart';
import 'package:dayaa/core/widgets/profile_photo_sheet.dart';
import 'package:dayaa/features/access/presentation/viewmodel/employee_detail_cubit.dart';
import 'package:dayaa/features/access/presentation/widgets/assign_roles_sheet.dart';
import 'package:dayaa/features/access/presentation/widgets/set_password_sheet.dart';
import 'package:dayaa/features/audit/models/audit_subject.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/employee_wallet_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/widgets/employee_wallet_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// Everything about one member of staff, and the things done to their account.
///
/// **The screen this list has been missing since it was written.** Tapping a row used to open
/// the roles sheet and nothing else, so a wrong phone number, a forgotten password and an
/// employee who had left were all unreachable from the app — the list said so in its own header.
///
/// **The screen reads; the dial writes**, the same division the customer screen makes. What is
/// different here is that the writes are guarded three different ways rather than one:
/// correcting details and stopping the account need `users.manage`, and resetting a password is
/// the administrator's alone. Each action is *absent* for somebody without it, never disabled —
/// a button that opens a refusal is worse than no button.
///
/// **The wage has no action of its own.** It is a field on «تعديل البيانات», beside the name and
/// the number, and shown there only to somebody holding `users.salary`. It reaches a different
/// endpoint than the rest of that form — see `EmployeeFormCubit` — but that is the ViewModel's
/// business and not something the person filling one screen should have to know.
class EmployeeDetailPage extends StatelessWidget {
  const EmployeeDetailPage({required this.userId, super.key});

  final int userId;

  static bool get _showsWallet => sl<Session>().can(AppPermission.viewEmployeeWallets);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<EmployeeDetailCubit>(
          create: (_) => sl<EmployeeDetailCubit>(param1: userId)..load(),
        ),
        // هنا لا في الصفّ، كي يعيد سحبُ التحديث قراءته مع الموظف.
        if (_showsWallet)
          BlocProvider<EmployeeWalletCubit>(
            create: (_) => sl<EmployeeWalletCubit>(param1: userId)..load(),
          ),
      ],
      child: const _EmployeeDetailView(),
    );
  }
}

class _EmployeeDetailView extends StatefulWidget {
  const _EmployeeDetailView();

  @override
  State<_EmployeeDetailView> createState() => _EmployeeDetailViewState();
}

/// Stateful for one reason: it remembers the account as it changed — renamed, re-roled, stopped
/// — so the list behind is handed the new row instead of made to re-read the page. That is
/// screen lifecycle, not business state.
class _EmployeeDetailViewState extends State<_EmployeeDetailView> {
  final _changes = Changes<AuthUser>();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EmployeeDetailCubit>();

    return Scaffold(
      floatingActionButtonLocation: AppSpeedDial.location,
      appBar: AppBar(
        title: BlocBuilder<EmployeeDetailCubit, EmployeeDetailState>(
          // The name once it is known, so the bar stops saying something generic the moment it
          // can say something useful.
          builder: (context, state) => Text(state.user?.name ?? 'تفاصيل الموظف'),
        ),
      ),
      floatingActionButton: BlocBuilder<EmployeeDetailCubit, EmployeeDetailState>(
        builder: (context, state) {
          final user = state.user;
          if (user == null) return const SizedBox.shrink();

          return _Actions(user: user);
        },
      ),
      body: BlocConsumer<EmployeeDetailCubit, EmployeeDetailState>(
        listener: (context, state) {
          // Every reading goes past here, whatever produced it — the edit form, the roles
          // sheet, a wage, a stopped account. What differs from the first one is what the list
          // behind is handed on the way out.
          context.handBack(_changes.saw(state.user));

          // A failure that arrived *beside* the employee — a rejected wage, a refused stop.
          // The page stays; the reason goes to a snackbar over it, because the sheet that
          // caused it is usually still open with the value in it.
          if (state case EmployeeDetailLoaded(:final failure?)) {
            context.showFailure(failure);
          }
        },
        builder: (context, state) => switch (state) {
          EmployeeDetailLoading() => const Center(child: CircularProgressIndicator()),
          EmployeeDetailFailure(:final failure) => _FailureView(
            message: failure.message,
            onRetry: cubit.load,
          ),
          _ => RefreshIndicator(
            onRefresh: () => Future.wait([
              cubit.load(),
              if (EmployeeDetailPage._showsWallet) context.read<EmployeeWalletCubit>().load(),
            ]),
            child: _Body(user: state.user!, isChanging: state.isChanging),
          ),
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.user, required this.isChanging});

  final AuthUser user;
  final bool isChanging;

  @override
  Widget build(BuildContext context) {
    return ListView(
      // `always`, so pull-to-refresh works on a short page: one that cannot scroll is one that
      // cannot be refreshed.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 96.h),
      children: [
        _Identity(user: user),
        SizedBox(height: 14.h),

        // First under the identity, and loud: a stopped account changes what every action
        // below it means.
        if (!user.isActive) ...[
          _StoppedBand(isChanging: isChanging),
          SizedBox(height: 14.h),
        ],

        _RolesCard(user: user),

        // **Absent, not empty, for a reader without `users.salary`** — the server omits the key
        // entirely for them, so there is nothing here to draw and no «—» implying there might
        // be. For a reader who does hold it, a null salary is «لم يُحدَّد», which is a real
        // answer and gets said out loud.
        if (sl<Session>().can(AppPermission.manageUserSalaries)) ...[
          SizedBox(height: 14.h),
          _SalaryCard(user: user, isChanging: isChanging),
          // للمصمم وحده: `services` لا يحمل غيره، ومن لا يقدّم الخدمة لا سطر له.
          if (user.designService case final design?) ...[
            SizedBox(height: 14.h),
            _DesignPriceCard(service: design),
          ],
        ],

        // باقٍ لموظفٍ موقوف: إيقافُ الحساب لا يمسّ رصيده، ويبقى صرفه ممكناً.
        if (EmployeeDetailPage._showsWallet) ...[
          SizedBox(height: 14.h),
          EmployeeWalletTile(userId: user.id, employeeName: user.name),
        ],
      ],
    );
  }
}

/// Who this is: the avatar, the name over the two ways to reach them, and the employee code.
class _Identity extends StatelessWidget {
  const _Identity({required this.user});

  final AuthUser user;

  Future<void> _changePhoto(BuildContext context) async {
    final cubit = context.read<EmployeeDetailCubit>();
    final change = await pickProfilePhotoChange(context, hasPhoto: user.photoUrl != null);
    if (change == null || !context.mounted) return;

    // A failure is shown by the page's listener, like every other change on this screen.
    if (await cubit.changePhoto(change) && context.mounted) {
      context.showSuccess(
        change is RemoveProfilePhoto ? 'تم حذف الصورة الشخصية' : 'تم حفظ الصورة الشخصية',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final isActive = user.isActive;

    final letter = CircleAvatar(
      radius: 30.r,
      // The administrator's accent, as the list card draws it — and grey once the account
      // is stopped, so the avatar agrees with the band underneath it.
      backgroundColor: !isActive
          ? scheme.surfaceContainerHigh
          : user.isAdmin
          ? scheme.primary
          : scheme.secondaryContainer,
      child: Text(
        // `characters`, not `[0]`: an Arabic grapheme is not one code unit, and slicing it
        // produces a box.
        user.name.characters.firstOrNull ?? '؟',
        style: context.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: !isActive
              ? scheme.onSurfaceVariant
              : user.isAdmin
              ? scheme.onPrimary
              : scheme.onSecondaryContainer,
        ),
      ),
    );

    final face = EmployeeAvatar(photoUrl: user.photoUrl, size: 60.r, fallback: letter);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A manager changes a colleague's photo here; everybody changes their own from the home
        // card. The cubit keeps the employee on screen while the upload runs.
        if (sl<Session>().can(AppPermission.manageUsers))
          Semantics(
            button: true,
            label: 'تغيير الصورة الشخصية',
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _changePhoto(context),
              child: face,
            ),
          )
        else
          face,
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                user.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              SizedBox(height: 2.h),
              // Tap to copy, for the reason the customer screen has it: the number gets pasted
              // into WhatsApp and the address into a message.
              CopyText(
                value: user.phone,
                copiedMessage: 'تم نسخ رقم الهاتف',
                icon: AppIcons.phone,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (user.email case final email?)
                CopyText(
                  value: email,
                  copiedMessage: 'تم نسخ البريد الإلكتروني',
                  icon: AppIcons.email,
                  style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
            ],
          ),
        ),
        if (user.employeeCode case final code?) ...[
          SizedBox(width: 10.w),
          _CodeBadge(code: code, isActive: isActive),
        ],
      ],
    );
  }
}

/// The employee's number, in the corner an RTL row arrives at last.
class _CodeBadge extends StatelessWidget {
  const _CodeBadge({required this.code, required this.isActive});

  final String code;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      height: 44.w,
      constraints: BoxConstraints(minWidth: 58.w, maxWidth: 108.w),
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: isActive ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '#$code',
          // Digits and a hash: they read left-to-right even inside this RTL row.
          textDirection: TextDirection.ltr,
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: isActive ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

/// Said once, loudly, when the account can no longer sign in.
///
/// **Only in that direction.** A working account needs no band announcing that it works — a
/// badge on every screen stops being read, which is the whole reason this one is worth drawing.
class _StoppedBand extends StatelessWidget {
  const _StoppedBand({required this.isChanging});

  final bool isChanging;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(AppIcons.deactivate, size: 20.sp, color: scheme.onErrorContainer),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              'هذا الحساب موقوف — لا يستطيع تسجيل الدخول',
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.onErrorContainer,
              ),
            ),
          ),
          if (isChanging)
            SizedBox(
              height: 16.w,
              width: 16.w,
              child: CircularProgressIndicator(strokeWidth: 2.w),
            ),
        ],
      ),
    );
  }
}

/// The jobs this account holds, named — the same chips the list row shows.
class _RolesCard extends StatelessWidget {
  const _RolesCard({required this.user});

  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return _Card(
      title: 'الأدوار',
      child: user.roles.isEmpty
          ? Text(
              // Stated rather than left blank, exactly as the list row states it: a brand-new
              // account really does hold nothing, and that is the row most worth acting on.
              'بلا أدوار — لا يستطيع فعل شيء بعد',
              style: context.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            )
          : Wrap(
              spacing: 6.w,
              runSpacing: 6.h,
              children: [
                for (final role in user.roles)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Text(
                      role.label,
                      style: context.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// What this employee is paid a month — drawn only for a reader holding `users.salary`.
class _SalaryCard extends StatelessWidget {
  const _SalaryCard({required this.user, required this.isChanging});

  final AuthUser user;
  final bool isChanging;

  Future<void> _setAuto(BuildContext context, bool on) async {
    if (await context.read<EmployeeDetailCubit>().setAutoSalary(on: on) && context.mounted) {
      context.showSuccess(on ? 'سيُضاف راتبه تلقائياً' : 'راتبه يُضاف يدوياً');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final salary = user.salary;

    return _Card(
      title: 'الراتب الشهري',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            // «لم يُحدَّد» rather than «0 د.ل»: an account created before the wage was agreed is
            // a real state, and a nought would read as a wage of nothing.
            salary == null ? 'لم يُحدَّد' : '${groupedDecimal(salary)} د.ل',
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: salary == null ? scheme.onSurfaceVariant : scheme.onSurface,
            ),
          ),
          // «راتب تلقائي» (EMPLOYEE-WALLET-DESIGN §١٤) — only with a wage to post.
          if (salary != null) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(child: Text('راتب تلقائي', style: context.textTheme.bodyMedium)),
                Switch(
                  key: const ValueKey('auto-salary'),
                  value: user.autoSalary,
                  onChanged: isChanging ? null : (on) => _setAuto(context, on),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// «أجرة المصمم المقترحة» — يظهر في الحقل على التذكرة ولا يحدد شيئاً.
class _DesignPriceCard extends StatelessWidget {
  const _DesignPriceCard({required this.service});

  final EmployeeServicePrice service;

  Future<void> _edit(BuildContext context) async {
    final cubit = context.read<EmployeeDetailCubit>();

    final choice = await showAmountSheet(
      context: context,
      title: 'أجرة المصمم المقترحة',
      label: 'المبلغ',
      confirmLabel: 'حفظ',
      initial: service.suggestedPrice,
    );

    if (choice == null || !context.mounted) return;

    if (await cubit.setServicePrice(service.service, choice.amount) && context.mounted) {
      context.showSuccess('تم تحديث السعر المقترح');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final price = service.suggestedPrice;

    return CardPressable(
      onTap: () => _edit(context),
      child: _Card(
        title: 'أجرة المصمم المقترحة',
        child: Row(
          children: [
            Expanded(
              child: Text(
                price == null ? 'لم يُحدَّد' : '${groupedDecimal(price)} د.ل',
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: price == null ? scheme.onSurfaceVariant : scheme.onSurface,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            // القلم هو ما يقول إن البطاقة تُفتح: بدونه تبدو كبطاقة الراتب التي تُقرأ فقط.
            Icon(AppIcons.edit, size: 20.sp, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// A titled block. One shape for the sections of this screen, so they read as a set.
class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: context.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 10.h),
          child,
        ],
      ),
    );
  }
}

/// Everything this screen does to the account, in the order somebody reaches for them.
class _Actions extends StatelessWidget {
  const _Actions({required this.user});

  final AuthUser user;

  Future<void> _edit(BuildContext context) async {
    final cubit = context.read<EmployeeDetailCubit>();
    final saved = await context.push<AuthUser>(Routes.editEmployee(user.id), extra: user);

    // What the form hands back is the server's own reading of the account it stored — the same
    // bytes a re-read would return, a request earlier. Null means it was backed out of, and
    // nothing on this screen has to move.
    if (saved != null) cubit.show(saved);
  }

  Future<void> _roles(BuildContext context) async {
    final cubit = context.read<EmployeeDetailCubit>();
    final updated = await showAssignRolesSheet(context: context, user: user);

    // The sheet answers with the account as it now stands, roles and all.
    if (updated != null) cubit.show(updated);
  }

  Future<void> _toggleActive(BuildContext context) async {
    final cubit = context.read<EmployeeDetailCubit>();
    final stopping = user.isActive;

    // Confirmed in the direction that takes something away, and only that one: starting an
    // account again is undone by one more tap, while stopping it ends every session the person
    // has open on their phone.
    if (stopping) {
      final confirmed = await showCustomDialog(
        context: context,
        title: 'إيقاف الحساب؟',
        description:
            'لن يستطيع «${user.name}» تسجيل الدخول، وستُغلق جلساته المفتوحة الآن. '
            'يبقى اسمه على كل ما سجّله، ويمكنك تشغيل الحساب مرة أخرى في أي وقت.',
        confirmLabel: 'إيقاف',
      );

      // Deliberately not `showDestructiveDialog`: nothing is being destroyed — the account and
      // everything it recorded survive, and one more tap undoes this — and a bin over a
      // reversible action is a lie. The same reasoning the customer screen records.
      if (confirmed != true) return;
    }

    await cubit.setActive(isActive: !stopping);
  }

  @override
  Widget build(BuildContext context) {
    final session = sl<Session>();

    return AppSpeedDial(
      actions: [
        AppAction(
          label: 'تعديل البيانات',
          icon: AppIcons.edit,
          tone: AppActionTone.primary,
          permission: AppPermission.manageUsers,
          onTap: _edit,
        ),
        AppAction(
          label: 'الأدوار والصلاحيات',
          icon: AppIcons.roles,
          tone: AppActionTone.primary,
          permission: AppPermission.manageUsers,
          onTap: _roles,
        ),
        // **Not an `AppAction.permission`, because there is no permission to name.** Resetting
        // somebody else's password is a Gate ability on the server — it cannot be ticked onto a
        // role — so the only honest question the app can ask is `isAdmin`, exactly as the
        // «موظف جديد» button on the list does.
        if (session.isAdmin)
          AppAction(
            label: 'تغيير كلمة المرور',
            icon: AppIcons.password,
            onTap: (context) => showSetPasswordSheet(context: context, user: user),
          ),
        // Absent on your own account rather than refused after the tap: stopping it would
        // revoke the token making the request and lock you out of the screen that undoes it.
        // The server refuses it too — a hidden button is a courtesy, a refused request is the
        // rule.
        if (!session.isSelf(user.id))
          AppAction(
            label: user.isActive ? 'إيقاف الحساب' : 'تشغيل الحساب',
            icon: user.isActive ? AppIcons.deactivate : AppIcons.activate,
            // Only the direction that takes something away wears the warning colour.
            tone: user.isActive ? AppActionTone.warning : AppActionTone.neutral,
            permission: AppPermission.manageUsers,
            onTap: _toggleActive,
          ),
        // Which group notifications wake their phone — the administrator decides, not the
        // employee. Docs/notifications/PUSH-PREFERENCES.md.
        AppAction(
          label: 'إشعارات الهاتف',
          icon: AppIcons.notifications,
          permission: AppPermission.manageUsers,
          onTap: (context) => context.push(
            Routes.employeeNotifications(user.id),
            extra: user.name,
          ),
        ),
        AppAction(
          label: 'سجل التغييرات',
          icon: AppIcons.history,
          // `logs.view`, not `users.manage`, and that is the server's own line: a history shows
          // what everyone has done. Managing an account does not make somebody an auditor.
          permission: AppPermission.viewActivityLogs,
          onTap: (context) => context.push(
            Routes.activityLog(AuditSubject.user, user.id),
            extra: user.name,
          ),
        ),
      ],
    );
  }
}

/// The first read failed and there is nothing to show. Retry, rather than a dead end.
class _FailureView extends StatelessWidget {
  const _FailureView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.error, size: 44.sp, color: context.colorScheme.error),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.textTheme.bodyLarge,
            ),
            SizedBox(height: 16.h),
            FilledButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
          ],
        ),
      ),
    );
  }
}
