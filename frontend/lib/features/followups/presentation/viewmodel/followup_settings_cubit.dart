import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «إعدادات المتابعة»: the numbers, and the workers for «نقل المهام».
class FollowupSettingsCubit extends Cubit<FollowupSettingsState> {
  FollowupSettingsCubit({required FollowupRepository repository})
    : _repository = repository,
      super(const FollowupSettingsLoading());

  final FollowupRepository _repository;

  Future<void> load() async {
    emit(const FollowupSettingsLoading());

    final settings = await _repository.settings();
    final workers = await _repository.workers();

    if (isClosed) return;

    emit(
      settings.fold(
        FollowupSettingsFailure.new,
        (settings) => workers.fold(
          FollowupSettingsFailure.new,
          (workers) =>
              FollowupSettingsLoaded(settings: settings, workers: workers),
        ),
      ),
    );
  }

  /// Saves and keeps the server's answer. Returns the failure to show, or null.
  Future<Failure?> save(Map<String, Object> values) async {
    final current = state;
    final result = await _repository.updateSettings(values);

    if (isClosed) return null;

    return result.fold((failure) => failure, (saved) {
      emit(
        FollowupSettingsLoaded(
          settings: saved,
          workers: current is FollowupSettingsLoaded
              ? current.workers
              : const [],
        ),
      );

      return null;
    });
  }

  /// Every open task one employee holds — the list «نقل المهام» ticks from.
  Future<Either<Failure, List<FollowupTask>>> openTasksOf(int userId) =>
      _repository.openTasksOf(userId);

  /// Moves one employee's open tasks to another — only [taskIds] when given. Returns the
  /// failure, or how many moved.
  Future<(Failure?, int)> reassignAll({
    required int fromUserId,
    required int toUserId,
    List<int>? taskIds,
  }) async {
    final result = await _repository.reassignAll(
      fromUserId: fromUserId,
      toUserId: toUserId,
      taskIds: taskIds,
    );

    final failure = result.fold<Failure?>((failure) => failure, (_) => null);

    if (failure != null || isClosed) return (failure, 0);

    final moved = result.getOrElse(() => 0);
    final workers = await _repository.workers();
    final current = state;

    if (!isClosed && current is FollowupSettingsLoaded) {
      workers.fold((_) {}, (workers) {
        emit(
          FollowupSettingsLoaded(settings: current.settings, workers: workers),
        );
      });
    }

    return (null, moved);
  }
}

sealed class FollowupSettingsState {
  const FollowupSettingsState();
}

final class FollowupSettingsLoading extends FollowupSettingsState {
  const FollowupSettingsLoading();
}

final class FollowupSettingsLoaded extends FollowupSettingsState {
  const FollowupSettingsLoaded({required this.settings, required this.workers});

  final FollowupSettings settings;
  final List<FollowupWorker> workers;
}

final class FollowupSettingsFailure extends FollowupSettingsState {
  const FollowupSettingsFailure(this.failure);

  final Failure failure;
}
