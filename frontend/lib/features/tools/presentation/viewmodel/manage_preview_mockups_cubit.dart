import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/delete_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/get_all_preview_mockups.dart';
import 'package:dayaa/features/tools/usecases/reorder_preview_mockups.dart';
import 'package:dayaa/features/tools/usecases/update_preview_mockup.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'manage_preview_mockups_cubit.freezed.dart';
part 'manage_preview_mockups_state.dart';

/// The manage screen's list: every preview mockup, switched-off ones included.
///
/// The list is small and fully loaded, so the two quick actions (the active switch and a drag)
/// are **optimistic**: the screen changes at once and the call follows. A failure puts the
/// change back and is handed to the screen as the return value, to show once.
class ManagePreviewMockupsCubit extends Cubit<ManagePreviewMockupsState> {
  ManagePreviewMockupsCubit({
    required GetAllPreviewMockups getAll,
    required UpdatePreviewMockup update,
    required ReorderPreviewMockups reorder,
    required DeletePreviewMockup delete,
  }) : _getAll = getAll,
       _update = update,
       _reorder = reorder,
       _delete = delete,
       super(const ManagePreviewMockupsState.loading());

  final GetAllPreviewMockups _getAll;
  final UpdatePreviewMockup _update;
  final ReorderPreviewMockups _reorder;
  final DeletePreviewMockup _delete;

  List<PreviewMockup> get _items => switch (state) {
    ManagePreviewMockupsReady(:final mockups) => mockups,
    _ => const [],
  };

  /// Loads the list. Only the first load shows `loading`; a reload over a list keeps showing it
  /// and, if it fails, answers the failure instead of replacing the list with an error.
  Future<Failure?> load() async {
    final hadList = state is ManagePreviewMockupsReady;
    if (!hadList) emit(const ManagePreviewMockupsState.loading());

    final result = await _getAll();
    if (isClosed) return null;

    return result.fold(
      (failure) {
        if (!hadList) emit(ManagePreviewMockupsState.failed(failure));

        return hadList ? failure : null;
      },
      (mockups) {
        emit(ManagePreviewMockupsState.ready(mockups));

        return null;
      },
    );
  }

  /// Switches an item on or off. Answers the failure, or null when it was saved.
  Future<Failure?> setActive(PreviewMockup mockup, {required bool isActive}) async {
    final before = _items;

    _emitItems([
      for (final item in before) item.id == mockup.id ? item.copyWith(isActive: isActive) : item,
    ]);

    final result = await _update(mockup.id, NewPreviewMockup(isActive: isActive));
    if (isClosed) return null;

    return result.fold(
      (failure) {
        // Only this row goes back: another row may have changed while the call was in flight.
        _emitItems([for (final item in _items) item.id == mockup.id ? mockup : item]);

        return failure;
      },
      (saved) {
        _emitItems([for (final item in _items) item.id == saved.id ? saved : item]);

        return null;
      },
    );
  }

  /// Moves the item at [from] to [to] (the index after it is taken out, as
  /// `ReorderableListView.onReorderItem` reports it) and saves the order.
  ///
  /// On a failure the server's own list is read again, so the screen ends up showing what was
  /// really stored. Answers the failure, or null.
  Future<Failure?> reorder(int from, int to) async {
    final moved = [..._items];
    moved.insert(to, moved.removeAt(from));
    _emitItems(moved);

    final result = await _reorder([for (final item in moved) item.id]);
    if (isClosed) return null;

    final failure = result.fold<Failure?>((failure) => failure, (_) => null);
    if (failure != null) await load();

    return failure;
  }

  /// Removes an item. Answers the failure, or null when it is gone.
  Future<Failure?> remove(PreviewMockup mockup) async {
    final result = await _delete(mockup.id);
    if (isClosed) return null;

    return result.fold((failure) => failure, (_) {
      _emitItems([
        for (final item in _items)
          if (item.id != mockup.id) item,
      ]);

      return null;
    });
  }

  void _emitItems(List<PreviewMockup> items) => emit(ManagePreviewMockupsState.ready(items));
}
