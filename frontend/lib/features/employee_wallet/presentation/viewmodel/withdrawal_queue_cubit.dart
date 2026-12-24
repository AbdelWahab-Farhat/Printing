import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/usecases/withdrawal_request_usecases.dart';

/// «طلبات السحب» in «المعاملات المالية»: everybody's requests, opening on what waits.
class WithdrawalQueueCubit extends PagedCubit<WithdrawalRequest> {
  WithdrawalQueueCubit({required GetWithdrawalQueue getQueue}) : _getQueue = getQueue;

  final GetWithdrawalQueue _getQueue;

  WithdrawalRequestFilter filter = WithdrawalRequestFilter.pending;

  /// How many wait in all, whatever is being searched for or filtered. Null until the server says.
  int? pendingCount;

  Future<void> narrowTo(WithdrawalRequestFilter value) {
    if (value == filter) return Future<void>.value();

    filter = value;

    return load(search: currentSearch);
  }

  /// Answered from here. A page read just before the answer still calls them waiting.
  final Set<int> _settled = {};

  /// [request] was answered from here: it leaves what waits, the count with it, and the next in
  /// line takes its place, so the list never looks finished while others wait.
  void settle(WithdrawalRequest request) {
    if (pendingCount case final waiting? when waiting > 0) pendingCount = waiting - 1;

    _settled.add(request.id);

    if (replace(request)) unawaited(loadMore());
  }

  /// The page the first request not yet on screen is on. Every answer moves the later ones up a
  /// place, so it follows from how many are shown and not from the last page read.
  @override
  int pageAfter(Paginated<WithdrawalRequest> loaded) =>
      loaded.items.length ~/ loaded.meta.perPage + 1;

  @override
  Object identityOf(WithdrawalRequest item) => item.id;

  @override
  bool belongs(WithdrawalRequest item) => filter.covers(item);

  @override
  Future<Either<Failure, Paginated<WithdrawalRequest>>> fetchPage({
    String? search,
    required int page,
  }) async {
    final result = await _getQueue(page: page, filter: filter, search: search);

    result.fold((_) {}, (read) {
      if (read.extraMeta['pending_count'] case final num count) pendingCount = count.toInt();
    });

    return result.map(
      (read) => Paginated(
        items: [
          for (final request in read.items)
            if (!request.isPending || !_settled.contains(request.id)) request,
        ],
        meta: read.meta,
        extraMeta: read.extraMeta,
      ),
    );
  }
}

typedef WithdrawalQueueState = PagedState<WithdrawalRequest>;
