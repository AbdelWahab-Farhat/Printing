part of 'instant_prices_cubit.dart';

/// Everything «البيع الفوري» can be.
@freezed
sealed class InstantPricesState with _$InstantPricesState {
  /// First load: the skeleton, never a price.
  const factory InstantPricesState.loading() = InstantPricesLoading;

  const factory InstantPricesState.loaded({
    required InstantPriceBoard board,

    /// The server could not confirm these prices: they are the last ones known, shown with
    /// «الأسعار قد لا تكون محدثة», and an instant order cannot be created until they are
    /// confirmed again (spec §8).
    @Default(false) bool isStale,

    /// Reading again over prices already on screen.
    @Default(false) bool isRefreshing,

    /// Products whose «تم الاطلاع» is on its way to the server.
    @Default(<int>{}) Set<int> acknowledging,
  }) = InstantPricesLoaded;

  /// Nothing to show: the first read failed and the phone has no saved copy.
  const factory InstantPricesState.failure(Failure failure) = InstantPricesFailure;
}
