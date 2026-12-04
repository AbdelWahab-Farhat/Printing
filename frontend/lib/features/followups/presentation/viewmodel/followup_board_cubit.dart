import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «لوحة المتابعة» — a period, and the board for it. Opens on the current month.
class FollowupBoardCubit extends Cubit<FollowupBoardState> {
  FollowupBoardCubit({required FollowupRepository repository, DateTime? now})
    : _repository = repository,
      super(FollowupBoardState.thisMonth(now ?? DateTime.now()));

  final FollowupRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearFailure: true));

    final result = await _repository.board(from: state.from, to: state.to);

    if (isClosed) return;

    emit(
      result.fold(
        (failure) => state.copyWith(isLoading: false, failure: failure),
        (board) => state.copyWith(isLoading: false, board: board),
      ),
    );
  }

  /// Moves to another period. The old figures go at once: they belong to the old period, and
  /// left on screen under the new one they would pass for its numbers if the load fails.
  Future<void> setPeriod(DateTime from, DateTime to) async {
    emit(FollowupBoardState(from: from, to: to));
    await load();
  }
}

class FollowupBoardState {
  const FollowupBoardState({
    required this.from,
    required this.to,
    this.isLoading = true,
    this.board,
    this.failure,
  });

  factory FollowupBoardState.thisMonth(DateTime now) => FollowupBoardState(
    from: DateTime(now.year, now.month),
    to: DateTime(now.year, now.month, now.day),
  );

  final DateTime from;
  final DateTime to;
  final bool isLoading;
  final FollowupBoard? board;
  final Failure? failure;

  FollowupBoardState copyWith({
    DateTime? from,
    DateTime? to,
    bool? isLoading,
    FollowupBoard? board,
    Failure? failure,
    bool clearFailure = false,
  }) => FollowupBoardState(
    from: from ?? this.from,
    to: to ?? this.to,
    isLoading: isLoading ?? this.isLoading,
    board: board ?? this.board,
    failure: clearFailure ? null : (failure ?? this.failure),
  );
}
