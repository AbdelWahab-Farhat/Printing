import 'package:dartz/dartz.dart';
import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/core/files/picked_file.dart';
import 'package:dayaa/features/tools/models/new_preview_mockup.dart';
import 'package:dayaa/features/tools/models/preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/create_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/delete_preview_mockup.dart';
import 'package:dayaa/features/tools/usecases/replace_preview_mockup_image.dart';
import 'package:dayaa/features/tools/usecases/update_preview_mockup.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'save_preview_mockup_cubit.freezed.dart';
part 'save_preview_mockup_state.dart';

/// The form's ViewModel: adds or changes one preview mockup, or deletes it.
class SavePreviewMockupCubit extends Cubit<SavePreviewMockupState> {
  SavePreviewMockupCubit({
    required CreatePreviewMockup create,
    required UpdatePreviewMockup update,
    required ReplacePreviewMockupImage replaceImage,
    required DeletePreviewMockup delete,
  }) : _create = create,
       _update = update,
       _replaceImage = replaceImage,
       _delete = delete,
       super(const SavePreviewMockupState.initial());

  final CreatePreviewMockup _create;
  final UpdatePreviewMockup _update;
  final ReplacePreviewMockupImage _replaceImage;
  final DeletePreviewMockup _delete;

  /// Adds when [id] is null (the photo [image] is then required), changes when it is not.
  ///
  /// A change goes as a JSON `PATCH`; a photo picked while editing goes after it, as its own
  /// call. If that second call fails the fields are already saved, and the failure says so by
  /// being the photo's own.
  Future<void> submit({int? id, required NewPreviewMockup data, PickedFile? image}) async {
    // A second tap while the first request is in flight would be a second POST.
    if (state.isSubmitting) return;

    emit(const SavePreviewMockupState.submitting());

    final Either<Failure, PreviewMockup> saved;

    if (id == null) {
      if (image == null) {
        emit(const SavePreviewMockupState.failure(Failure.unexpected(message: 'اختر صورة الصنف')));

        return;
      }
      saved = await _create(data, image);
    } else {
      final updated = await _update(id, data);
      final fields = updated.fold<PreviewMockup?>((_) => null, (mockup) => mockup);

      if (fields != null && image != null) {
        final replaced = await _replaceImage(id, image);
        if (isClosed) return;

        // The fields are saved even though the photo is not: say so, and carry what was stored.
        emit(
          replaced.fold(
            (failure) => SavePreviewMockupState.imageFailed(fields, failure),
            SavePreviewMockupState.success,
          ),
        );

        return;
      }

      saved = updated;
    }

    if (isClosed) return;

    emit(saved.fold(SavePreviewMockupState.failure, SavePreviewMockupState.success));
  }

  /// Deletes the mockup [id].
  Future<void> remove(int id) async {
    if (state.isSubmitting) return;

    emit(const SavePreviewMockupState.submitting());

    final result = await _delete(id);
    if (isClosed) return;

    emit(
      result.fold(SavePreviewMockupState.failure, (_) => const SavePreviewMockupState.deleted()),
    );
  }

  /// Clears a failure as soon as the user starts correcting it.
  void clearFailure() {
    if (state is SavePreviewMockupFailure) emit(const SavePreviewMockupState.initial());
  }
}
