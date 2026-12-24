import 'package:dayaa/features/employee_wallet/repositories/balance_visibility_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'balance_visibility_cubit.freezed.dart';
part 'balance_visibility_state.dart';

/// The eye on the home card. It starts *read* rather than loading: the choice is already in
/// memory, and a balance that flashed before hiding would be the one thing this exists to stop.
class BalanceVisibilityCubit extends Cubit<BalanceVisibilityState> {
  BalanceVisibilityCubit({required BalanceVisibilityRepository repository})
    : _repository = repository,
      super(BalanceVisibilityState(isShown: repository.isShown));

  final BalanceVisibilityRepository _repository;

  /// Writes, then says what was kept: with nobody signed in nothing is, and it stays hidden.
  Future<void> toggle() async {
    await _repository.setShown(isShown: !state.isShown);

    if (isClosed) return;

    emit(BalanceVisibilityState(isShown: _repository.isShown));
  }
}
