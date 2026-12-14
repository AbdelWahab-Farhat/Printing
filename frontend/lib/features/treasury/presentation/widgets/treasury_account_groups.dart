import 'package:dayaa/core/theme/app_tones.dart';
import 'package:dayaa/core/utils/app_icons.dart';
import 'package:dayaa/core/utils/context_extensions.dart';
import 'package:dayaa/core/widgets/search_field.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/presentation/viewmodel/account_groups.dart';
import 'package:dayaa/features/treasury/presentation/widgets/treasury_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A receivable's balance as people say it — TREASURY-DESIGN §٢٦: «لنا 630 د.ل» above zero,
/// «علينا 5,100 د.ل» below it, and a plain «0 د.ل» when nothing is owed. Never a bare minus.
String receivableLabel(String balance, {Currency currency = Currency.lyd}) {
  if (isZeroAmount(balance)) return treasuryMoney('0', currency: currency);

  return balance.startsWith('-')
      ? 'علينا ${treasuryMoney(balance.substring(1), currency: currency)}'
      : 'لنا ${treasuryMoney(balance, currency: currency)}';
}

/// The colour a receivable's balance is said in: owed to us reads as money coming, we owe as
/// money going, and zero as nothing at all.
Color? receivableTone(BuildContext context, String balance) {
  if (isZeroAmount(balance)) return null;

  return balance.startsWith('-') ? context.colorScheme.error : context.colorScheme.paid;
}

/// «إجمالي السيولة المتاحة» and, folded under it, «التفاصيل المالية» — liquidity, custody, owed
/// to us, we owe and the net (§٢٦). The details stay folded until asked for.
class TreasuryLiquidityCard extends StatefulWidget {
  const TreasuryLiquidityCard({required this.accounts, super.key});

  final TreasuryAccounts accounts;

  @override
  State<TreasuryLiquidityCard> createState() => _TreasuryLiquidityCardState();
}

