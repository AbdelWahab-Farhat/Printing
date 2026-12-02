import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/treasury/models/treasury_models.dart';
import 'package:dayaa/features/treasury/presentation/viewmodel/account_groups.dart';
import 'package:dayaa/features/treasury/usecases/treasury_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «ترتيب الحسابات» — the hand order of the accounts inside each kind. TREASURY-DESIGN §٢٦.
///
/// The default of each kind is pinned first and does not move; everything else is dragged or
/// stepped with the arrows, and nothing is sent until «حفظ الترتيب». A new account always lands
/// at the end of its kind — the server's rule, not this screen's.
class AccountOrderCubit extends Cubit<AccountOrderState> {
  AccountOrderCubit({
    required GetTreasuryAccounts getAccounts,
    required ReorderTreasuryAccounts reorderAccounts,
  }) : _getAccounts = getAccounts,
       _reorderAccounts = reorderAccounts,
       super(const AccountOrderLoading());

  final GetTreasuryAccounts _getAccounts;
  final ReorderTreasuryAccounts _reorderAccounts;

  Future<void> load() async {
    emit(const AccountOrderLoading());

    final result = await _getAccounts();

    if (isClosed) return;

    emit(
      result.fold(
        (failure) => AccountOrderFailed(failure),
        (accounts) => AccountOrderLoaded(groups: orderGroupsOf(accounts.accounts)),
      ),
    );
  }

  /// A drag inside one kind, as `onReorderItem` reports it: [newIndex] is the place after the row
  /// was taken out, so no adjustment.
  void reorder(AccountKind kind, int oldIndex, int newIndex) => _move(kind, oldIndex, newIndex);

  void moveUp(AccountKind kind, int index) => _move(kind, index, index - 1);

  void moveDown(AccountKind kind, int index) => _move(kind, index, index + 1);

  void _move(AccountKind kind, int from, int to) {
    final loaded = state;

    if (loaded is! AccountOrderLoaded || loaded.saving || from == to) return;

    final group = loaded.groups.where((g) => g.kind == kind).firstOrNull;

    if (group == null || to < 0 || to >= group.movable.length) return;

    emit(
      AccountOrderLoaded(
        groups: [for (final g in loaded.groups) g.kind == kind ? g.moved(from, to) : g],
        changed: true,
      ),
    );
  }

  /// Sends every account in its place. Null on success; the failure otherwise, with the order
  /// left on screen to try again.
  Future<Failure?> save() async {
    final loaded = state;

    if (loaded is! AccountOrderLoaded || loaded.saving) return null;

    emit(AccountOrderLoaded(groups: loaded.groups, changed: loaded.changed, saving: true));

    final ids = [
      for (final group in loaded.groups) ...[
        if (group.pinned case final pinned?) pinned.id,
        for (final account in group.movable) account.id,
      ],
    ];
    final result = await _reorderAccounts(ids);

    if (isClosed) return result.fold((failure) => failure, (_) => null);

    emit(AccountOrderLoaded(groups: loaded.groups, changed: result.isLeft()));

    return result.fold((failure) => failure, (_) => null);
  }
}

/// One kind on the order screen: its default pinned first, and the rest in their hand order.
class OrderGroup {
  const OrderGroup({required this.kind, required this.movable, this.pinned});

  final AccountKind kind;
  final TreasuryAccount? pinned;
  final List<TreasuryAccount> movable;

  OrderGroup moved(int from, int to) {
    final list = [...movable];
    final account = list.removeAt(from);

    list.insert(to, account);

    return OrderGroup(kind: kind, pinned: pinned, movable: list);
  }
}

/// The groups in the page's order, each kind's accounts in the order the server sent them —
/// already default first, then by hand order.
List<OrderGroup> orderGroupsOf(List<TreasuryAccount> accounts) => [
  for (final kind in accountGroupKinds)
    if (accounts.where((a) => a.kind == kind).toList() case final members when members.isNotEmpty)
      OrderGroup(
        kind: kind,
        pinned: members.where((a) => a.isDefault).firstOrNull,
        movable: [for (final a in members) if (!a.isDefault) a],
      ),
];

sealed class AccountOrderState {
  const AccountOrderState();
}

final class AccountOrderLoading extends AccountOrderState {
  const AccountOrderLoading();
}

final class AccountOrderFailed extends AccountOrderState {
  const AccountOrderFailed(this.failure);

  final Failure failure;
}

final class AccountOrderLoaded extends AccountOrderState {
  const AccountOrderLoaded({required this.groups, this.changed = false, this.saving = false});

  final List<OrderGroup> groups;

  /// Something moved since the screen opened, or since the last save failed.
  final bool changed;
  final bool saving;
}
