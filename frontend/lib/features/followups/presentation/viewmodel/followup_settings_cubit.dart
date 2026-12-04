import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «إعدادات المتابعة»: the numbers the morning run reads. Moving tasks between employees lives
/// with the employees — see `FollowupReassignCubit`.
class FollowupSettingsCubit extends Cubit<FollowupSettingsState> {
  FollowupSettingsCubit({required FollowupRepository repository})
    : _repository = repository,
      super(const FollowupSettingsLoading());

  final FollowupRepository _repository;

  Future<void> load() async {
    emit(const FollowupSettingsLoading());

    final result = await _repository.settings();

    if (isClosed) return;

    emit(result.fold(FollowupSettingsFailure.new, FollowupSettingsLoaded.new));
  }

  /// Saves and keeps the server's answer. Returns the failure to show, or null.
  Future<Failure?> save(Map<String, Object> values) async {
    final result = await _repository.updateSettings(values);

    if (isClosed) return null;

    return result.fold((failure) => failure, (saved) {
      emit(FollowupSettingsLoaded(saved));

      return null;
    });
  }
}

sealed class FollowupSettingsState {
  const FollowupSettingsState();
}

final class FollowupSettingsLoading extends FollowupSettingsState {
  const FollowupSettingsLoading();
}

final class FollowupSettingsLoaded extends FollowupSettingsState {
  const FollowupSettingsLoaded(this.settings);

  final FollowupSettings settings;
}

final class FollowupSettingsFailure extends FollowupSettingsState {
  const FollowupSettingsFailure(this.failure);

  final Failure failure;
}
