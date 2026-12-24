import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/utils/digits.dart';
import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/core/widgets/app_button.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/investors/presentation/widgets/investor_money_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The balance on «محفظتي» and on an employee's wallet page: what is available in large, then the
/// total and what is reserved, then [action].
///
/// A server from before the withdrawal requests sends the total alone, and the card is then the
/// one figure it always was.
class WalletFiguresCard extends StatelessWidget {
  const WalletFiguresCard({required this.wallet, this.action, super.key});

  final EmployeeWallet wallet;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final footer = [if (wallet.knowsAvailable) _Parts(wallet: wallet), ?action];

    return InvestorMoneyTile.hero(
      label: wallet.knowsAvailable ? 'الرصيد المتاح' : 'رصيد المحفظة',
      amount: wallet.spendable,
      artwork: 'assets/images/wallet.png',
      footer: footer.isEmpty
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (index, part) in footer.indexed) ...[
                  if (index > 0) SizedBox(height: 16.h),
                  part,
                ],
              ],
            ),
    );
  }
}

/// The total and the reserved, side by side under a hairline.
class _Parts extends StatelessWidget {
  const _Parts({required this.wallet});

  final EmployeeWallet wallet;

  @override
  Widget build(BuildContext context) {
    final hairline = context.colorScheme.onPrimary.withValues(alpha: 0.18);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Divider(height: 1, thickness: 1, color: hairline),
        SizedBox(height: 12.h),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Part(label: 'الرصيد الكلي', amount: wallet.balance),
              ),
              SizedBox(width: 14.w),
              Container(width: 1, color: hairline),
              SizedBox(width: 14.w),
              Expanded(
                child: _Part(label: 'محجوز', amount: wallet.held, icon: AppIcons.locked),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Part extends StatelessWidget {
  const _Part({required this.label, required this.amount, this.icon});

  final String label;
  final String amount;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ink = context.colorScheme.onPrimary;
    final muted = ink.withValues(alpha: 0.85);

    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon case final icon?) ...[
                Icon(icon, size: 13.sp, color: muted),
                SizedBox(width: 4.w),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              '${amount.grouped} د.ل',
              textDirection: TextDirection.ltr,
              style: context.textTheme.titleMedium?.copyWith(
                color: ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// «محفظتي»'s card: the figures, and «طلب سحب».
///
/// **The button's place stays when no request can be made**, locked, with its reason on the same
/// line, so nobody looks for where it went.
class MyWalletCard extends StatelessWidget {
  const MyWalletCard({required this.wallet, required this.onRequest, super.key});

  final EmployeeWallet wallet;
  final VoidCallback onRequest;

  /// Why not now, or null when a request can be made. The server refuses the same three.
  String? get _reason {
    if (wallet.pendingRequest != null) return 'متاح بعد البتّ في طلبك المفتوح';
    if (wallet.isInDebt) return 'رصيدك مدين، ويعود السحب بعد سداده';
    if (thousandths(wallet.spendable) == BigInt.zero) return 'لا رصيد متاح للسحب الآن';

    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (!wallet.knowsAvailable) return WalletFiguresCard(wallet: wallet);

    return WalletFiguresCard(
      wallet: wallet,
      action: switch (_reason) {
        final reason? => _Locked(reason: reason),
        null => AppButton.tonal(
          label: 'طلب سحب',
          icon: AppIcons.fundWithdraw,
          height: 48.h,
          onPressed: onRequest,
        ),
      },
    );
  }
}

/// «طلب سحب» while it cannot be pressed: as tall as the button, and quieter than the figures.
class _Locked extends StatelessWidget {
  const _Locked({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    final surface = context.colorScheme.onPrimary;
    final ink = surface.withValues(alpha: 0.85);

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: false,
        child: Container(
          constraints: BoxConstraints(minHeight: 48.h),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: surface.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Row(
            children: [
              Icon(AppIcons.locked, size: 18.sp, color: ink),
              SizedBox(width: 8.w),
              Text(
                'طلب سحب',
                style: context.textTheme.labelLarge?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  reason,
                  textAlign: TextAlign.end,
                  style: context.textTheme.bodySmall?.copyWith(color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
