part of 'my_wallet_cubit.dart';

@freezed
sealed class MyWalletState with _$MyWalletState {
  const factory MyWalletState.loading() = MyWalletLoading;

  const factory MyWalletState.failed(Failure failure) = MyWalletFailed;

  const factory MyWalletState.loaded(
    EmployeeWallet wallet, {

    /// إعادةُ قراءةٍ فشلت والرقم باقٍ على ما قبلها.
    Failure? refreshFailure,
  }) = MyWalletLoaded;
}
