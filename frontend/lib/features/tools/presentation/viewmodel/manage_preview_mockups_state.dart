part of 'manage_preview_mockups_cubit.dart';

/// The manage screen's list.
@freezed
sealed class ManagePreviewMockupsState with _$ManagePreviewMockupsState {
  const factory ManagePreviewMockupsState.loading() = ManagePreviewMockupsLoading;

  const factory ManagePreviewMockupsState.failed(Failure failure) = ManagePreviewMockupsFailed;

  /// The list, possibly empty.
  const factory ManagePreviewMockupsState.ready(List<PreviewMockup> mockups) =
      ManagePreviewMockupsReady;
}
