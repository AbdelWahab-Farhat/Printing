import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/followups/models/followup_models.dart';
import 'package:dayaa/features/followups/repositories/followup_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Today's list on «متابعة العملاء» — mine, or a colleague's for a manager ([assigneeId]).
///
/// After an outcome is recorded the list is read again rather than patched: a «لم يرد» moves the
/// task to tomorrow, a callback may land on today, and the server is the one that knows.
class FollowupTodayCubit extends Cubit<FollowupTodayState> {
  FollowupTodayCubit({required FollowupRepository repository, this.assigneeId})
    : _repository = repository,
      super(const FollowupTodayLoading());

  final FollowupRepository _repository;

  /// Whose list; null for the signed-in employee's own.
  final int? assigneeId;

  Future<void> load() async {
    if (state is! FollowupTodayLoaded) emit(const FollowupTodayLoading());

    final result = await _repository.today(assigneeId: assigneeId);

    if (isClosed) return;

    emit(result.fold(FollowupTodayFailure.new, FollowupTodayLoaded.new));
  }

  /// Reads the list again when the one held is for a day before [now]'s: a list is today's
  /// only, and the server makes a day's tasks on its first read (see FollowupDayWatch).
  Future<void> reloadIfStale(DateTime now) async {
    final state = this.state;
    if (state is! FollowupTodayLoaded) return;

    final today =
        '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    if (state.today.date == today) return;

    await load();
  }

  /// Returns the failure to show, or null once the list has been read again.
  Future<Failure?> record(
    FollowupTask task,
    FollowupOutcome outcome, {
    String? note,
    DateTime? callbackOn,
    int? orderId,
  }) async {
    final result = await _repository.record(
      customerId: task.customerId,
      taskId: task.id,
      outcome: outcome,
      note: note,
      callbackOn: callbackOn,
      orderId: orderId,
    );

    return _thenReload(
      result.fold<Failure?>((failure) => failure, (_) => null),
    );
  }

  /// The orders «تم إنشاء طلب» may name for this task's customer.
  Future<Either<Failure, List<FollowupLinkableOrder>>> linkableOrders(
    FollowupTask task,
  ) => _repository.linkableOrders(task.customerId);

  /// Everyone who gets a list — for «نقل» on a colleague's list.
  Future<Either<Failure, List<FollowupWorker>>> workers() =>
      _repository.workers();

  /// Moves one task to another worker, then reads the list again.
  Future<Failure?> reassign(FollowupTask task, int toUserId) async {
    final result = await _repository.reassignOne(
      taskId: task.id,
      toUserId: toUserId,
    );

    return _thenReload(
      result.fold<Failure?>((failure) => failure, (_) => null),
    );
  }

  Future<Failure?> _thenReload(Failure? failure) async {
    if (failure != null || isClosed) return failure;

    await load();

    return null;
  }
}

sealed class FollowupTodayState {
  const FollowupTodayState();
}

final class FollowupTodayLoading extends FollowupTodayState {
  const FollowupTodayLoading();
}

final class FollowupTodayLoaded extends FollowupTodayState {
  const FollowupTodayLoaded(this.today);

  final FollowupToday today;
}

final class FollowupTodayFailure extends FollowupTodayState {
  const FollowupTodayFailure(this.failure);

  final Failure failure;
}
