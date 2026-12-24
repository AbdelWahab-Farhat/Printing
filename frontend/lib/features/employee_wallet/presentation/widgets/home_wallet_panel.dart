import 'dart:async';
import 'dart:math' as math;

import 'package:dayaa/core/di/injector.dart';
import 'package:dayaa/core/router/app_router.dart';
import 'package:dayaa/core/router/pop_result.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/widgets/card_pressable.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/balance_visibility_cubit.dart';
import 'package:dayaa/features/employee_wallet/presentation/viewmodel/my_wallet_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The way into «محفظتي»: what is available, behind an eye, and whether a request is waiting.
///
/// [HomeWalletPanel.new] sits inside the employee card on the home screen. [HomeWalletPanel.strip]
/// is the same panel on a card of its own above the designer's queue, because whoever cannot read
/// orders never reaches the home screen.
///
/// **It reads the [MyWalletCubit] above it**: the screen owns it, so pulling to refresh reads it
/// again with everything else. A balance that could not be read costs nothing but the figure: the
/// panel still opens «محفظتي», where the message and the retry are.
///
/// **It reads again whenever its screen comes back into view**: «محفظتي» is also opened from a
/// notification, which hands nothing back here, and a paid request must not go on saying that it
/// is under review.
class HomeWalletPanel extends StatelessWidget {
  const HomeWalletPanel({super.key}) : _isStrip = false;

  const HomeWalletPanel.strip({super.key}) : _isStrip = true;

  final bool _isStrip;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BalanceVisibilityCubit>(),
      child: _Panel(isStrip: _isStrip),
    );
  }
}

class _Panel extends StatefulWidget {
  const _Panel({required this.isStrip});

  final bool isStrip;

  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  bool _isVisible = true;

  /// «محفظتي» was opened from here, and hands back what it read: nothing to ask again.
  bool _isOpen = false;

  /// The screen stays mounted under a pushed page and behind the other tabs, with its tickers
  /// off. Their coming back on is the screen coming back into view.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isVisible = TickerMode.valuesOf(context).enabled;
    final cameBack = isVisible && !_isVisible;
    _isVisible = isVisible;

    if (!cameBack) return;

    if (_isOpen) {
      _isOpen = false;
    } else {
      unawaited(context.read<MyWalletCubit>().load());
    }
  }

  Future<void> _open() async {
    final cubit = context.read<MyWalletCubit>();

    _isOpen = true;
    final wallet = await context.pushForResult<EmployeeWallet>(Routes.myWallet);

    if (cubit.isClosed) return;

    if (wallet != null) {
      cubit.show(wallet);
    } else {
      // It could not be read there, so this may be behind too.
      await cubit.load();
    }
  }

  void _toggle() {
    unawaited(HapticFeedback.selectionClick());
    unawaited(context.read<BalanceVisibilityCubit>().toggle());
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    // The employee card's ink: the brand gradient is under it in both themes.
    final ink = scheme.onPrimary;
    final isShown = context.watch<BalanceVisibilityCubit>().state.isShown;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18.r),
        color: widget.isStrip ? null : ink.withValues(alpha: 0.10),
        gradient: widget.isStrip
            ? LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [scheme.primary, scheme.tertiary],
              )
            : null,
      ),
      child: BlocBuilder<MyWalletCubit, MyWalletState>(
        builder: (context, state) => Row(
          children: [
            Expanded(
              // One button for a screen reader: the name, then what may be said of the balance.
              child: MergeSemantics(
                child: Semantics(
                  button: true,
                  child: CardPressable(
                    onTap: () => unawaited(_open()),
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(14.w, 10.h, 4.w, 10.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Title(ink: ink),
                          SizedBox(height: 2.h),
                          _Figure(state: state, isShown: isShown, ink: ink),
                          if (state case MyWalletLoaded(
                            :final wallet,
                          ) when wallet.pendingRequest != null)
                            Padding(
                              padding: EdgeInsets.only(top: 6.h),
                              child: _PendingChip(ink: ink),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Nothing to hide until a figure arrived.
            if (state is MyWalletLoaded) _Eye(isShown: isShown, ink: ink, onPressed: _toggle),
            SizedBox(width: 6.w),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.ink});

  final Color ink;

  @override
  Widget build(BuildContext context) {
    final muted = ink.withValues(alpha: 0.85);

    return Row(
      children: [
        Icon(AppIcons.wallet, size: 16.sp, color: muted),
        SizedBox(width: 6.w),
        Flexible(
          child: Text(
            'محفظتي · المتاح',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.labelMedium?.copyWith(
              color: muted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(width: 4.w),
        Icon(AppIcons.forward, size: 14.sp, color: muted),
      ],
    );
  }
}

/// What is available: dots while hidden, a dash when it could not be read.
class _Figure extends StatelessWidget {
  const _Figure({required this.state, required this.isShown, required this.ink});

  /// What stands for the figure while it is hidden, and dimmed while it is on its way.
  static const String _masked = '•••••';

  final MyWalletState state;
  final bool isShown;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    // A debt is said in a word, and only once revealed: a hidden balance hints at nothing. No red
    // stays readable on the brand colour, so the word carries it.
    final (figure, spoken, isDebt) = switch (state) {
      MyWalletLoading() => (_masked, 'جارٍ تحميل الرصيد', false),
      MyWalletFailed() => ('—', 'تعذّر جلب الرصيد', false),
      MyWalletLoaded() when !isShown => (_masked, 'الرصيد مخفي', false),
      MyWalletLoaded(:final wallet) => (
        '${unsigned(wallet.spendable).grouped} د.ل',
        'الرصيد المتاح ${unsigned(wallet.spendable).grouped} د.ل${wallet.isInDebt ? '، مدين' : ''}',
        wallet.isInDebt,
      ),
    };

    return Semantics(
      label: spoken,
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              figure,
              // Read from the left even inside a card laid out from the right.
              textDirection: TextDirection.ltr,
              style: context.textTheme.headlineSmall?.copyWith(
                color: state is MyWalletLoading ? ink.withValues(alpha: 0.35) : ink,
                fontWeight: FontWeight.w800,
                letterSpacing: figure == _masked ? 3 : null,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (isDebt) ...[
              SizedBox(width: 8.w),
              Text(
                'مدين',
                style: context.textTheme.labelLarge?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// An open request, without its amount: that would show what the eye hides.
class _PendingChip extends StatelessWidget {
  const _PendingChip({required this.ink});

  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.awaitingReview, size: 14.sp, color: ink),
          SizedBox(width: 5.w),
          Flexible(
            child: Text(
              'طلب سحب قيد المراجعة',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelMedium?.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Eye extends StatelessWidget {
  const _Eye({required this.isShown, required this.ink, required this.onPressed});

  final bool isShown;
  final Color ink;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // Never under 44 logical pixels, which a scaled 44 is on a phone smaller than the design.
    final side = math.max(44.w, 44).toDouble();

    return IconButton(
      tooltip: isShown ? 'إخفاء الرصيد' : 'إظهار الرصيد',
      onPressed: onPressed,
      iconSize: 22.sp,
      color: ink,
      constraints: BoxConstraints(minWidth: side, minHeight: side),
      icon: Icon(isShown ? AppIcons.hide : AppIcons.show),
    );
  }
}
