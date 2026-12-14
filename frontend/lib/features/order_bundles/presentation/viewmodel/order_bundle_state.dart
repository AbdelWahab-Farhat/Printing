part of 'order_bundle_cubit.dart';

/// The bundle page, as a closed set of shapes.
///
/// [OrderBundleLoaded] carries `busy` and `actionFailure` rather than there being a case for
/// each: a write that is under way or refused must leave the bundle on screen, with the server's
/// sentence over the top, instead of swapping the page for a spinner or an error.
@freezed
sealed class OrderBundleState with _$OrderBundleState {
  const factory OrderBundleState.loading() = OrderBundleLoading;

  const factory OrderBundleState.loaded({
    required OrderBundle bundle,
    @Default(false) bool busy,
    Failure? actionFailure,
  }) = OrderBundleLoaded;

  /// The bundle was deleted; the page has nothing left to show and closes.
  const factory OrderBundleState.deleted() = OrderBundleDeleted;

  const factory OrderBundleState.failure(Failure failure) = OrderBundleFailure;
}
