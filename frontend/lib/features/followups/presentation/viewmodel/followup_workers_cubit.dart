import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «موظفو المتابعة» — everyone who gets a daily list, with today's load.
class FollowupWorkersCubit extends Cubit<FollowupWorkersState> {
  FollowupWorkersCubit({required FollowupRepository repository})
    : _repository = repository,
      super(const FollowupWorkersLoading());

  final FollowupRepository _repository;

  Future<void> load() async {
    if (state is! FollowupWorkersLoaded) emit(const FollowupWorkersLoading());

    final result = await _repository.workers();

    if (isClosed) return;

    emit(result.fold(FollowupWorkersFailure.new, FollowupWorkersLoaded.new));
  }
}

sealed class FollowupWorkersState {
  const FollowupWorkersState();
}

final class FollowupWorkersLoading extends FollowupWorkersState {
  const FollowupWorkersLoading();
}

final class FollowupWorkersLoaded extends FollowupWorkersState {
  const FollowupWorkersLoaded(this.workers);

  final List<FollowupWorker> workers;
}

final class FollowupWorkersFailure extends FollowupWorkersState {
  const FollowupWorkersFailure(this.failure);

  final Failure failure;
}
