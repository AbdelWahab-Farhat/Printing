import 'dart:async';

import 'package:dartz/dartz.dart' show Either;
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/print_schedule/models/print_schedule.dart';
import 'package:dayaa/features/print_schedule/usecases/print_schedule.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'print_schedule_cubit.freezed.dart';
part 'print_schedule_state.dart';

/// One schedule on screen: the active one when [id] is null, else the closed one asked for.
///
/// **The server's signal carries no data, so every signal is a refetch.** [refresh] is that
/// refetch done silently: the list stays on screen and a failed read leaves it as it was, so a
/// dropped connection never swaps a working list for an error. A signal missed while offline
/// costs one [liveResumed] refetch.
///
/// **Every write sends the `version` it last read.** A refusal with 409 means someone else
/// changed the schedule first, so the screen reads again; any other refusal changes nothing.
/// The write methods answer null when they were not attempted (a write is already under way, or
/// the screen is not an active schedule), so a caller shows no message for them.
class PrintScheduleCubit extends Cubit<PrintScheduleState> {
  PrintScheduleCubit({
    required int? id,
    required GetActivePrintSchedule getActive,
    required GetPrintSchedule getSchedule,
    required WatchPrintSchedule watch,
    required PrintScheduleLiveResumed liveResumed,
    required RemovePrintScheduleEntry removeEntry,
    required ReorderPrintSchedule reorder,
    required RollOverPrintSchedule rollOverSchedule,
    required ClosePrintSchedule closeSchedule,
  }) : _id = id,
       _getActive = getActive,
       _getSchedule = getSchedule,
       _removeEntry = removeEntry,
       _reorder = reorder,
       _rollOver = rollOverSchedule,
       _closeSchedule = closeSchedule,
       super(const PrintScheduleState.loading()) {
    _signals = watch().listen((_) => refresh());
    _resumes = liveResumed().listen((_) => refresh());
  }

  /// Not final: a roll-over closes the schedule this screen was opened on, so the screen
  /// follows the new one, or the next signal would read the old, closed schedule back.
  int? _id;
  final GetActivePrintSchedule _getActive;
  final GetPrintSchedule _getSchedule;
  final RemovePrintScheduleEntry _removeEntry;
  final ReorderPrintSchedule _reorder;
  final RollOverPrintSchedule _rollOver;
  final ClosePrintSchedule _closeSchedule;

  late final StreamSubscription<void> _signals;
  late final StreamSubscription<void> _resumes;

  /// Reads the schedule from a clean slate, with the spinner.
  Future<void> load() async {
    emit(const PrintScheduleState.loading());
    final result = await _fetch();
    if (isClosed) return;

    result.fold(
      (failure) => emit(PrintScheduleState.failure(failure)),
      (schedule) => emit(
        schedule == null
            ? const PrintScheduleState.empty()
            : PrintScheduleState.loaded(schedule: schedule),
      ),
    );
  }

  /// Reads again without the spinner. Over a list on screen it keeps the folds and drops
  /// those of entries that are gone; a refused read changes nothing.
  Future<void> refresh() async {
    final current = state;
    final result = await _fetch();
    if (isClosed) return;

    result.fold(
      (failure) {
        // Only a screen with nothing on it turns into an error. The empty state is an answer
        // too, so a refused read leaves it be.
        if (current is PrintScheduleLoading || current is PrintScheduleFailure) {
          emit(PrintScheduleState.failure(failure));
        }
      },
      (schedule) {
        if (schedule == null) {
          emit(const PrintScheduleState.empty());
          return;
        }

        // Read again: a toggle may have landed while the request was in flight.
        final latest = state;
        final unfolded = latest is PrintScheduleLoaded ? latest.unfolded : const <int>{};
        final present = {for (final entry in schedule.entries) entry.id};

        emit(
          latest is PrintScheduleLoaded
              ? latest.copyWith(
                  schedule: schedule,
                  unfolded: unfolded.intersection(present),
                  // Another schedule took this one's place: start it where a new visit starts.
                  tab: schedule.id == latest.schedule.id ? latest.tab : PrintScheduleTab.inProgress,
                )
              : PrintScheduleState.loaded(schedule: schedule),
        );
      },
    );
  }

  /// Folds or unfolds one entry. Local only: nothing is sent.
  void toggle(int entryId) {
    final current = state;
    if (current is! PrintScheduleLoaded) return;

    final unfolded = {...current.unfolded};
    if (!unfolded.remove(entryId)) unfolded.add(entryId);

    emit(current.copyWith(unfolded: unfolded));
  }

  /// Shows the other list. Local only. Finished work cannot be managed, so going to it ends
  /// manage mode.
  void selectTab(PrintScheduleTab tab) {
    final current = state;
    if (current is! PrintScheduleLoaded) return;

    emit(
      current.copyWith(tab: tab, managing: current.managing && tab == PrintScheduleTab.inProgress),
    );
  }

