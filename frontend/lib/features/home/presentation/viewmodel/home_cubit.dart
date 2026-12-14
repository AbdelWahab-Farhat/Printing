import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/widgets/profile_photo_sheet.dart';
import 'package:dayaa/features/auth/models/auth_user.dart';
import 'package:dayaa/features/auth/usecases/change_my_photo.dart';
import 'package:dayaa/features/auth/usecases/get_current_user.dart';
import 'package:dayaa/features/home/models/home_summary.dart';
import 'package:dayaa/features/home/usecases/get_home_summary.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'home_cubit.freezed.dart';
part 'home_state.dart';

/// The ViewModel behind the home screen: who is signed in, and what the numbers say.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required GetCurrentUser getCurrentUser,
    required GetHomeSummary getHomeSummary,
    required ChangeMyPhoto changeMyPhoto,
  }) : _getCurrentUser = getCurrentUser,
       _getHomeSummary = getHomeSummary,
       _changeMyPhoto = changeMyPhoto,
       super(const HomeState.initial());

  final GetCurrentUser _getCurrentUser;
  final GetHomeSummary _getHomeSummary;
  final ChangeMyPhoto _changeMyPhoto;

  /// My profile photo, set or removed from the home card. The card is redrawn with the account
  /// the server answers with; the numbers are not re-read.
  ///
  /// Answers the failure, if any, for the card to show — the screen behind it stays as it was.
  Future<Failure?> changePhoto(ProfilePhotoChange change) async {
    final result = await _changeMyPhoto(change);
    if (isClosed) return null;

    return result.fold((failure) => failure, (user) {
      if (state case final HomeLoaded loaded) emit(loaded.copyWith(user: user));

      return null;
    });
  }

  /// Which request is the latest. Two pulls in a row can answer out of order; only the newest
  /// may land, so an older answer never replaces fresher numbers (dashboard.md §10, QA40).
  int _generation = 0;

  /// First load. Shows a skeleton, because there is nothing on screen to keep.
  Future<void> load() async {
    emit(const HomeState.loading());
    await _fetch();
  }

  /// Pull to refresh, a retry, or the way back to the screen. Whatever is on screen stays there
  /// while the request runs, and survives its failure — throwing away a working screen because
  /// a refresh timed out is the worst of the available answers. The failure is kept beside the
  /// old numbers instead, so the screen can say they may be stale.
  Future<void> refresh() async {
    if (state case final HomeLoaded loaded) {
      // Captured *before* the refreshing flag goes up: passing the current state instead would
      // hand `_fetch` the spinner state as its fallback, and a failed refresh would leave the
      // screen refreshing forever.
      final lastGood = loaded.copyWith(isRefreshing: false, refreshError: null);

      emit(loaded.copyWith(isRefreshing: true, refreshError: null));
      await _fetch(previous: lastGood);

      return;
    }

    await load();
  }

  Future<void> _fetch({HomeLoaded? previous}) async {
    final generation = ++_generation;

    // Started together rather than awaited in turn: the identity and the numbers do not depend
    // on each other, so the screen waits for the slower one instead of for their sum.
    final pendingUser = _getCurrentUser();
    final pendingSummary = _getHomeSummary();

    final userResult = await pendingUser;
    final summaryResult = await pendingSummary;

    // The screen may have been left while the two were in flight; emitting into a closed Cubit
    // throws. And a newer request has been sent since: its answer is the one to show.
    if (isClosed || generation != _generation) return;

    // Either both halves arrived or the screen has a failure to report: a card that cannot name
    // who is signed in, or numbers with nobody's name on them, is not worth drawing.
    final result = userResult.bind<HomeState>(
      (user) => summaryResult.map((summary) => HomeState.loaded(user: user, summary: summary)),
    );

    emit(
      result.fold(
        // A refresh that fails leaves the last good screen up rather than replacing real
        // numbers with an error page, and says why beside them.
        (failure) => previous?.copyWith(refreshError: failure) ?? HomeState.failure(failure),
        (loaded) => loaded,
      ),
    );
  }
}
