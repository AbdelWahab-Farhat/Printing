part of 'preview_mockups_cubit.dart';

/// The list of products the preview can show.
@freezed
sealed class PreviewMockupsState with _$PreviewMockupsState {
  const factory PreviewMockupsState.loading() = PreviewMockupsLoading;

  const factory PreviewMockupsState.failed(Failure failure) = PreviewMockupsFailed;

  /// The server answered with no active product.
  const factory PreviewMockupsState.empty() = PreviewMockupsEmpty;

  const factory PreviewMockupsState.ready(List<PreviewMockup> mockups) = PreviewMockupsReady;
}
