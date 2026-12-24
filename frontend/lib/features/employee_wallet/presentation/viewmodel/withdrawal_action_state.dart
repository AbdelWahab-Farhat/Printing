part of 'withdrawal_action_cubit.dart';

@freezed
sealed class WithdrawalActionState with _$WithdrawalActionState {
  const factory WithdrawalActionState.idle() = WithdrawalActionIdle;

  const factory WithdrawalActionState.working() = WithdrawalActionWorking;

  const factory WithdrawalActionState.failed(Failure failure) = WithdrawalActionFailed;

  const factory WithdrawalActionState.done(WithdrawalRequestWrite write) = WithdrawalActionDone;
}
