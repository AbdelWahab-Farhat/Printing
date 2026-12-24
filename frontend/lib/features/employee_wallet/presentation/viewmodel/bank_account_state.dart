part of 'bank_account_cubit.dart';

@freezed
sealed class BankAccountState with _$BankAccountState {
  const factory BankAccountState.idle() = BankAccountIdle;

  const factory BankAccountState.saving() = BankAccountSaving;

  const factory BankAccountState.removing() = BankAccountRemoving;

  const factory BankAccountState.failed(Failure failure) = BankAccountFailed;

  const factory BankAccountState.done(EmployeeWallet wallet) = BankAccountDone;
}

extension BankAccountProgress on BankAccountState {
  /// A write is on its way.
  bool get isBusy => this is BankAccountSaving || this is BankAccountRemoving;
}
