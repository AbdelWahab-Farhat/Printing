part of 'balance_visibility_cubit.dart';

@freezed
abstract class BalanceVisibilityState with _$BalanceVisibilityState {
  const factory BalanceVisibilityState({required bool isShown}) = _BalanceVisibilityState;
}
