part of 'save_preview_mockup_cubit.dart';

/// Everything the form's save can be.
@freezed
sealed class SavePreviewMockupState with _$SavePreviewMockupState {
  const factory SavePreviewMockupState.initial() = SavePreviewMockupInitial;

  /// In flight: the button spins and the form is locked.
  const factory SavePreviewMockupState.submitting() = SavePreviewMockupSubmitting;

  /// Saved; carries what the server stored.
  const factory SavePreviewMockupState.success(PreviewMockup mockup) = SavePreviewMockupSuccess;

  /// The fields were saved but the new photo was not uploaded.
  const factory SavePreviewMockupState.imageFailed(PreviewMockup mockup, Failure failure) =
      SavePreviewMockupImageFailed;

  /// Deleted.
  const factory SavePreviewMockupState.deleted() = SavePreviewMockupDeleted;

  const factory SavePreviewMockupState.failure(Failure failure) = SavePreviewMockupFailure;
}

extension SavePreviewMockupStateX on SavePreviewMockupState {
  bool get isSubmitting => this is SavePreviewMockupSubmitting;

  /// The server's complaint about [field] (a request key such as `name` or `margin_start_cm`),
  /// to show under the box that holds it.
  String? fieldError(String field) => switch (this) {
    SavePreviewMockupFailure(:final failure) => switch (failure) {
      ServerFailure(:final fieldErrors) => fieldErrors?[field]?.firstOrNull,
      _ => null,
    },
    _ => null,
  };
}
