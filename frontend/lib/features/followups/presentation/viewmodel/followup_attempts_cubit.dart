import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/core/pagination/paged_cubit.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';

/// The attempts behind one number on «لوحة المتابعة» — fixed by the [FollowupAttemptsFilter]
/// it opened with, paged by the core list. No search: the board already narrowed it.
class FollowupAttemptsCubit extends PagedCubit<FollowupAttempt> {
  FollowupAttemptsCubit({
    required FollowupRepository repository,
    required this.filter,
  }) : _repository = repository;

  final FollowupRepository _repository;
  final FollowupAttemptsFilter filter;

  @override
  Future<Either<Failure, Paginated<FollowupAttempt>>> fetchPage({
    String? search,
    required int page,
  }) => _repository.boardAttempts(filter, page: page);

  @override
  Object identityOf(FollowupAttempt item) => item.id;
}
