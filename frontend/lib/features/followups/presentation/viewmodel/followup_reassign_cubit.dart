import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «نقل مهام بين الموظفين»: the follow-up employees, one employee's open tasks, and the move.
class FollowupReassignCubit extends Cubit<FollowupReassignState> {
  FollowupReassignCubit({required FollowupRepository repository})
    : _repository = repository,
      super(const FollowupReassignLoading());

  final FollowupRepository _repository;

  Future<void> load() async {
    if (state is! FollowupReassignLoaded) emit(const FollowupReassignLoading());

    final result = await _repository.workers();

    if (isClosed) return;

    emit(result.fold(FollowupReassignFailure.new, FollowupReassignLoaded.new));
  }

  /// Every open task one employee holds — the list the move ticks from.
  Future<Either<Failure, List<FollowupTask>>> openTasksOf(int userId) =>
      _repository.openTasksOf(userId);

  /// Moves [taskIds] from one employee to another, then reads the employees' counts again.
  /// Returns the failure, or how many moved.
  Future<(Failure?, int)> move({
    required int fromUserId,
    required int toUserId,
    required List<int> taskIds,
  }) async {
    final result = await _repository.reassignAll(
      fromUserId: fromUserId,
      toUserId: toUserId,
      taskIds: taskIds,
    );

    final failure = result.fold<Failure?>((failure) => failure, (_) => null);

    if (failure != null || isClosed) return (failure, 0);

    await load();

    return (null, result.getOrElse(() => 0));
  }
}

sealed class FollowupReassignState {
  const FollowupReassignState();
}

final class FollowupReassignLoading extends FollowupReassignState {
  const FollowupReassignLoading();
}

final class FollowupReassignLoaded extends FollowupReassignState {
  const FollowupReassignLoaded(this.workers);

  final List<FollowupWorker> workers;
}

final class FollowupReassignFailure extends FollowupReassignState {
  const FollowupReassignFailure(this.failure);

  final Failure failure;
}
