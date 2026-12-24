import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/core/pagination/paged_state.dart';
import 'package:dayaa/features/employee_wallet/models/withdrawal_request_models.dart';
import 'package:dayaa/features/employee_wallet/usecases/withdrawal_request_usecases.dart';

/// «طلبات السحب» on «محفظتي»: the reader's own requests, newest first, narrowed by status.
class MyWithdrawalRequestsCubit extends PagedCubit<WithdrawalRequest> {
  MyWithdrawalRequestsCubit({required GetMyWithdrawalRequests getRequests})
    : _getRequests = getRequests;

  final GetMyWithdrawalRequests _getRequests;

  WithdrawalRequestFilter filter = WithdrawalRequestFilter.all;

  Future<void> narrowTo(WithdrawalRequestFilter value) {
    if (value == filter) return Future<void>.value();

    filter = value;

    return load();
  }

  /// A request as a write answered with it: redrawn where it is, or added on top when it is new.
  void put(WithdrawalRequest request) {
    if (!replace(request)) insert(request);
  }

  @override
  Object identityOf(WithdrawalRequest item) => item.id;

  @override
  bool belongs(WithdrawalRequest item) => filter.covers(item);

  @override
  Future<Either<Failure, Paginated<WithdrawalRequest>>> fetchPage({
    String? search,
    required int page,
  }) => _getRequests(page: page, filter: filter);
}

typedef MyWithdrawalRequestsState = PagedState<WithdrawalRequest>;