  /// Enters or leaves manage mode, on the in-progress list. Local only.
  void toggleManaging() {
    final current = state;
    if (current is! PrintScheduleLoaded || !current.schedule.isActive) return;

    emit(current.copyWith(managing: !current.managing, tab: PrintScheduleTab.inProgress));
  }

  /// Drags one entry, saving the whole new sequence.
  ///
  /// [fromIndex] and [toIndex] are places in the in-progress list, the one on screen, [toIndex]
  /// being where the entry ends up. **Only the incomplete entries change places**: a completed
  /// entry keeps its number, and the others share out the numbers they already had. The list
  /// shows the move at once and goes back to what it was if the server refuses.
  Future<Either<Failure, PrintSchedule>?> move(int fromIndex, int toIndex) {
    final current = state;
    if (current is! PrintScheduleLoaded) return Future.value();

    final entries = current.schedule.entries;
    final dragged = [...current.schedule.entriesOf(PrintScheduleTab.inProgress)];
    final inRange =
        fromIndex >= 0 && fromIndex < dragged.length && toIndex >= 0 && toIndex < dragged.length;
    if (!inRange || fromIndex == toIndex) return Future.value();

    dragged.insert(toIndex, dragged.removeAt(fromIndex));

    // The incomplete entries in their new order, poured back into the incomplete slots.
    final incomplete = dragged.iterator;
    final reordered = [
      for (final (index, entry) in entries.indexed)
        (entry.completed ? entry : (incomplete..moveNext()).current).copyWith(position: index + 1),
    ];

    return _write(
      (schedule) => _reorder(schedule.id, schedule.version, [for (final e in reordered) e.id]),
      optimistic: current.schedule.copyWith(entries: reordered),
    );
  }

  /// Takes one entry out of the schedule. The order itself is untouched.
  Future<Either<Failure, PrintSchedule>?> remove(int entryId) =>
      _write((schedule) => _removeEntry(schedule.id, schedule.version, entryId));

  /// Closes this schedule and opens the next with what is unfinished, in the same order.
  ///
  /// Sends no new orders: that is the pick page's job. The screen then shows the new schedule.
  Future<Either<Failure, PrintSchedule>?> rollOver() => _write(
    (schedule) => _rollOver(schedule.id, schedule.version, const <int>[]),
    shown: (_, next) {
      if (_id != null) _id = next.id;

      return PrintScheduleState.loaded(schedule: next);
    },
  );

  /// Closes the schedule, freezing its figures. The server answers with the closed schedule, and
  /// nothing is active after that, so the screen goes to the empty state.
  Future<Either<Failure, PrintSchedule>?> closeSchedule() => _write(
    (schedule) => _closeSchedule(schedule.id, schedule.version),
    shown: (current, closed) =>
        closed.isActive ? current.copyWith(schedule: closed) : const PrintScheduleState.empty(),
  );

  /// The one path every write takes.
  ///
  /// [optimistic] is put on screen before the answer and taken back if the answer is a refusal,
  /// unless a read has replaced it meanwhile: that read is newer than what [_write] remembers.
  /// [shown] says what the screen becomes on success; by default the same screen with the
  /// schedule the server returned.
  Future<Either<Failure, PrintSchedule>?> _write(
    Future<Either<Failure, PrintSchedule>> Function(PrintSchedule schedule) send, {
    PrintSchedule? optimistic,
    PrintScheduleState Function(PrintScheduleLoaded current, PrintSchedule result)? shown,
  }) async {
    final current = state;
    if (current is! PrintScheduleLoaded || current.saving || !current.schedule.isActive) {
      return null;
    }

    final before = current.schedule;
    emit(current.copyWith(schedule: optimistic ?? before, saving: true));

    final result = await send(before);
    if (isClosed) return result;

    final latest = state;
    if (latest is! PrintScheduleLoaded) return result;

    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) {
      emit(
        latest.copyWith(
          schedule: identical(latest.schedule, optimistic) ? before : latest.schedule,
          saving: false,
        ),
      );
      if (failure is ServerFailure && failure.statusCode == 409) await refresh();

      return result;
    }

    result.fold((_) {}, (schedule) {
      final done = latest.copyWith(
        schedule: schedule,
        unfolded: latest.unfolded.intersection({for (final e in schedule.entries) e.id}),
        saving: false,
      );
      emit(shown?.call(done, schedule) ?? done);
    });

    return result;
  }

  Future<Either<Failure, PrintSchedule?>> _fetch() {
    final id = _id;
    if (id == null) return _getActive();

    return _getSchedule(id).then((result) => result.map<PrintSchedule?>((schedule) => schedule));
  }

  @override
  Future<void> close() async {
    await _signals.cancel();
    await _resumes.cancel();

    return super.close();
  }
}