class _TreasuryLiquidityCardState extends State<TreasuryLiquidityCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final summary = widget.accounts.summary;
    final onCard = scheme.onPrimaryContainer;
    final label = widget.accounts.canViewAll ? 'إجمالي السيولة المتاحة' : 'ما في حساباتك';
    final figure = summary?.liquidity ?? widget.accounts.total;

    return Container(
      key: const ValueKey('liquidity-card'),
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 6.h),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.textTheme.bodyMedium?.copyWith(color: onCard)),
          SizedBox(height: 6.h),
          Text(
            treasuryMoney(figure),
            textDirection: TextDirection.ltr,
            style: context.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: onCard,
            ),
          ),
          if (summary != null) ...[
            SizedBox(height: 4.h),
            InkWell(
              key: const ValueKey('liquidity-details-toggle'),
              onTap: () => setState(() => _open = !_open),
              borderRadius: BorderRadius.circular(8.r),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'التفاصيل المالية',
                        style: context.textTheme.bodyMedium?.copyWith(color: onCard),
                      ),
                    ),
                    Icon(_open ? AppIcons.collapse : AppIcons.expand, color: onCard),
                  ],
                ),
              ),
            ),
            if (_open) _Details(summary: summary, color: onCard),
          ] else
            SizedBox(height: 8.h),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.summary, required this.color});

  final TreasurySummary summary;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final line = context.textTheme.bodyMedium?.copyWith(color: color);
    final strong = line?.copyWith(fontWeight: FontWeight.w800);

    Widget row(String label, String amount, {TextStyle? style, String? key}) => Padding(
      key: key == null ? null : ValueKey(key),
      padding: EdgeInsets.symmetric(vertical: 3.h),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style ?? line)),
          Text(treasuryMoney(amount), textDirection: TextDirection.ltr, style: style ?? line),
        ],
      ),
    );

    return Padding(
      key: const ValueKey('liquidity-details'),
      padding: EdgeInsets.only(bottom: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row('السيولة (كاش + مصرف + محافظ)', summary.liquidity),
          row('العهد المالية', summary.custody),
          row('الذمم لنا', summary.owedToUs, key: 'summary-owed-to-us'),
          row('الذمم علينا', summary.weOwe, key: 'summary-we-owe'),
          Divider(color: color.withValues(alpha: 0.3)),
          row('الصافي', summary.net, style: strong, key: 'summary-net'),
          SizedBox(height: 4.h),
          Text(
            'الصافي = السيولة + العهد + الذمم لنا − الذمم علينا. لا يمثّل الربح ولا قيمة الشركة.',
            style: context.textTheme.bodySmall?.copyWith(color: color.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }
}

/// The accounts tab: search, «مجموعات الحسابات» with «توسيع الكل / طي الكل», and each group.
///
/// The open groups, the search and the switches live in [AccountGroupsCubit], which the page
/// keeps while an account is opened — so coming back finds the page as it was left.
class TreasuryAccountGroups extends StatelessWidget {
  const TreasuryAccountGroups({required this.accounts, required this.onOpen, super.key});

  final List<TreasuryAccount> accounts;
  final void Function(TreasuryAccount account) onOpen;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AccountGroupsCubit>();

    return BlocBuilder<AccountGroupsCubit, AccountGroupsView>(
      builder: (context, view) {
        final groups = groupAccounts(
          accounts,
          query: view.query,
          hideZero: view.hideZero,
          showInactive: view.showInactive,
        );
        final allOpen =
            groups.isNotEmpty &&
            groups.every((g) => view.expanded.contains(g.kind)) &&
            (groups.every((g) => g.combined.isEmpty) || view.combinedExpanded);
        final quiet = context.textTheme.bodyMedium?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SearchField(
              hint: 'البحث عن حساب...',
              onChanged: (query) => cubit.search(query, accounts),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(child: Text('مجموعات الحسابات', style: quiet)),
                IconButton(
                  key: const ValueKey('toggle-hide-zero'),
                  tooltip: view.hideZero ? 'إظهار الحسابات الصفرية' : 'إخفاء الحسابات الصفرية',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(view.hideZero ? AppIcons.show : AppIcons.hide, size: 20.sp),
                  onPressed: cubit.toggleHideZero,
                ),
                if (accounts.any((a) => !a.isActive))
                  TextButton(
                    key: const ValueKey('toggle-inactive'),
                    onPressed: cubit.toggleShowInactive,
                    child: Text(view.showInactive ? 'إخفاء المعطّلة' : 'المعطّلة'),
                  ),
                TextButton(
                  key: const ValueKey('toggle-all-groups'),
                  onPressed: allOpen
                      ? cubit.collapseAll
                      : () => cubit.expandAll(groups.map((g) => g.kind)),
                  child: Text(allOpen ? 'طي الكل' : 'توسيع الكل'),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            for (final group in groups)
              Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _GroupCard(
                  key: ValueKey('group-${group.kind.wire}'),
                  group: group,
                  open: view.expanded.contains(group.kind),
                  combinedOpen: view.combinedExpanded,
                  searching: view.query.trim().isNotEmpty,
                  onToggle: () => cubit.toggle(group.kind),
                  onToggleCombined: cubit.toggleCombined,
                  onOpen: onOpen,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    required this.group,
    required this.open,
    required this.combinedOpen,
    required this.searching,
    required this.onToggle,
    required this.onToggleCombined,
    required this.onOpen,
    super.key,
  });

  final AccountGroup group;
  final bool open;
  final bool combinedOpen;
  final bool searching;
  final VoidCallback onToggle;
  final VoidCallback onToggleCombined;
  final void Function(TreasuryAccount account) onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final isReceivables = group.kind == AccountKind.payable;
    final quiet = context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final figure = context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800);

    final trailing = isReceivables
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'لنا ${treasuryMoney(group.owedToUs)}',
                key: const ValueKey('receivables-owed-to-us'),
                style: figure?.copyWith(color: scheme.paid, fontSize: 14.sp),
              ),
              Text(
                'علينا ${treasuryMoney(group.weOwe)}',
                key: const ValueKey('receivables-we-owe'),
                style: figure?.copyWith(color: scheme.error, fontSize: 14.sp),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(treasuryMoney(group.total), textDirection: TextDirection.ltr, style: figure),
              if (!isZeroAmount(group.dollarTotal))
                Text(
                  treasuryMoney(group.dollarTotal, currency: Currency.usd),
                  style: quiet,
                ),
              Text('${group.count} حساب', style: quiet),
            ],
          );

    return Material(
      color: scheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16.r),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: ValueKey('group-header-${group.kind.wire}'),
            onTap: onToggle,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              child: Row(
                children: [
                  Container(
                    width: 40.r,
                    height: 40.r,
                    decoration: BoxDecoration(
                      color: scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      group.kind == AccountKind.payable
                          ? AppIcons.receivable
                          : accountKindIcon(group.kind),
                      size: 20.sp,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      accountGroupLabel(group.kind),
                      style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  trailing,
                  SizedBox(width: 6.w),
                  Icon(open ? AppIcons.collapse : AppIcons.expand, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
          if (open) ...[
            if (group.isEmpty)
              Padding(
                padding: EdgeInsets.all(14.w),
                child: Text(
                  searching ? 'لا حساب بهذا الاسم هنا' : 'لا حسابات ظاهرة',
                  style: quiet,
                ),
              ),
            for (final account in group.accounts) ...[
              const Divider(height: 1),
              _AccountRow(account: account, onTap: () => onOpen(account)),
            ],
            if (group.combined.isNotEmpty) ...[
              const Divider(height: 1),
              _CombinedRow(
                group: group,
                open: combinedOpen,
                onToggle: onToggleCombined,
                onOpen: onOpen,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// One account inside an open group: its name, and what it holds — said as «لنا / علينا» for a
/// receivable.
class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account, required this.onTap});

  final TreasuryAccount account;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final balance = account.balance ?? '0.00';
    final quiet = context.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    final subtitle = [
      if (account.holder case final holder?) 'باسم ${holder.name}',
      if (account.isDefault) 'الافتراضي',
      if (!account.isActive) 'معطَّل',
    ].join(' · ');
    final isParty = account.kind == AccountKind.payable;

    return InkWell(
      key: ValueKey('account-row-${account.id}'),
      onTap: onTap,
      child: Opacity(
        opacity: account.isActive ? 1 : 0.55,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(account.name, style: context.textTheme.bodyLarge),
                    if (subtitle.isNotEmpty) Text(subtitle, style: quiet),
                  ],
                ),
              ),
              Text(
                isParty
                    ? receivableLabel(balance, currency: account.currency)
                    : treasuryMoney(balance, currency: account.currency),
                textDirection: isParty ? null : TextDirection.ltr,
                style: context.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isParty
                      ? receivableTone(context, balance)
                      : balance.startsWith('-')
                      ? scheme.error
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «الالتزامات الحالية (مجمّع)» — the vendors' and the system's payables in one row, opened on
/// request. Each is moved by its own screens, so it opens to read, not to act.
class _CombinedRow extends StatelessWidget {
  const _CombinedRow({
    required this.group,
    required this.open,
    required this.onToggle,
    required this.onOpen,
  });

  final AccountGroup group;
  final bool open;
  final VoidCallback onToggle;
  final void Function(TreasuryAccount account) onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          key: const ValueKey('combined-payables'),
          onTap: onToggle,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'الالتزامات الحالية (مجمّع) · ${group.combined.length}',
                    style: context.textTheme.bodyLarge,
                  ),
                ),
                Text(
                  receivableLabel(group.combinedTotal),
                  style: context.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: receivableTone(context, group.combinedTotal),
                  ),
                ),
                SizedBox(width: 6.w),
                Icon(open ? AppIcons.collapse : AppIcons.expand, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
        if (open)
          for (final account in group.combined)
            Padding(
              padding: EdgeInsetsDirectional.only(start: 12.w),
              child: _AccountRow(account: account, onTap: () => onOpen(account)),
            ),
      ],
    );
  }
}
