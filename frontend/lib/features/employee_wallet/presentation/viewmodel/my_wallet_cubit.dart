import 'package:dayaa/core/error/failure.dart';
import 'package:dayaa/features/employee_wallet/models/employee_wallet_models.dart';
import 'package:dayaa/features/employee_wallet/usecases/employee_wallet_usecases.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'my_wallet_cubit.freezed.dart';
part 'my_wallet_state.dart';

/// The reader's own wallet: the head of «محفظتي», and the panel on the home card and above the
/// designer's queue.
///
/// **It reads and never writes.** A request, a cancellation and the bank account are written by
/// their own cubits, which hand the wallet the server answered with to [show].
class MyWalletCubit extends Cubit<MyWalletState> {
  MyWalletCubit({required GetMyWallet getWallet})
    : _getWallet = getWallet,
      super(const MyWalletState.loading());

  final GetMyWallet _getWallet;

  int _requestId = 0;

  Future<void> load() async {
    final requestId = ++_requestId;
    final previous = switch (state) {
      MyWalletLoaded(:final wallet) => wallet,
      _ => null,
    };

    if (state is MyWalletFailed) emit(const MyWalletState.loading());

    final result = await _getWallet();

    if (isClosed || requestId != _requestId) return;

    emit(
      result.fold(
        (failure) => previous == null
            ? MyWalletState.failed(failure)
            : MyWalletState.loaded(previous, refreshFailure: failure),
        (wallet) => MyWalletState.loaded(wallet),
      ),
    );
  }

  /// The wallet as «محفظتي» read it, or as a write answered with it: drawn without a request, and
  /// any older read still on its way is dropped.
  void show(EmployeeWallet wallet) {
    _requestId++;

    if (!isClosed) emit(MyWalletState.loaded(wallet));
  }
}
