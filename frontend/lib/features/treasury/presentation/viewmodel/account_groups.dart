/// The accounts page grouped by kind — TREASURY-DESIGN §٢٦.
///
/// Every group opens folded, with its name, how many accounts it has, and what they hold. The
/// receivables say what is owed to us and what we owe apart, never netted. Searching by name
/// opens the groups that match; it never changes a group's count or total.
library;

import 'package:dayaa/core/utils/fixed_point.dart';
import 'package:dayaa/core/utils/validators.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The kinds in the order the page lists them.
const accountGroupKinds = [
  AccountKind.cash,
  AccountKind.bank,
  AccountKind.wallet,
  AccountKind.custody,
  AccountKind.payable,
];

/// What a group is called on the page.
String accountGroupLabel(AccountKind kind) => switch (kind) {
  AccountKind.cash => 'الحسابات النقدية',
  AccountKind.bank => 'الحسابات المصرفية',
  AccountKind.wallet => 'المحافظ الإلكترونية',
  AccountKind.custody => 'العهد المالية',
  AccountKind.payable => 'الذمم المالية',
  AccountKind.unknown => 'حسابات أخرى',
};

/// One kind of account, as the page draws it.
class AccountGroup {
  const AccountGroup({
    required this.kind,
    required this.accounts,
    required this.count,
    required this.total,
    this.dollarTotal = '0.00',
    this.combined = const [],
    this.combinedTotal = '0.00',
    this.owedToUs = '0.00',
    this.weOwe = '0.00',
    this.matches = false,
  });

  final AccountKind kind;

  /// The rows shown when the group is open — after search, «إخفاء الصفرية» and the inactive
  /// switch. In the receivables group, the parties kept by hand alone.
  final List<TreasuryAccount> accounts;

  /// Receivables only: the vendors' and the system's payables, folded into one combined row
  /// («الالتزامات الحالية (مجمّع)»). Their screens move them; no receivable operation reaches them.
  final List<TreasuryAccount> combined;

  /// What [combined] holds together, signed like a balance — below zero is owed.
  final String combinedTotal;

  /// Active accounts in the group. Search does not change it.
  final int count;

  /// What the group's active dinar accounts hold. Search does not change it.
  final String total;

  /// What its active dollar accounts hold, said beside [total] — never added to it.
  final String dollarTotal;

  /// Receivables only: added per account, never netted — a party owing us 600 and another we owe
  /// 600 are two figures, not zero.
  final String owedToUs;
  final String weOwe;

  /// The search found an account in this group.
  final bool matches;

  bool get isEmpty => accounts.isEmpty && combined.isEmpty;
}

/// Whether a figure is zero — «0.00», «-0.00», «0».
bool isZeroAmount(String? amount) => RegExp(r'^-?0*(\.0*)?$').hasMatch(amount ?? '0');

/// Folds the letters a person types interchangeably — أ إ آ ا، ة ه، ى ي — and Arabic digits, so
/// «احمد» finds «أحمد».
String normalizeForSearch(String text) => Validators.toWesternDigits(text)
    .toLowerCase()
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .trim();

bool _nameMatches(TreasuryAccount account, String query) =>
    query.isEmpty || normalizeForSearch(account.name).contains(query);

/// The kinds that hold an account whose name matches [query] — the groups a search opens.
Set<AccountKind> kindsMatching(List<TreasuryAccount> accounts, String query) {
  final term = normalizeForSearch(query);

  if (term.isEmpty) return const {};

  return {
    for (final account in accounts)
      if (_nameMatches(account, term)) account.kind,
  };
}

/// The page's groups, in [accountGroupKinds] order. A kind with no account at all is left out.
List<AccountGroup> groupAccounts(
  List<TreasuryAccount> accounts, {
  String query = '',
  bool hideZero = false,
  bool showInactive = false,
}) {
  final term = normalizeForSearch(query);

  bool shown(TreasuryAccount account) =>
      (showInactive || account.isActive) &&
      (!hideZero || !isZeroAmount(account.balance)) &&
      _nameMatches(account, term);

  return [
    for (final kind in accountGroupKinds)
      if (accounts.where((a) => a.kind == kind).toList() case final members when members.isNotEmpty)
        _group(kind, members, shown: shown, term: term),
  ];
}

