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

    /// The server may already hold something newer: a re-read is under way, or was refused.
    @Default(false) bool outdated,
    Failure? actionFailure,

    /// The orders whose cards are open. They start folded, and stay open over a reload.
    @Default(<int>{}) Set<int> unfolded,
  }) = OrderBundleLoaded;

  /// The bundle was deleted; the page has nothing left to show and closes.
  const factory OrderBundleState.deleted() = OrderBundleDeleted;

  const factory OrderBundleState.failure(Failure failure) = OrderBundleFailure;
}
