import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/network/paginated.dart';
import 'package:dayaa/features/carrier/models/nawris_geography.dart';
import 'package:dayaa/features/carrier/usecases/nawris_geography.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'nawris_geography_cubit.freezed.dart';

/// What the «مناطق نورس» screen shows.
@freezed
abstract class NawrisGeographyState with _$NawrisGeographyState {
  const factory NawrisGeographyState({
    /// The latest run that was not a dry run, from the runs list: it carries no report.
    NawrisGeographyRun? latestRun,

    /// The last dry run, with its report: what a real run would do, written nowhere.
    NawrisGeographyRun? preview,
    @Default(<NawrisGeographyChange>[]) List<NawrisGeographyChange> pending,

    /// How many changes wait on the server, from the list's `meta.total`: more than [pending]
    /// holds when the read stopped at its page cap. Null until a load succeeds.
    int? pendingTotal,
    @Default(<NawrisGeographyChange>[]) List<NawrisGeographyChange> history,
    @Default(false) bool loading,
    @Default(false) bool syncing,
    String? error,
  }) = _NawrisGeographyState;
}

/// The Nawris geography screen: when it last synced, what waits for a decision, and what was
/// applied by itself.
class NawrisGeographyCubit extends Cubit<NawrisGeographyState> {
  NawrisGeographyCubit({
    required GetNawrisGeographyRuns getRuns,
    required GetNawrisGeographyRun getRun,
    required SyncNawrisGeography sync,
    required GetNawrisGeographyChanges getChanges,
    required ApproveNawrisGeographyChange approve,
    required RejectNawrisGeographyChange reject,
    required RejectNawrisNewAreas rejectNewAreas,
    this.pollInterval = const Duration(seconds: 2),
    this.maxPolls = 90,
  }) : _getRuns = getRuns,
       _getRun = getRun,
       _sync = sync,
       _getChanges = getChanges,
       _approve = approve,
       _reject = reject,
       _rejectNewAreas = rejectNewAreas,
       super(const NawrisGeographyState());

  final GetNawrisGeographyRuns _getRuns;
  final GetNawrisGeographyRun _getRun;
  final SyncNawrisGeography _sync;
  final GetNawrisGeographyChanges _getChanges;
  final ApproveNawrisGeographyChange _approve;
  final RejectNawrisGeographyChange _reject;
  final RejectNawrisNewAreas _rejectNewAreas;

  /// How long to wait between two looks at a running sync.
  final Duration pollInterval;

  /// How many looks before the screen stops waiting.
  final int maxPolls;

  static const String stillRunning = 'المزامنة ما زالت جارية — حدّث الصفحة لاحقاً';

  /// Safety cap on the pages read for one list, so a runaway answer cannot loop forever.
  static const int _maxPages = 20;

  /// The most the server hands out in one page.
  static const int _perPage = 100;

  Future<void> load() async {
    emit(state.copyWith(loading: true, error: null));

    final runs = await _getRuns(page: 1);
    final pending = await _allPending();
    final history = await _getChanges(status: 'applied', page: 1);

    if (isClosed) return;

    NawrisGeographyRun? latest;
    String? error;

    runs.fold((failure) => error = failure.message, (page) {
      for (final run in page.items) {
        if (!run.dryRun) {
          latest = run;
          break;
        }
      }
    });
    pending.fold((failure) => error ??= failure.message, (_) {});
    history.fold((failure) => error ??= failure.message, (_) {});

    emit(
      state.copyWith(
        loading: false,
        latestRun: latest ?? state.latestRun,
        pending: pending.fold((_) => state.pending, (got) => got.rows),
        pendingTotal: pending.fold((_) => state.pendingTotal, (got) => got.total),
        history: history.fold((_) => state.history, (page) => page.items),
        error: error,
      ),
    );
  }