AccountGroup _group(
  AccountKind kind,
  List<TreasuryAccount> members, {
  required bool Function(TreasuryAccount) shown,
  required String term,
}) {
  final active = [for (final a in members) if (a.isActive) a];
  var total = '0.00';
  var dollars = '0.00';
  var owedToUs = '0.00';
  var weOwe = '0.00';

  for (final account in active) {
    final balance = account.balance ?? '0.00';

    if (account.isDollar) {
      dollars = addDecimals(dollars, balance);

      continue;
    }

    total = addDecimals(total, balance);

    if (kind == AccountKind.payable) {
      if (balance.startsWith('-')) {
        weOwe = subtractDecimals(weOwe, balance);
      } else {
        owedToUs = addDecimals(owedToUs, balance);
      }
    }
  }

  final isReceivables = kind == AccountKind.payable;
  final rows = [
    for (final a in members)
      if (shown(a) && (!isReceivables || a.isReceivable)) a,
  ];
  // A settled vendor is not listed, as before §٢٦ — only who is still owed something.
  final combined = [
    for (final a in members)
      if (isReceivables && !a.isReceivable && shown(a) && !isZeroAmount(a.balance)) a,
  ];
  var combinedTotal = '0.00';

  for (final account in combined) {
    if (!account.isDollar) combinedTotal = addDecimals(combinedTotal, account.balance ?? '0.00');
  }

  return AccountGroup(
    kind: kind,
    accounts: rows,
    combined: combined,
    combinedTotal: combinedTotal,
    count: active.length,
    total: total,
    dollarTotal: dollars,
    owedToUs: owedToUs,
    weOwe: weOwe,
    matches: term.isNotEmpty && members.any((a) => _nameMatches(a, term)),
  );
}

/// How the accounts page is being looked at: which groups are open, what is searched, and the two
/// switches. Kept while an account is opened and closed again, so the page comes back as it was;
/// a new visit to the section starts it afresh, every group folded.
class AccountGroupsView {
  const AccountGroupsView({
    this.expanded = const {},
    this.combinedExpanded = false,
    this.query = '',
    this.hideZero = false,
    this.showInactive = false,
  });

  final Set<AccountKind> expanded;

  /// The receivables' combined row of vendor and system payables.
  final bool combinedExpanded;
  final String query;

  /// «إخفاء الحسابات الصفرية» — off unless asked.
  final bool hideZero;

  /// Switched-off accounts are hidden unless asked for.
  final bool showInactive;

  AccountGroupsView copyWith({
    Set<AccountKind>? expanded,
    bool? combinedExpanded,
    String? query,
    bool? hideZero,
    bool? showInactive,
  }) => AccountGroupsView(
    expanded: expanded ?? this.expanded,
    combinedExpanded: combinedExpanded ?? this.combinedExpanded,
    query: query ?? this.query,
    hideZero: hideZero ?? this.hideZero,
    showInactive: showInactive ?? this.showInactive,
  );
}

/// The view state of the accounts page. No repository: it only says what is open.
class AccountGroupsCubit extends Cubit<AccountGroupsView> {
  AccountGroupsCubit() : super(const AccountGroupsView());

  void toggle(AccountKind kind) {
    final expanded = {...state.expanded};

    if (!expanded.remove(kind)) expanded.add(kind);

    emit(state.copyWith(expanded: expanded));
  }

  void toggleCombined() => emit(state.copyWith(combinedExpanded: !state.combinedExpanded));

  /// «توسيع الكل» — every group the page draws, and the combined row.
  void expandAll(Iterable<AccountKind> kinds) =>
      emit(state.copyWith(expanded: {...kinds}, combinedExpanded: true));

  /// «طي الكل».
  void collapseAll() => emit(state.copyWith(expanded: const {}, combinedExpanded: false));

  /// A search opens the groups it finds something in. Clearing it leaves them as they are.
  void search(String query, List<TreasuryAccount> accounts) {
    final matching = kindsMatching(accounts, query);

    emit(
      state.copyWith(
        query: query,
        expanded: {...state.expanded, ...matching},
        // A match among the vendors or the system payables is inside the combined row.
        combinedExpanded:
            state.combinedExpanded ||
            accounts.any(
              (a) =>
                  a.kind == AccountKind.payable &&
                  !a.isReceivable &&
                  matching.contains(AccountKind.payable) &&
                  normalizeForSearch(a.name).contains(normalizeForSearch(query)),
            ),
      ),
    );
  }

  void toggleHideZero() => emit(state.copyWith(hideZero: !state.hideZero));

  void toggleShowInactive() => emit(state.copyWith(showInactive: !state.showInactive));
}
