import 'dart:async';

import 'package:dayaa_client/core/error/failure.dart';
import 'package:dayaa_client/features/tools/models/preview_mockup.dart';
import 'package:dayaa_client/features/tools/usecases/get_preview_mockups.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'preview_mockups_cubit.freezed.dart';
part 'preview_mockups_state.dart';

/// Loads the active preview mockups for the design preview page.
class PreviewMockupsCubit extends Cubit<PreviewMockupsState> {
  PreviewMockupsCubit(this._getPreviewMockups) : super(const PreviewMockupsState.loading());

  final GetPreviewMockups _getPreviewMockups;

  final StreamController<Failure> _reloadFailures = StreamController<Failure>.broadcast();

  /// A reload that failed while a list was already on screen.
  ///
  /// The list stays as it was, so the page keeps its design, placement and selection; the
  /// failure arrives here as an event to show once.
  Stream<Failure> get reloadFailures => _reloadFailures.stream;

  /// Loads the list. Only the first load (or a retry after a failure) shows `loading`; a reload
  /// over a ready list keeps showing it.
  Future<void> load() async {
    final hadList = state is PreviewMockupsReady;
    if (!hadList) emit(const PreviewMockupsState.loading());

    final result = await _getPreviewMockups();

    if (isClosed) return;

    if (hadList) {
      final failure = result.fold<Failure?>((f) => f, (_) => null);
      if (failure != null) {
        _reloadFailures.add(failure);

        return;
      }
    }

    emit(
      result.fold(
        PreviewMockupsState.failed,
        (mockups) => mockups.isEmpty
            ? const PreviewMockupsState.empty()
            : PreviewMockupsState.ready(mockups),
      ),
    );
  }

  @override
  Future<void> close() {
    unawaited(_reloadFailures.close());

    return super.close();
  }
}