  /// Starts a sync and waits for it. A dry run leaves its report in [NawrisGeographyState.preview]
  /// and changes nothing else; a real one reloads the screen.
  Future<void> sync({required bool dryRun}) async {
    emit(state.copyWith(syncing: true, error: null, preview: dryRun ? null : state.preview));

    final started = await _sync(dryRun: dryRun);

    if (isClosed) return;

    var run = started.fold<NawrisGeographyRun?>((failure) {
      emit(state.copyWith(syncing: false, error: failure.message));
      return null;
    }, (value) => value);

    if (run == null) return;

    var polls = 0;

    while (run!.isRunning && polls < maxPolls) {
      await Future<void>.delayed(pollInterval);
      polls++;

      final answer = await _getRun(run.id);

      if (isClosed) return;

      final next = answer.fold<NawrisGeographyRun?>((failure) {
        emit(state.copyWith(syncing: false, error: failure.message));
        return null;
      }, (value) => value);

      if (next == null) return;

      run = next;
    }

    if (run.isRunning) {
      emit(state.copyWith(syncing: false, error: stillRunning));
      return;
    }

    final failed = run.status == 'failed';
    final message = failed ? (run.error ?? FailureMessages.generic) : null;

    if (dryRun) {
      emit(state.copyWith(syncing: false, preview: failed ? null : run, error: message));
      return;
    }

    await load();

    if (isClosed) return;

    emit(state.copyWith(syncing: false, latestRun: run, error: message));
  }

  Future<void> approve(int id, {String? name}) async {
    emit(state.copyWith(error: null));

    final result = await _approve(id, name: name);

    if (isClosed) return;

    await result.fold(_refused, (_) async {
      _drop((c) => c.id == id);
      await _reloadHistory();
    });
  }

  Future<void> reject(int id) async {
    emit(state.copyWith(error: null));

    final result = await _reject(id);

    if (isClosed) return;

    await result.fold(_refused, (_) async {
      _drop((c) => c.id == id);
      await _reloadHistory();
    });
  }

  /// Shows why a decision failed. When the server answered, the row may have been decided
  /// elsewhere or superseded by a sync meanwhile, so the list is read again rather than left
  /// offering a row that no longer waits.
  Future<void> _refused(Failure failure) async {
    emit(state.copyWith(error: failure.message));

    if (failure is! ServerFailure) return;

    final pending = await _allPending();

    if (isClosed) return;

    // A failed reload keeps the list as it was; the first message is the one that matters.
    pending.fold((_) {}, (got) => emit(state.copyWith(pending: got.rows, pendingTotal: got.total)));
  }

  /// Ignores every pending new-area suggestion of one city at once.
  Future<void> rejectNewAreas(int cityId) async {
    emit(state.copyWith(error: null));

    final result = await _rejectNewAreas(cityId);

    if (isClosed) return;

    await result.fold(
      (failure) async => emit(state.copyWith(error: failure.message)),
      (_) async {
        _drop((c) => c.kind == 'area_new' && c.city?.id == cityId);
        await _reloadHistory();
      },
    );
  }

  /// Takes decided rows out of [NawrisGeographyState.pending] and lowers the server total by as
  /// many.
  void _drop(bool Function(NawrisGeographyChange) test) {
    final kept = [
      for (final change in state.pending)
        if (!test(change)) change,
    ];
    final total = state.pendingTotal;

    emit(
      state.copyWith(
        pending: kept,
        pendingTotal: total == null ? null : total - (state.pending.length - kept.length),
      ),
    );
  }

  Future<void> _reloadHistory() async {
    final history = await _getChanges(status: 'applied', page: 1);

    if (isClosed) return;

    history.fold(
      (failure) => emit(state.copyWith(error: failure.message)),
      (page) => emit(state.copyWith(history: page.items)),
    );
  }

  /// Every pending page, the largest the server allows, with the server's own total: the review
  /// list must not hide a suggestion on page two. The server puts new areas last, so if the cap
  /// ever cuts the list short it is new areas that go unseen, never a missing city.
  Future<Either<Failure, ({List<NawrisGeographyChange> rows, int total})>> _allPending() async {
    final rows = <NawrisGeographyChange>[];
    var total = 0;

    for (var page = 1; page <= _maxPages; page++) {
      final answer = await _getChanges(status: 'pending', page: page, perPage: _perPage);
      final Paginated<NawrisGeographyChange>? got = answer.fold((_) => null, (value) => value);

      if (got == null) return answer.map((_) => (rows: rows, total: total));

      rows.addAll(got.items);
      total = got.meta.total;

      if (!got.meta.hasMore) break;
    }

    return Right((rows: rows, total: total));
  }
}
